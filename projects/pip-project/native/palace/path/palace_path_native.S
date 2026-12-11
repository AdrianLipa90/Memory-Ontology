# Fixed path graph extension; existing Palace, browser, Hotel dispatch unchanged.
.include "palace_native.S"
.section .rodata
pp_flag: .asciz "--palace-path"
pp_bad: .asciz "BLOCKED: path, Collatz, graph or overlap domain"
pp_out: .asciz "START=%lu NOW=%lu ORIENTATION=%ld EDGES=%lu LOOP=(%.17g,%.17g) BERRY=%.17g\n"
pp_cout: .asciz "COLLATZ SEED=%lu END=%lu STEPS=%lu ROUNDTRIP=%lu\n"
pp_step: .asciz "STEP %lu SOURCE=%lu PARITY=%lu INTERMEDIATE=%lu TARGET=%lu\n"
pp_edge: .asciz "EDGE %lu %lu\n"
pp_end: .asciz "READ_ONLY WRITE=NONE"
pp_graph: .incbin "PIP_HILBERT_PALACE_PATH_V0_1.pnv"
pp_graph_end:
pp_epsilon: .double 1e-12
pp_quarter: .double .25
.section .bss
.align 32
pp_buf: .skip 90193
pp_gbuf: .skip 4096
pp_first: .skip 8
pp_last: .skip 8
pp_dir: .skip 8
pp_seed: .skip 8
pp_steps: .skip 8
pp_current: .skip 8
pp_next: .skip 8
pp_index: .skip 8
pp_product: .skip 16
pp_angle: .skip 8
pp_edges: .skip 4096
pp_hist: .skip 2048
pp_final: .skip 8
.section .text
.global path_dispatch
.extern atan2
path_dispatch:
 push rbx
 mov rbx,rsi
 mov rdi,[rbx+8]
 lea rsi,[rip+pp_flag]
 call strcmp@PLT
 test eax,eax
 jz .Lpp_start
 mov rsi,rbx
 mov edi,4
 pop rbx
 jmp palace_dispatch
.Lpp_start:
 mov rdi,[rbx+16]
 lea rsi,[rip+pp_gbuf]
 mov edx,4096
 call hc_read_file
 cmp rax,pp_graph_end-pp_graph
 jne .Lpp_bad
 lea rdi,[rip+pp_gbuf]
 lea rsi,[rip+pp_graph]
 mov edx,pp_graph_end-pp_graph
 call memcmp@PLT
 test eax,eax
 jne .Lpp_bad
 mov rdi,[rbx+24]
 lea rsi,[rip+pp_buf]
 mov edx,90193
 call hc_read_file
 cmp rax,80
 jl .Lpp_bad
 lea r8,[rip+pp_buf]
 mov rcx,[r8]
 cmp rcx,3
 jb .Lpp_bad
 cmp rcx,256
 ja .Lpp_bad
 imul rdx,rcx,352
 add rdx,56
 lea r9,[rdx+24]
 cmp rax,r9
 jne .Lpp_bad
 lea r9,[rcx-1]
 cmp [r8+8],r9
 jne .Lpp_bad
 mov [rip+pp_last],r9
 mov rax,[r8+16]
 sub r9,2
 cmp rax,r9
 ja .Lpp_bad
 mov [rip+pp_first],rax
 lea rdx,[r8+rdx]
 mov rax,[rdx]
 test rax,rax
 jz .Lpp_bad
 mov [rip+pp_seed],rax
 mov rax,[rdx+8]
 cmp rax,64
 ja .Lpp_bad
 mov [rip+pp_steps],rax
 mov rax,[rdx+16]
 cmp rax,1
 je .Lpp_dir_ok
 cmp rax,-1
 jne .Lpp_bad
.Lpp_dir_ok:
 mov [rip+pp_dir],rax
 # Validate existing bounded serial occurrence layout, independently of Collatz.
 xor r9d,r9d
 lea r10,[r8+56]
.Lpp_rows:
 cmp [r10+16],r9
 jne .Lpp_bad
 lea rax,[r9-1]
 cmp [r10],rax
 jne .Lpp_bad
 test r9,r9
 jnz .Lpp_nonroot
 cmp qword ptr [r10+8],-1
 jne .Lpp_bad
 jmp .Lpp_sign
