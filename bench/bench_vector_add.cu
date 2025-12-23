#include <benchmark/benchmark.h>
#include <cudacpp/cuda_check.hpp>
#include <cudacpp/vector_add.hpp>

static void BM_VectorAdd(benchmark::State& state) {
    const std::size_t n = static_cast<std::size_t>(state.range(0));
    float *da=nullptr, *db=nullptr, *dout=nullptr;
    CUDACPP_CUDA_CHECK(cudaMalloc(&da, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&db, n*sizeof(float)));
    CUDACPP_CUDA_CHECK(cudaMalloc(&dout, n*sizeof(float)));

    for (auto _ : state) {
        cudacpp::vector_add(da, db, dout, n);
        CUDACPP_CUDA_CHECK(cudaDeviceSynchronize());
    }

    cudaFree(da); cudaFree(db); cudaFree(dout);
}

BENCHMARK(BM_VectorAdd)->Arg(1<<20);
BENCHMARK_MAIN();