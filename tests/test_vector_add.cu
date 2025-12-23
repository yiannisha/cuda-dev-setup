#include <gtest/gtest.h>
#include <cudacpp/cuda_check.hpp>
#include <cudacpp/vector_add.hpp>

#include <vector>

TEST(vector_add, gpu_correctness) {
    
    int devices = 0;
    auto err = cudaGetDeviceCount(&devices);
    if (err != cudaSuccess || devices == 0) {
        GTEST_SKIP() << "No CUDA device available";
    }

    const std::size_t n = 1 << 16;
    std::vector<float> ha(n, 1.0f), hb(n, 2.0f), hout(n, 0.0f);

    float *da=nullptr, *db=nullptr, *dout=nullptr;
    CUDACPP_CUDA_CHECK(cudaMalloc(&da, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&db, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&dout, n*sizeof(float)));

    CUDACPP_CUDA_CHECK(cudaMemcpy(da, ha.data(), n*sizeof(float), cudaMemcpyHostToDevice));
    CUDACPP_CUDA_CHECK(cudaMemcpy(db, hb.data(), n*sizeof(float), cudaMemcpyHostToDevice));

    cudacpp::vector_add(da, db, dout, n);
    CUDACPP_CUDA_CHECK(cudaDeviceSynchronize());

    CUDACPP_CUDA_CHECK(cudaMemcpy(hout.data(), dout, n*sizeof(float), cudaMemcpyDeviceToHost));
    EXPECT_FLOAT_EQ(hout[0], 3.0f);

    cudaFree(da); cudaFree(db); cudaFree(dout);
}