.Lpp_nonroot:
 cmp [r10+8],r9
 jne .Lpp_bad
.Lpp_sign:
 mov eax,r9d
 and eax,1
 add eax,eax
 neg eax
 inc eax
 cdqe
 cmp [r10+24],rax
 jne .Lpp_bad
 lea rax,[r9+r9]
 cmp [r10+32],rax
 jne .Lpp_bad
 cmp qword ptr [r10+40],0
 je .Lpp_bad
 mov rcx,[r10+48]
 cmp rcx,62
 ja .Lpp_bad
 mov eax,1
 shl rax,cl
 cmp [r10+56],rax
 jae .Lpp_bad
 xor ecx,ecx
.Lpp_finite:
 mov rax,[r10+64+rcx*8]
 btr rax,63
 cmp rax,[rip+p36_limit]
 ja .Lpp_bad
 inc ecx
 cmp ecx,36
 jb .Lpp_finite
 inc r9
 add r10,352
 cmp r9,[r8]
 jb .Lpp_rows
 # Borrow original overlap operator; action is irrelevant to this read-only loop.
 mov rax,[rip+pp_quarter]
 mov [rip+p36_buf+32],rax
 mov rax,[rip+hf_one]
 mov [rip+pp_product],rax
 mov qword ptr [rip+pp_product+8],0
 mov qword ptr [rip+pp_index],0
 mov rax,[rip+pp_first]
 mov [rip+pp_current],rax
.Lpp_loop:
 mov rax,[rip+pp_current]
 mov rdx,rax
 add rdx,[rip+pp_dir]
 cmp rdx,[rip+pp_last]
 ja .Lpp_wrap_high
 cmp rdx,[rip+pp_first]
 jb .Lpp_wrap_low
 jmp .Lpp_next
.Lpp_wrap_high:
 cmp qword ptr [rip+pp_dir],-1
 je .Lpp_wrap_low
 mov rdx,[rip+pp_first]
 jmp .Lpp_next
.Lpp_wrap_low:
 mov rdx,[rip+pp_last]
.Lpp_next:
 mov [rip+pp_next],rdx
 mov rcx,[rip+pp_index]
 shl rcx,4
 lea rdi,[rip+pp_edges]
 mov [rdi+rcx],rax
 mov [rdi+rcx+8],rdx
 # overlap <current|next>, original 36-lane operator
 imul rax,352
 lea rdi,[rip+pp_buf+56]
 add rax,rdi
 mov [rip+p36_mem],rax
 imul rdx,352
 lea rsi,[rdi+rdx+64]
 lea rdi,[rip+p36_q]
 mov ecx,36
 rep movsq
 call p36_relation
 test eax,eax
 jz .Lpp_bad
 movsd xmm0,[rip+p36_z]
 movsd xmm1,[rip+p36_z+8]
 movapd xmm2,xmm0
 mulsd xmm2,xmm0
 movapd xmm3,xmm1
 mulsd xmm3,xmm1
 addsd xmm2,xmm3
 sqrtsd xmm2,xmm2
 ucomisd xmm2,[rip+pp_epsilon]
 jb .Lpp_bad
 divsd xmm0,xmm2
 divsd xmm1,xmm2
 # Multiply normalized overlaps in source order; do not conflate with lineage.
 movsd xmm2,[rip+pp_product]
 movsd xmm3,[rip+pp_product+8]
 movapd xmm4,xmm2
 mulsd xmm4,xmm0
 movapd xmm5,xmm3
 mulsd xmm5,xmm1
 subsd xmm4,xmm5
 mulsd xmm2,xmm1
 mulsd xmm3,xmm0
 addsd xmm2,xmm3
 movsd [rip+pp_product],xmm4
 movsd [rip+pp_product+8],xmm2
 inc qword ptr [rip+pp_index]
 mov rax,[rip+pp_next]
 mov [rip+pp_current],rax
 cmp rax,[rip+pp_first]
 jne .Lpp_loop
 movsd xmm0,[rip+pp_product+8]
 movsd xmm1,[rip+pp_product]
 call atan2@PLT
 movsd [rip+pp_angle],xmm0
 # Shortened Collatz, independent exact unsigned finite seed and horizon.
 # Each stored row has source, parity, odd intermediate (zero for even), target.
 mov rax,[rip+pp_seed]
 xor ecx,ecx
 lea rdi,[rip+pp_hist]
