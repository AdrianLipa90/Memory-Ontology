# Native fixed graph extension of existing browser/Hotel backend.
.include "browser_native.S"
.section .rodata
p36_flag: .asciz "--palace36"
p36_bad: .asciz "BLOCKED: palace snapshot, exact graph or numeric domain"
p36_out: .asciz "NOW=%lu MEMORY=%lu OBJECT=%lu ROOM=%lu PHASE_PI=%lu/%lu DISTANCE=%lu/%lu\n"
p36_rel: .asciz "OVERLAP=(%.17g,%.17g) R=%.17g A=%.17g NEXT_R=%.17g NEXT_A=%.17g\n"
p36_lane: .asciz "LANE %u %.17g\n"
p36_end: .asciz "PROPOSAL_ONLY WRITE=NONE"
p36_graph:
.incbin "PIP_HILBERT_PALACE_36D_V0_1.pnv"
p36_graph_end:
p36_n: .double 36.0
p36_four: .double 4.0
p36_limit: .double 1e6
.section .bss
.align 32
p36_buf: .skip 90169
p36_gbuf: .skip 4096
p36_now: .skip 8
p36_mem: .skip 8
p36_q: .skip 288
p36_s: .skip 288
p36_c: .skip 288
p36_z: .skip 16
p36_r: .skip 8
p36_a: .skip 8
p36_prev: .skip 32
.section .text
.global palace_dispatch
palace_dispatch:
 push rbx
 mov rbx,rsi
 mov rdi,[rbx+8]
 lea rsi,[rip+p36_flag]
 call strcmp@PLT
 test eax,eax
 jz .Lp36_start
 mov rsi,rbx
 mov edi,4
 pop rbx
 jmp browser_dispatch
.Lp36_start:
 mov rdi,[rbx+16]
 lea rsi,[rip+p36_gbuf]
 mov edx,4096
 call hc_read_file
 cmp rax,p36_graph_end-p36_graph
 jne .Lp36_bad
 lea rdi,[rip+p36_gbuf]
 lea rsi,[rip+p36_graph]
 mov edx,p36_graph_end-p36_graph
 call memcmp@PLT
 test eax,eax
 jnz .Lp36_bad
 mov rdi,[rbx+24]
 lea rsi,[rip+p36_buf]
 mov edx,90169
 call hc_read_file
 cmp rax,56
 jl .Lp36_bad
 lea r8,[rip+p36_buf]
 mov rcx,[r8]
 cmp rcx,1
 jb .Lp36_bad
 cmp rcx,256
 ja .Lp36_bad
 imul rdx,rcx,352
 add rdx,56
 cmp rax,rdx
 jne .Lp36_bad
 lea rdx,[rcx-1]
 cmp [r8+8],rdx
 jne .Lp36_bad
 cmp [r8+16],rcx
 jae .Lp36_bad
 # Same six-slot occurrence semantics, plus exact room fields and 36 doubles.
 xor r9d,r9d
 lea r10,[r8+56]
.Lp36_rows:
 cmp [r10+16],r9
 jne .Lp36_bad
 lea rax,[r9-1]
 cmp [r10],rax
 jne .Lp36_bad
 test r9,r9
 jnz .Lp36_nonroot
 cmp qword ptr [r10+8],-1
 jne .Lp36_bad
 jmp .Lp36_sign
.Lp36_nonroot:
 cmp [r10+8],r9
 jne .Lp36_bad
.Lp36_sign:
 mov eax,r9d
 and eax,1
 add eax,eax
 neg eax
 inc eax
 cdqe
 cmp [r10+24],rax
 jne .Lp36_bad
 lea rax,[r9+r9]
 cmp [r10+32],rax
 jne .Lp36_bad
 cmp qword ptr [r10+40],0
 je .Lp36_bad
 mov rcx,[r10+48]
 cmp rcx,62
 ja .Lp36_bad
 mov eax,1
 shl rax,cl
 cmp [r10+56],rax
 jae .Lp36_bad
 xor ecx,ecx
