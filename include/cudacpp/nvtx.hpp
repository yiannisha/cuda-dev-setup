#pragma once

// NVTX is used by Nsight Systems to mark ranges.
#if __has_include(<nvtx3/nvToolsExt.h>)
    #include <nvtx3/nvToolsExt.h>
    #define CUDACPP_NVTX_AVAILABLE 1
#else
    #define CUDACPP_NVTX_AVAILABLE 0
#endif

namespace cudacpp {

    struct NvtxRange {
        #if CUDACPP_NVTX_AVAILABLE
            explicit NvtxRange(const char* name) { nvtxRangePushA(name); }
            ~NvtxRange() { nvtxRangePop(); }
        #else
            explicit NvtxRange(const char*) {}
            ~NvtxRange() = default;
        #endif
    };

} // namespace cudacpp

#define CUDACPP_NVTX_RANGE(name_literal) ::cudacpp::NvtxRange _cudacpp_nvtx_range_(name_literal)