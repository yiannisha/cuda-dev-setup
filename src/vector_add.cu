#include <cudacpp/vector_add.hpp>
#include <cudacpp/cuda_check.hpp>
#include <cudacpp/nvtx.hpp>

__global__ void vector_add_kernel(const float* a, const float* b, float* out, std::size_t n) {
    std::size_t i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) out[i] = a[i] + b[i];
}

namespace cudacpp {

    void vector_add(const float* a, const float* b, float* out, std::size_t n, cudaStream_t stream) {
        CUDACPP_NVTX_RANGE("cudacpp::vector_add");

        const int threads = 256;
        const int blocks = static_cast<int>((n + threads - 1) / threads);
        vector_add_kernel<<<blocks, threads, 0, stream>>>(a, b, out, n);
        CUDACPP_CUDA_CHECK(cudaGetLastError());
    }

}   // namespace cudacpp