# Cross-build of the ScriptHook VI core and the GTA VI trainer for Windows
# (MinGW ABI), to run under larp (GTA VI Xbox 1.0.2.1 on Linux/Proton).
SHVI    := vendor/shvi
MINHOOK := vendor/minhook
IMGUI   := vendor/imgui

CXX := clang++
CC  := clang
TARGET := --target=x86_64-w64-mingw32
CXXFLAGS := $(TARGET) -std=c++20 -O2 -fms-extensions -fno-strict-aliasing \
            -DWIN32_LEAN_AND_MEAN -DNOMINMAX -DUNICODE -D_UNICODE -D_CRT_SECURE_NO_WARNINGS \
            -I$(SHVI)/src -I$(SHVI)/sdk/include -I$(MINHOOK)/include -I$(IMGUI) -I$(IMGUI)/backends
CFLAGS := $(TARGET) -O2 -DWIN32_LEAN_AND_MEAN -DNOMINMAX -I$(MINHOOK)/include
LDFLAGS := $(TARGET) -shared -static-libgcc -Wl,--enable-stdcall-fixup
STD_LIBS := -Wl,--start-group -Wl,-Bstatic -lstdc++ -lwinpthread -Wl,-Bdynamic -Wl,--end-group
LIBS := $(STD_LIBS) -lkernel32 -luser32 -lshell32 -lgdi32 -ld3d12 -ldxgi -ld3dcompiler -lole32 -luuid

CORE_CPP := \
  $(SHVI)/src/core/log.cpp $(SHVI)/src/core/pe.cpp $(SHVI)/src/core/pattern.cpp \
  $(SHVI)/src/core/crossmap.cpp $(SHVI)/src/core/invoker.cpp $(SHVI)/src/core/fiber_scheduler.cpp \
  $(SHVI)/src/core/online_guard.cpp $(SHVI)/src/core/probes.cpp $(SHVI)/src/core/denylist.cpp \
  $(SHVI)/src/core/native_table.cpp $(SHVI)/src/core/trampoline.cpp $(SHVI)/src/core/title_finder.cpp \
  $(SHVI)/src/engine/draw.cpp $(SHVI)/src/core/overlay_d3d12.cpp $(SHVI)/src/core/overlay_vtables.cpp \
  $(SHVI)/src/games/gta6/gta6_profile.cpp $(SHVI)/src/core/core_main.cpp src/larp_entry.cpp

IMGUI_CPP := $(IMGUI)/imgui.cpp $(IMGUI)/imgui_draw.cpp $(IMGUI)/imgui_tables.cpp \
             $(IMGUI)/imgui_widgets.cpp $(IMGUI)/backends/imgui_impl_dx12.cpp
MINHOOK_C := $(MINHOOK)/src/buffer.c $(MINHOOK)/src/hook.c $(MINHOOK)/src/trampoline.c $(MINHOOK)/src/hde/hde64.c

CORE_OBJ := $(patsubst %.cpp,build/core/%.o,$(notdir $(CORE_CPP)))
IMGUI_OBJ := $(patsubst %.cpp,build/imgui/%.o,$(notdir $(IMGUI_CPP)))
MINHOOK_OBJ := $(patsubst %.c,build/minhook/%.o,$(notdir $(MINHOOK_C)))

all: dist/shvi_core.dll dist/trainer.asi

dist/shvi_core.dll: $(CORE_OBJ) $(IMGUI_OBJ) $(MINHOOK_OBJ)
	@mkdir -p dist
	$(CXX) $(LDFLAGS) $^ -o $@ $(LIBS)

dist/trainer.asi: build/trainer_main.o
	@mkdir -p dist
	$(CXX) $(LDFLAGS) $^ -o $@ $(STD_LIBS) -lkernel32 -luser32

build/core/%.o: $(SHVI)/src/core/%.cpp
	@mkdir -p build/core
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/core/%.o: $(SHVI)/src/engine/%.cpp
	@mkdir -p build/core
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/core/%.o: $(SHVI)/src/games/gta6/%.cpp
	@mkdir -p build/core
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/core/larp_entry.o: src/larp_entry.cpp
	@mkdir -p build/core
	$(CXX) $(CXXFLAGS) -c $< -o $@

build/imgui/%.o: $(IMGUI)/%.cpp
	@mkdir -p build/imgui
	$(CXX) $(CXXFLAGS) -Wno-deprecated-declarations -c $< -o $@

build/imgui/%.o: $(IMGUI)/backends/%.cpp
	@mkdir -p build/imgui
	$(CXX) $(CXXFLAGS) -Wno-deprecated-declarations -c $< -o $@

build/minhook/%.o: $(MINHOOK)/src/%.c
	@mkdir -p build/minhook
	$(CC) $(CFLAGS) -c $< -o $@

build/minhook/%.o: $(MINHOOK)/src/hde/%.c
	@mkdir -p build/minhook
	$(CC) $(CFLAGS) -c $< -o $@

build/trainer_main.o: $(SHVI)/samples/trainer/trainer_main.cpp
	@mkdir -p build
	$(CXX) $(CXXFLAGS) -I$(SHVI)/samples/trainer -c $< -o $@

clean:
	rm -rf build dist

.PHONY: all clean