.Lpp_cforward:
 cmp rcx,[rip+pp_steps]
 jae .Lpp_cend
 mov [rdi],rax
 mov rdx,rax
 and edx,1
 mov [rdi+8],rdx
 mov qword ptr [rdi+16],0
 test edx,edx
 jz .Lpp_cdivide
 mov r8,0x5555555555555554 # floor((UINT64_MAX-1)/3)
 cmp rax,r8
 ja .Lpp_bad
 lea rax,[rax+rax*2+1]
 mov [rdi+16],rax
.Lpp_cdivide:
 shr rax,1
 mov [rdi+24],rax
 add rdi,32
 inc rcx
 jmp .Lpp_cforward
.Lpp_cend:
 mov [rip+pp_final],rax
 # Inverse with retained parity; revalidate each exact recorded edge.
.Lpp_inverse:
 test rcx,rcx
 jz .Lpp_inv_end
 sub rdi,32
 dec rcx
 cmp rax,[rdi+24]
 jne .Lpp_bad
 add rax,rax
 jc .Lpp_bad
 cmp qword ptr [rdi+8],0
 je .Lpp_inv_even
 cmp rax,[rdi+16]
 jne .Lpp_bad
 dec rax
 xor edx,edx
 mov r8d,3
 div r8
 test rdx,rdx
 jnz .Lpp_bad
 test al,1
 jz .Lpp_bad
 jmp .Lpp_inv_compare
.Lpp_inv_even:
 test al,1
 jnz .Lpp_bad
.Lpp_inv_compare:
 cmp rax,[rdi]
 jne .Lpp_bad
 jmp .Lpp_inverse
.Lpp_inv_end:
 cmp rax,[rip+pp_seed]
 jne .Lpp_bad
 # Emit only after all domains and inverse checks pass.
 lea rdi,[rip+pp_out]
 mov rsi,[rip+pp_first]
 mov rdx,[rip+pp_last]
 mov rcx,[rip+pp_dir]
 mov r8,[rip+pp_index]
 movsd xmm0,[rip+pp_product]
 movsd xmm1,[rip+pp_product+8]
 movsd xmm2,[rip+pp_angle]
 mov eax,3
 call printf@PLT
 xor ebx,ebx
.Lpp_edge_emit:
 cmp rbx,[rip+pp_index]
 jae .Lpp_cemit
 lea rax,[rip+pp_edges]
 mov rdx,rbx
 shl rdx,4
 add rax,rdx
 mov rsi,[rax]
 mov rdx,[rax+8]
 lea rdi,[rip+pp_edge]
 xor eax,eax
 call printf@PLT
 inc rbx
 jmp .Lpp_edge_emit
.Lpp_cemit:
 lea rdi,[rip+pp_cout]
 mov rsi,[rip+pp_seed]
 mov rdx,[rip+pp_final]
 mov rcx,[rip+pp_steps]
 mov r8,rsi
 xor eax,eax
 call printf@PLT
 xor ebx,ebx
.Lpp_emit_steps:
 cmp rbx,[rip+pp_steps]
 jae .Lpp_done
 lea rax,[rip+pp_hist]
 mov rdx,rbx
 shl rdx,5
 add rax,rdx
 lea rdi,[rip+pp_step]
 mov rsi,rbx
 mov rdx,[rax]
 mov rcx,[rax+8]
 mov r8,[rax+16]
 mov r9,[rax+24]
 xor eax,eax
 call printf@PLT
 inc rbx
 jmp .Lpp_emit_steps
.Lpp_done:
 lea rdi,[rip+pp_end]
 call puts@PLT
 xor eax,eax
 pop rbx
 ret
.Lpp_bad:
 vzeroupper
 lea rdi,[rip+pp_bad]
 call puts@PLT
 mov eax,23
 pop rbx
 ret
.section .note.GNU-stack,"",@progbits