.Lp36_finite:
 mov rax,[r10+64+rcx*8]
 btr rax,63
 cmp rax,[rip+p36_limit]
 ja .Lp36_bad
 inc ecx
 cmp ecx,36
 jb .Lp36_finite
 inc r9
 add r10,352
 cmp r9,[r8]
 jb .Lp36_rows
 # Explicit eta and epsilon; bound for FS-scaled gradient, not arbitrary admission.
 mov rax,[r8+24]
 btr rax,63
 cmp rax,[rip+p36_limit]
 ja .Lp36_bad
 mov rax,[r8+32]
 btr rax,63
 cmp rax,[rip+p36_limit]
 ja .Lp36_bad
 movsd xmm0,[r8+32]
 ucomisd xmm0,[rip+hf_zero]
 jbe .Lp36_bad
 movsd xmm1,[r8+24]
 ucomisd xmm1,[rip+hf_zero]
 jb .Lp36_bad
 je .Lp36_params
 movsd xmm2,[rip+hf_one]
 divsd xmm2,xmm0
 movapd xmm3,xmm2
 mulsd xmm3,xmm2
 addsd xmm3,xmm2
 mulsd xmm3,[rip+p36_four]
 mulsd xmm3,[rip+hf_kappa]
 mulsd xmm3,xmm1
 ucomisd xmm3,[rip+hf_one]
 jp .Lp36_bad
 jae .Lp36_bad
.Lp36_params:
 imul rax,[r8+8],352
 lea rax,[r8+rax+56]
 mov [rip+p36_now],rax
 imul rax,[r8+16],352
 lea rax,[r8+rax+56]
 mov [rip+p36_mem],rax
 mov rsi,[rip+p36_now]
 add rsi,64
 lea rdi,[rip+p36_q]
 mov ecx,36
 rep movsq
 call p36_relation
 test eax,eax
 jz .Lp36_bad
 vmovupd ymm0,[rip+p36_z]
 vmovupd [rip+p36_prev],ymm0
 # Euclidean gradient times 36 = inverse-FS gradient on zero-sum tangent.
 # next_j = Q_j - eta * 2*kappa Im(conj(z)*exp(i*(Q_j-V_j)))/(R+eps).
 movsd xmm0,[rip+hf_kappa]
 addsd xmm0,xmm0
 mulsd xmm0,[rip+p36_buf+24]
 movsd xmm1,[rip+p36_r]
 addsd xmm1,[rip+p36_buf+32]
 divsd xmm0,xmm1
 vbroadcastsd ymm0,xmm0
 vbroadcastsd ymm1,[rip+p36_z]
 vbroadcastsd ymm2,[rip+p36_z+8]
 lea rdi,[rip+p36_q]
 lea rsi,[rip+p36_s]
 lea rdx,[rip+p36_c]
 xor ecx,ecx
.Lp36_step:
 vmulpd ymm3,ymm1,[rsi+rcx*8]
 vmulpd ymm4,ymm2,[rdx+rcx*8]
 vsubpd ymm3,ymm3,ymm4
 vmulpd ymm3,ymm3,ymm0
 vmovupd ymm4,[rdi+rcx*8]
 vsubpd ymm4,ymm4,ymm3
 vmovupd [rdi+rcx*8],ymm4
 add ecx,4
 cmp ecx,36
 jb .Lp36_step
 vzeroupper
 call p36_relation
 test eax,eax
 jz .Lp36_bad
 movsd xmm0,[rip+p36_a]
 subsd xmm0,[rip+p36_prev+24]
 ucomisd xmm0,[rip+hf_tol]
 ja .Lp36_bad
 # Exact genealogy, distinct from phases and occurrence identity.
 mov rsi,[rip+p36_mem]
 mov rdi,[rip+p36_now]
 mov rcx,[rsi+48]
 mov eax,1
 shl rax,cl
 mov [rip+hc_den],rax
 mov rdx,[rsi+56]
 lea rax,[rax+rdx-1]
 mov [rip+hc_room],rax
 lea rax,[rdx+rdx+1]
 mov [rip+hc_num],rax
 mov rax,[rdi+48]
 cmp rax,rcx
 cmovb rcx,rax
 mov rax,[rdi+56]
 xor rax,rdx
 mov qword ptr [rip+hc_dnum],1
 test rax,rax
 jnz .Lp36_diff
 mov rax,[rdi+48]
 cmp rax,[rsi+48]
 jne .Lp36_dist
 mov qword ptr [rip+hc_dnum],0
 xor ecx,ecx
 jmp .Lp36_dist
