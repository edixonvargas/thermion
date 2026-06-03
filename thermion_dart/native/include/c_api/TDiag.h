#pragma once

#include "APIExport.h"

#ifdef __cplusplus
extern "C" {
#endif

// Returns the current heap break in bytes (sbrk(0)). On WASM this is the
// high-water mark of malloc-backed allocations within the linear heap and
// is the most useful single signal for tracking memory growth across the
// test suite. Native builds return 0.
EMSCRIPTEN_KEEPALIVE size_t Diag_getHeapBytes();

#ifdef __cplusplus
}
#endif
