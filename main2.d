import std.stdio;
import std.datetime.stopwatch; // 计时器

// 1. 声明来自 hpclib.obj 的汇编内核接口
// 使用 @nogc nothrow 标注，表明这是纯粹的高性能原生 C/汇编函数
extern (C) {
    float dot_product_avx2(const(float)* a, const(float)* b, size_t n) @nogc nothrow;
    void saxpy_avx2(float a, const(float)* x, float* y, size_t n) @nogc nothrow;
}

void main() {
    enum size_t N = 100_000_000; // 1亿个浮点数
    writeln("Allocating memory for ", N, " elements...");

    // 2. 分配 D 语言数组并初始化
    auto a = new float[](N);
    auto b = new float[](N);
    a[] = 1.0f; // 批量赋值
    b[] = 2.0f;

    // 3. 调用 FASM 点积内核 (通过 .ptr 获取原生指针)
    auto sw = StopWatch(AutoStart.yes);
    float result = dot_product_avx2(a.ptr, b.ptr, N)  ;
    sw.stop();

    writefln("[Dlang + FASM AVX2 Dot] Result: %f | Time: %s ms",
             result, sw.peek.total!"msecs");

    // 4. 测试 SAXPY 算子: b = 3.0 * a + b
    float alpha = 3.0f;
    saxpy_avx2(alpha, a.ptr, b.ptr, N);
    
    writefln("SAXPY check: b[0] = %.1f (expected 5.0)", b[0]);
}