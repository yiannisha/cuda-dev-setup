#pragma once
#include <cstddef>
#include <cuda_runtime.h>

namespace cudacpp {
    void vector_add(const float* a, const float* b, float* out, std::size_t n, cudaStream_t stream = nullptr);
}