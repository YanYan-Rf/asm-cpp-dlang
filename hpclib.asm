format MS64 COFF

; 关键修正：在 section 后面加上 align 32
section '.text' code readable executable align 32

; 导出符号供 C/C++ 链接器识别
public dot_product_avx2
public saxpy_avx2

; =========================================================================
; 算子 1: 单精度浮点数向量点积 (Dot Product)
; float dot_product_avx2(const float* a [RCX], const float* b [RDX], size_t n [R8])
; =========================================================================
align 32
dot_product_avx2:
    test r8, r8
    jz .return_zero

    vxorps ymm0, ymm0, ymm0
    vxorps ymm1, ymm1, ymm1
    vxorps ymm2, ymm2, ymm2
    vxorps ymm3, ymm3, ymm3

    mov rax, r8
    shr rax, 5          ; n / 32
    jz .handle_tail8

.loop32:
    vmovups ymm4, [rcx]
    vfmadd231ps ymm0, ymm4, [rdx]

    vmovups ymm4, [rcx + 32]
    vfmadd231ps ymm1, ymm4, [rdx + 32]

    vmovups ymm4, [rcx + 64]
    vfmadd231ps ymm2, ymm4, [rdx + 64]

    vmovups ymm4, [rcx + 96]
    vfmadd231ps ymm3, ymm4, [rdx + 96]

    add rcx, 128
    add rdx, 128
    dec rax
    jnz .loop32

.handle_tail8:
    vaddps ymm0, ymm0, ymm1
    vaddps ymm2, ymm2, ymm3
    vaddps ymm0, ymm0, ymm2

    mov rax, r8
    and rax, 31
    shr rax, 3
    jz .reduce_ymm

.loop8:
    vmovups ymm4, [rcx]
    vfmadd231ps ymm0, ymm4, [rdx]
    add rcx, 32
    add rdx, 32
    dec rax
    jnz .loop8

.reduce_ymm:
    vextractf128 xmm1, ymm0, 1
    vaddps xmm0, xmm0, xmm1
    vhaddps xmm0, xmm0, xmm0
    vhaddps xmm0, xmm0, xmm0

    and r8, 7
    jz .done

.loop1:
    vmovss xmm4, dword [rcx]
    vmovss xmm5, dword [rdx]
    vfmadd231ss xmm0, xmm4, xmm5
    add rcx, 4
    add rdx, 4
    dec r8
    jnz .loop1

.done:
    vzeroupper
    ret

.return_zero:
    vxorps xmm0, xmm0, xmm0
    ret


; =========================================================================
; 算子 2: SAXPY (y = a * x + y)
; void saxpy_avx2(float a [XMM0], const float* x [RDX], float* y [R8], size_t n [R9])
; =========================================================================
align 32
saxpy_avx2:
    test r9, r9
    jz .saxpy_done

    vbroadcastss ymm0, xmm0

    mov rax, r9
    shr rax, 5          ; n / 32
    jz .saxpy_tail8

.saxpy_loop32:
    vmovups ymm1, [rdx]
    vmovups ymm2, [rdx + 32]
    vmovups ymm3, [rdx + 64]
    vmovups ymm4, [rdx + 96]

    vfmadd213ps ymm1, ymm0, [r8]
    vfmadd213ps ymm2, ymm0, [r8 + 32]
    vfmadd213ps ymm3, ymm0, [r8 + 64]
    vfmadd213ps ymm4, ymm0, [r8 + 96]

    vmovups [r8], ymm1
    vmovups [r8 + 32], ymm2
    vmovups [r8 + 64], ymm3
    vmovups [r8 + 96], ymm4

    add rdx, 128
    add r8, 128
    dec rax
    jnz .saxpy_loop32

.saxpy_tail8:
    mov rax, r9
    and rax, 31
    shr rax, 3
    jz .saxpy_tail1

.saxpy_loop8:
    vmovups ymm1, [rdx]
    vfmadd213ps ymm1, ymm0, [r8]
    vmovups [r8], ymm1
    add rdx, 32
    add r8, 32
    dec rax
    jnz .saxpy_loop8

.saxpy_tail1:
    and r9, 7
    jz .saxpy_done

.saxpy_loop1:
    vmovss xmm1, dword [rdx]
    vfmadd213ss xmm1, xmm0, dword [r8]
    vmovss dword [r8], xmm1
    add rdx, 4
    add r8, 4
    dec r9
    jnz .saxpy_loop1

.saxpy_done:
    vzeroupper
    ret