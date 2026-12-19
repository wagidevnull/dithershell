# dithershell-lockfade: build against the installed Hyprland's headers.
# Rebuild after every Hyprland update (the plugin refuses to load otherwise).
CXXFLAGS ?= -O2
CXXFLAGS += -shared -fPIC -std=c++2b --no-gnu-unique

all: dithershell-lockfade.so

dithershell-lockfade.so: main.cpp
	$(CXX) $(CXXFLAGS) $(LDFLAGS) main.cpp -o $@ `pkg-config --cflags pixman-1 libdrm hyprland pangocairo libinput libudev wayland-server xkbcommon`

clean:
	rm -f dithershell-lockfade.so
