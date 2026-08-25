#include <iostream>
#include <vector>
#include <chrono>
#include <numeric>

// 声明 FASM DLL 中的导出的 C 函数
extern "C" {
    float dot_product_avx2(const float* a, const float* b, size_t n);
    void saxpy_avx2(float a, const float* x, float* y, size_t n);
}

// C++ 纯标量基准比较
float dot_product_cpp(const float* a, const float* b, size_t n) {
    float sum = 0.0f;
    for (size_t i = 0; i < n; ++i) {
        sum += a[i] * b[i];
    }
    return sum;
}

int main() {
    constexpr size_t N = 1'0000'0000; // 1亿个单精度浮点数
    std::cout << "Allocating memory for " << N << " elements..." << std::endl;

    // 分配内存
    std::vector<float> a(N, 1.0f);
    std::vector<float> b(N, 2.0f);

    // 1. 测试 FASM AVX2 内核
    auto start = std::chrono::high_resolution_clock::now();
    float result_fasm = dot_product_avx2(a.data(), b.data(), N);
    auto end = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> elapsed_fasm = end - start;

    std::cout << "[FASM AVX2] Result: " << result_fasm 
              << " | Time: " << elapsed_fasm.count() << " ms" << std::endl;

    // 2. 测试标量基准 (C++)
    start = std::chrono::high_resolution_clock::now();
    float result_cpp = dot_product_cpp(a.data(), b.data(), N);
    end = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> elapsed_cpp = end - start;

    std::cout << "[C++ Scalar] Result: " << result_cpp 
              << " | Time: " << elapsed_cpp.count() << " ms" << std::endl;

    return 0;
}
