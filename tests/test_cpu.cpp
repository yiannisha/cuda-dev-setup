// runs in any CI
#include <gtest/gtest.h>
#include <cudacpp/cpu_math.hpp>

TEST(cpu_add, basics) {
    EXPECT_EQ(cudacpp::cpu_add(1, 2), 3);
}