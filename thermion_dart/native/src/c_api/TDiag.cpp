#include "c_api/TDiag.h"

#ifdef __EMSCRIPTEN__
#include <unistd.h>
#endif

extern "C" {

EMSCRIPTEN_KEEPALIVE size_t Diag_getHeapBytes() {
#ifdef __EMSCRIPTEN__
    return (size_t)sbrk(0);
#else
    return 0;
#endif
}

}
