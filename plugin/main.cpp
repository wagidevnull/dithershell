// dithershell-lockfade: the lock screen builds in and dissolves out.
//
// Hyprland always draws the lock screen (hyprlock's surface) at full strength,
// so it pops in and out. This plugin gives it a fade:
//   - lock:   the lock surface is drawn with alpha rising 0 -> 1 over DURATION
//             from its first frame on each monitor
//   - unlock: the last lock-screen image is drawn over the desktop with alpha
//             falling 1 -> 0
// With dithershell-dither on, Hyprland's patched shaders draw any alpha below 1
// as Bayer coverage, so both become the dither. Needs misc:session_lock_xray so
// the desktop (not black) is behind the lock screen while it builds in.
//
// renderSessionLockSurface is private and not virtual, so it is replaced with a
// function hook: the body below is Hyprland 0.57.2's, plus the fade.

#define WLR_USE_UNSTABLE

#include <chrono>
#include <unordered_map>

#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/render/pass/SurfacePassElement.hpp>
#include <hyprland/src/render/pass/TexPassElement.hpp>
#include <hyprland/src/render/Texture.hpp>
#include <hyprland/src/managers/SessionLockManager.hpp>
#include <hyprland/src/protocols/SessionLock.hpp>
#include <hyprland/src/protocols/core/Compositor.hpp>
#include <hyprland/src/output/Monitor.hpp>
#include <hyprland/src/state/MonitorState.hpp>
#include <hyprland/src/config/ConfigValue.hpp>
#include <hyprland/src/event/EventBus.hpp>

using Clock = std::chrono::steady_clock;

static HANDLE         PHANDLE  = nullptr;
static CFunctionHook* g_hook   = nullptr;
static constexpr float DURATION = 0.4f; // seconds, same as the close dissolves

struct SLockState {
    Clock::time_point    shown;   // first frame of the lock screen on this monitor
    SP<Render::ITexture> lastTex; // last lock-screen image, for the unlock dissolve
};

static std::unordered_map<uint64_t, SLockState> g_locked;    // monitor id -> state, while locked
static std::unordered_map<uint64_t, SLockState> g_unlocking; // monitor id -> state, after unlock
static Clock::time_point                        g_unlockedAt;

static float progress(Clock::time_point since) {
    const float t = std::chrono::duration<float>(Clock::now() - since).count() / DURATION;
    return t < 0.f ? 0.f : (t > 1.f ? 1.f : t);
}

typedef void (*origRenderSessionLockSurface)(Render::IHyprRenderer*, Render::CRenderContext&, WP<SSessionLockSurface>, PHLMONITOR, const Time::steady_tp&);

static void hkRenderSessionLockSurface(Render::IHyprRenderer* thisptr, Render::CRenderContext& ctx, WP<SSessionLockSurface> pSurface, PHLMONITOR pMonitor,
                                       const Time::steady_tp& time) {
    static auto PSESSIONLOCKXRAY = CConfigValue<Config::BOOL>("misc:session_lock_xray");
    static auto PSESSIONLOCKBLUR = CConfigValue<Config::BOOL>("misc:session_lock_blur");

    auto&       st = g_locked.try_emplace(pMonitor->m_id, SLockState{Clock::now(), nullptr}).first->second;
    // without xray the lock screen would build in over black: skip the fade then
    const float a = *PSESSIONLOCKXRAY ? progress(st.shown) : 1.f;

    CSurfacePassElement::SRenderData renderdata = {pMonitor, time, pMonitor->m_position, pMonitor->m_position};

    renderdata.blur     = *PSESSIONLOCKBLUR && *PSESSIONLOCKXRAY;
    renderdata.surface  = pSurface->surface->surface();
    renderdata.decorate = false;
    renderdata.w        = pMonitor->m_size.x;
    renderdata.h        = pMonitor->m_size.y;
    renderdata.alpha    = a;

    renderdata.surface->breadthfirst(
        [&ctx, &renderdata, &pSurface, &st](SP<CWLSurfaceResource> s, const Vector2D& offset, void* data) {
            if (!s->m_current.texture)
                return;

            if (s->m_current.size.x < 1 || s->m_current.size.y < 1)
                return;

            renderdata.localPos    = offset;
            renderdata.texture     = s->m_current.texture;
            renderdata.surface     = s;
            renderdata.mainSurface = s == pSurface->surface->surface();
            if (renderdata.mainSurface)
                st.lastTex = s->m_current.texture;
            Render::IHyprRenderer::addPassElement(ctx, makeUnique<CSurfacePassElement>(renderdata));
            renderdata.surfaceCounter++;
        },
        &renderdata);

    if (a < 1.f)
        g_pHyprRenderer->damageMonitor(pMonitor);
}

