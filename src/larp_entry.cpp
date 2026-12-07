// Lets larp start the core with a plain LoadLibraryW("shvi_core.dll"): the
// runner loads mods through LoadLibrary and has no host entry point, so the
// start has to come from DllMain. The thread keeps plugin loading and the
// title wait out of the loader lock.
#include <windows.h>

extern "C" int shvi_core_start();

namespace {
DWORD WINAPI StartThread(LPVOID) {
    shvi_core_start();
    return 0;
}
}  // namespace

BOOL WINAPI DllMain(HINSTANCE self, DWORD reason, LPVOID) {
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(self);
        if (HANDLE t = CreateThread(nullptr, 0, &StartThread, nullptr, 0, nullptr)) CloseHandle(t);
    }
    return TRUE;
}
