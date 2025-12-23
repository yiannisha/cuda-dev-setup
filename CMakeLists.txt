cmake_minimum_required(VERSION 3.24)

project(cudacpp LANGUAGES CXX CUDA)

option(CUDACPP_WARNINGS_AS_ERRORS "Treat warnings as errors" OFF)
option(CUDACPP_BUILD_TESTS "Build tests" ON)
option(CUDACPP_BUILD_BENCHMARKS "Build benchmarks" ON)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_STANDARD 20)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_CUDA_EXTENSIONS OFF)

# If the user didn't set architectures, default to native for dev ergonomics.
# CUDA_ARCHITECTURES must be non-empty for CUDA targets (CMP0104-related behavior). :contentReference[oaicite:8]{index=8}
if(NOT DEFINED CMAKE_CUDA_ARCHITECTURES)
  set(CMAKE_CUDA_ARCHITECTURES native)
endif()

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")
include(Warnings)
include(Sanitizers)

find_package(fmt CONFIG REQUIRED)
find_package(spdlog CONFIG REQUIRED)

add_library(cudacpp
  src/cpu_math.cpp
  src/vector_add.cu
)
target_include_directories(cudacpp PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

set_target_properties(cudacpp PROPERTIES
  POSITION_INDEPENDENT_CODE ON
  CUDA_SEPARABLE_COMPILATION ON
)

# Warnings + (optional) Werror
cudacpp_enable_warnings(cudacpp ${CUDACPP_WARNINGS_AS_ERRORS})

# Debug/profiling friendliness:
# -lineinfo: source correlation in profilers without full debug cost
target_compile_options(cudacpp PRIVATE
  $<$<COMPILE_LANGUAGE:CUDA>:-lineinfo>
)

target_link_libraries(cudacpp PUBLIC fmt::fmt spdlog::spdlog)

# Example app
add_executable(vector_add_app apps/vector_add_main.cu)
target_link_libraries(vector_add_app PRIVATE cudacpp)

include(CTest)
if(CUDACPP_BUILD_TESTS)
  enable_testing()
  find_package(GTest CONFIG REQUIRED)

  add_executable(test_cpu tests/test_cpu.cpp)
  target_link_libraries(test_cpu PRIVATE cudacpp GTest::gtest_main)
  add_test(NAME cpu.unit COMMAND test_cpu)
  set_tests_properties(cpu.unit PROPERTIES LABELS "cpu")

  add_executable(test_vector_add tests/test_vector_add.cu)
  target_link_libraries(test_vector_add PRIVATE cudacpp GTest::gtest_main)
  add_test(NAME gpu.vector_add COMMAND test_vector_add)
  set_tests_properties(gpu.vector_add PROPERTIES LABELS "gpu")
endif()

if(CUDACPP_BUILD_BENCHMARKS)
  find_package(benchmark CONFIG REQUIRED)
  add_executable(bench_vector_add bench/bench_vector_add.cu)
  target_link_libraries(bench_vector_add PRIVATE cudacpp benchmark::benchmark)
endif()
