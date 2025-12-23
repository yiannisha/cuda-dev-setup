#include <cudacpp/cuda_check.hpp>
#include <cudacpp/vector_add.hpp>
#include <cudacpp/nvtx.hpp>

#include <cuda_profiler_api.h> // cudaProfilerStart/Stop for capture control
#include <vector>
#include <iostream>

int main() {
    const std::size_t n = 1 << 20;
    std::vector<float> ha(n, 1.0f), hb(n, 2.0f), hout(n, 0.0f);

    float *da=nullptr, *db=nullptr, *dout=nullptr;
    CUDACPP_CUDA_CHECK(cudaMalloc(&da, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&db, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&dout, n*sizeof(float)));

    CUDACPP_CUDA_CHECK(cudaMemcpy(da, ha.data(), n*sizeof(float), cudaMemcpyHostToDevice));
    CUDACPP_CUDA_CHECK(cudaMemcpy(db, hb.data(), n*sizeof(float), cudaMemcpyHostToDevice));

    cudaProfilerStart();
    {
        CUDACPP_NVTX_RANGE("main::vector_add_region");
        for (uint8_t i=0; i<100; ++i) {
            cudacpp::vector_add(da, db, db, n);
        }
        CUDACPP_CUDA_CHECK(cudaDeviceSynchronize());
    }
    cudaProfilerStop();

    CUDACPP_CUDA_CHECK(cudaMemcpy(hout.data(), db, n*sizeof(float), cudaMemcpyDeviceToHost));

    std::cout << "hout[0]=" << hout[0] << "\n";

    cudaFree(da); cudaFree(db); cudaFree(dout);
    return 0;
}