.Lp36_diff:
 bsf rax,rax
 cmp rax,rcx
 cmovb rcx,rax
.Lp36_dist:
 mov eax,1
 shl rax,cl
 mov [rip+hc_dden],rax
 mov rdx,[rsi+16]
 mov rcx,[rsi+40]
 mov rsi,[rdi+16]
 mov r8,[rip+hc_room]
 mov r9,[rip+hc_num]
 sub rsp,32
 mov rax,[rip+hc_den]
 mov [rsp],rax
 mov rax,[rip+hc_dnum]
 mov [rsp+8],rax
 mov rax,[rip+hc_dden]
 mov [rsp+16],rax
 lea rdi,[rip+p36_out]
 xor eax,eax
 call printf@PLT
 add rsp,32
 lea rdi,[rip+p36_rel]
 movsd xmm0,[rip+p36_prev]
 movsd xmm1,[rip+p36_prev+8]
 movsd xmm2,[rip+p36_prev+16]
 movsd xmm3,[rip+p36_prev+24]
 movsd xmm4,[rip+p36_r]
 movsd xmm5,[rip+p36_a]
 mov eax,6
 call printf@PLT
 xor ebx,ebx
.Lp36_emit:
 lea rax,[rip+p36_q]
 movsd xmm0,[rax+rbx*8]
 lea rdi,[rip+p36_lane]
 mov esi,ebx
 mov eax,1
 call printf@PLT
 inc ebx
 cmp ebx,36
 jb .Lp36_emit
 lea rdi,[rip+p36_end]
 call puts@PLT
 xor eax,eax
 pop rbx
 ret
.Lp36_bad:
 vzeroupper
 lea rdi,[rip+p36_bad]
 call puts@PLT
 mov eax,23
 pop rbx
 ret
# z = mean exp(i*(Q-V)); R and normalized action; keep original unwrapped Q.
p36_relation:
 push rbp
 mov rbp,rsp
 push rbx
 sub rsp,24
 mov qword ptr [rip+p36_z],0
 mov qword ptr [rip+p36_z+8],0
 xor ebx,ebx
.Lp36_rel_loop:
 lea rax,[rip+p36_q]
 movsd xmm0,[rax+rbx*8]
 mov rax,[rip+p36_mem]
 subsd xmm0,[rax+64+rbx*8]
 movsd [rbp-16],xmm0
 call cos@PLT
 lea rax,[rip+p36_c]
 movsd [rax+rbx*8],xmm0
 addsd xmm0,[rip+p36_z]
 movsd [rip+p36_z],xmm0
 movsd xmm0,[rbp-16]
 call sin@PLT
 lea rax,[rip+p36_s]
 movsd [rax+rbx*8],xmm0
 addsd xmm0,[rip+p36_z+8]
 movsd [rip+p36_z+8],xmm0
 inc ebx
 cmp ebx,36
 jb .Lp36_rel_loop
 movsd xmm0,[rip+p36_z]
 movsd xmm1,[rip+p36_z+8]
 divsd xmm0,[rip+p36_n]
 divsd xmm1,[rip+p36_n]
 movsd [rip+p36_z],xmm0
 movsd [rip+p36_z+8],xmm1
 mulsd xmm0,xmm0
 mulsd xmm1,xmm1
 addsd xmm0,xmm1
 minsd xmm0,[rip+hf_one]
 movsd [rip+p36_r],xmm0
 addsd xmm0,[rip+p36_buf+32]
 movsd xmm1,[rip+p36_buf+32]
 addsd xmm1,[rip+hf_one]
 divsd xmm0,xmm1
 call log@PLT
 mulsd xmm0,[rip+hf_kappa]
 xorpd xmm1,xmm1
 subsd xmm1,xmm0
 movsd [rip+p36_a],xmm1
 movq rax,xmm1
 mov rdx,0x7ff0000000000000
 and rax,rdx
 cmp rax,rdx
 setne al
 movzx eax,al
 add rsp,24
 pop rbx
 pop rbp
 ret
.section .note.GNU-stack,"",@progbits
