#pragma once
#include <cuda_runtime.h>
#include <stdexcept>
#include <string>

namespace cudacpp {

    inline void cuda_check(cudaError_t err, const char* expr, const char* file, int line) {
        if (err != cudaSuccess) {
            throw std::runtime_error(
                std::string("CUDA Error: ") + cudaGetErrorString(err) +
                " | expression=" + expr + " | file=" + file + ":" + std::to_string(line)
            );
        }
    }

} // namespace cudacpp

#define CUDACPP_CUDA_CHECK(expr) ::cudacpp::cuda_check((expr), #expr, __FILE__, __LINE__) 