static void onUnlock() {
    g_unlocking.clear();
    for (auto& [id, st] : g_locked) {
        if (st.lastTex)
            g_unlocking.emplace(id, st);
    }
    g_locked.clear();
    g_unlockedAt = Clock::now();
    for (const auto& m : State::monitorState()->monitors())
        g_pHyprRenderer->damageMonitor(m);
}

static void onRenderStage(const Event::SRenderStageEvent& ev) {
    if (ev.stage != RENDER_LAST_MOMENT || g_unlocking.empty() || !ev.context || !ev.monitor)
        return;

    const auto it = g_unlocking.find(ev.monitor->m_id);
    if (it == g_unlocking.end())
        return;

    const float a = 1.f - progress(g_unlockedAt);
    if (a <= 0.f) {
        g_unlocking.erase(it);
        return;
    }

    CTexPassElement::SRenderData data;
    data.tex = it->second.lastTex;
    data.box = CBox{{0, 0}, ev.monitor->m_transformedSize};
    data.a   = a;
    Render::IHyprRenderer::addPassElement(ev.context->get(), makeUnique<CTexPassElement>(std::move(data)));
    g_pHyprRenderer->damageMonitor(ev.monitor);
}

APICALL EXPORT std::string PLUGIN_API_VERSION() {
    return HYPRLAND_API_VERSION;
}

APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE handle) {
    PHANDLE = handle;

    const std::string HASH        = __hyprland_api_get_hash();
    const std::string CLIENT_HASH = __hyprland_api_get_client_hash();
    if (HASH != CLIENT_HASH) {
        HyprlandAPI::addNotification(PHANDLE, "[dithershell-lockfade] built for another Hyprland version: rebuild it", CHyprColor{1.0, 0.2, 0.2, 1.0}, 8000);
        throw std::runtime_error("[dithershell-lockfade] version mismatch");
    }

    for (const auto& fn : HyprlandAPI::findFunctionsByName(PHANDLE, "renderSessionLockSurface")) {
        if (!fn.demangled.contains("IHyprRenderer::renderSessionLockSurface"))
            continue;
        g_hook = HyprlandAPI::createFunctionHook(PHANDLE, fn.address, (void*)::hkRenderSessionLockSurface);
        break;
    }
    if (!g_hook || !g_hook->hook()) {
        HyprlandAPI::addNotification(PHANDLE, "[dithershell-lockfade] couldn't hook the lock screen renderer", CHyprColor{1.0, 0.2, 0.2, 1.0}, 8000);
        throw std::runtime_error("[dithershell-lockfade] hook failed");
    }

    static auto P1 = g_pSessionLockManager->m_events.unlock.listen([] { onUnlock(); });
    static auto P2 = Event::bus()->m_events.render.stage.listen([](const Event::SRenderStageEvent& ev) { onRenderStage(ev); });

    return {"dithershell-lockfade", "lock screen builds in and dissolves out (dithered with dithershell-dither)", "Wagi", "0.1"};
}

APICALL EXPORT void PLUGIN_EXIT() {
    g_locked.clear();
    g_unlocking.clear();
}
