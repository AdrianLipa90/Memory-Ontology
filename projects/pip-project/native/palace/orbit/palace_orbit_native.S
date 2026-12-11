# Include exact path/Palace/browser/Hotel lowerings, unchanged.
.include "palace_path_native.S"
.section .rodata
orb_flag: .asciz "--palace-orbit"
orb_bad: .asciz "BLOCKED: orbital fixture, source sector or arithmetic"
orb_fmt: .asciz "ORBIT DELTA=%.17g DM_IM=%.17g KICK_VY=%.17g E0=%.17g E1=%.17g J1=%.17g\n"
orb_result: .asciz "KEPLER X=%.17g Y=%.17g VX=%.17g VY=%.17g E=%.17g J=%.17g\n"
orb_end: .asciz "ORBIT_PROPOSAL_ONLY WRITE=NONE"
orb_graph: .incbin "PIP_HILBERT_PALACE_ORBIT_V0_1.pnv"
orb_graph_end:
orb_pi: .double 3.141592653589793
orb_half: .double .5
orb_neg_half: .double -.5
orb_bound: .double 1e6
orb_rmin: .double 1e-24
.section .bss
.align 32
orb_gbuf: .skip 4096
# x,y,vx,vy,mu,dt,quality, steps u64, verified u64
orb_buf: .skip 73
orb_argv: .skip 32
orb_state: .skip 32
orb_delta: .skip 8
orb_dm: .skip 8
orb_e0: .skip 8
orb_e1: .skip 8
orb_j1: .skip 8
orb_kvy: .skip 8
.section .text
.global orbit_dispatch
orbit_dispatch:
 # argc6; use same Palace dispatch in process, no text conversion.
 push rbx
 mov rbx,rsi
 mov rdi,[rbx+8]
 lea rsi,[rip+orb_flag]
 call strcmp@PLT
 test eax,eax
 jnz .Lorb_bad
 mov rdi,[rbx+16]
 lea rsi,[rip+orb_gbuf]
 mov edx,4096
 call hc_read_file
 cmp rax,orb_graph_end-orb_graph
 jne .Lorb_bad
 lea rdi,[rip+orb_gbuf]
 lea rsi,[rip+orb_graph]
 mov edx,orb_graph_end-orb_graph
 call memcmp@PLT
 test eax,eax
 jnz .Lorb_bad
 mov rdi,[rbx+40]
 lea rsi,[rip+orb_buf]
 mov edx,73
 call hc_read_file
 cmp rax,72
 jne .Lorb_bad
 lea rdi,[rip+orb_buf]
 xor ecx,ecx
.Lorb_finite:
 mov rax,[rdi+rcx*8]
 btr rax,63
 cmp rax,[rip+orb_bound]
 ja .Lorb_bad
 inc ecx
 cmp ecx,7
 jb .Lorb_finite
 movsd xmm0,[rdi+32]
 ucomisd xmm0,[rip+hf_zero]
 jbe .Lorb_bad
 movsd xmm0,[rdi+40]
 ucomisd xmm0,[rip+hf_zero]
 jbe .Lorb_bad
 movsd xmm0,[rdi+48]
 ucomisd xmm0,[rip+hf_zero]
 jb .Lorb_bad
 cmp qword ptr [rdi+56],200000
 ja .Lorb_bad
 cmp qword ptr [rdi+64],1
 ja .Lorb_bad
 vmovupd ymm0,[rdi]
 vmovupd [rip+orb_state],ymm0
 vzeroupper
 call orb_invariants
 test eax,eax
 jz .Lorb_bad
 movsd [rip+orb_e0],xmm0
 # Existing Palace graph and snapshot input validated by the unchanged owner kernel.
 mov rax,[rbx]
 mov [rip+orb_argv],rax
 lea rax,[rip+p36_flag]
 mov [rip+orb_argv+8],rax
 mov rax,[rbx+24]
 mov [rip+orb_argv+16],rax
 mov rax,[rbx+32]
 mov [rip+orb_argv+24],rax
 mov edi,4
 lea rsi,[rip+orb_argv]
 call palace_dispatch
 test eax,eax
 jnz .Lorb_return
 # The proposed phase array is the actual same-process output, not caller-supplied projection.
 # Exact equal-phase 18+18 sector; no arbitrary 36D->CP1 map.
 lea rdi,[rip+p36_q]
 movsd xmm0,[rdi]
 movsd xmm1,[rdi+144]
 xor ecx,ecx
.Lorb_sector:
 ucomisd xmm0,[rdi+rcx*8]
 jne .Lorb_bad
 ucomisd xmm1,[rdi+rcx*8+144]
 jne .Lorb_bad
 inc ecx
 cmp ecx,18
 jb .Lorb_sector
 subsd xmm1,xmm0
 ucomisd xmm1,[rip+hf_zero]
 jb .Lorb_bad
 ucomisd xmm1,[rip+orb_pi]
 jae .Lorb_bad
 movsd [rip+orb_delta],xmm1
 mulsd xmm1,[rip+orb_neg_half]
 movsd [rip+orb_dm],xmm1
 cmp qword ptr [rip+orb_buf+64],0
 je .Lorb_nokick
 mulsd xmm1,[rip+orb_buf+48]
 addsd xmm1,[rip+orb_state+24]
 movsd [rip+orb_state+24],xmm1
.Lorb_nokick:
 movsd xmm0,[rip+orb_state+24]
 movsd [rip+orb_kvy],xmm0
 call orb_invariants
 test eax,eax
 jz .Lorb_bad
 movsd [rip+orb_e1],xmm0
 movsd [rip+orb_j1],xmm1
 xor ebx,ebx
.Lorb_loop:
 cmp rbx,[rip+orb_buf+56]
 jae .Lorb_finish
 call orb_acc
 test eax,eax
 jz .Lorb_bad
 # v_half = v + dt*a/2; x' = x + dt*v_half
 movsd xmm2,[rip+orb_buf+40]
 movapd xmm3,xmm2
 mulsd xmm3,[rip+orb_half]
 mulsd xmm0,xmm3
 mulsd xmm1,xmm3
 addsd xmm0,[rip+orb_state+16]
 addsd xmm1,[rip+orb_state+24]
 movsd [rip+orb_state+16],xmm0
 movsd [rip+orb_state+24],xmm1
 mulsd xmm0,xmm2
 mulsd xmm1,xmm2
 addsd xmm0,[rip+orb_state]
 addsd xmm1,[rip+orb_state+8]
 movsd [rip+orb_state],xmm0
 movsd [rip+orb_state+8],xmm1
 call orb_acc
 test eax,eax
 jz .Lorb_bad
 movsd xmm2,[rip+orb_buf+40]
 mulsd xmm2,[rip+orb_half]
 mulsd xmm0,xmm2
 mulsd xmm1,xmm2
 addsd xmm0,[rip+orb_state+16]
 addsd xmm1,[rip+orb_state+24]
 movsd [rip+orb_state+16],xmm0
 movsd [rip+orb_state+24],xmm1
 inc rbx
 jmp .Lorb_loop
.Lorb_finish:
 call orb_invariants
 test eax,eax
 jz .Lorb_bad
 # Preserve final E,J across printf using stack.
 sub rsp,16
 movsd [rsp],xmm0
 movsd [rsp+8],xmm1
 lea rdi,[rip+orb_fmt]
 movsd xmm0,[rip+orb_delta]
 movsd xmm1,[rip+orb_dm]
 movsd xmm2,[rip+orb_kvy]
 movsd xmm3,[rip+orb_e0]
 movsd xmm4,[rip+orb_e1]
 movsd xmm5,[rip+orb_j1]
 mov eax,6
 call printf@PLT
 lea rdi,[rip+orb_result]
 movsd xmm0,[rip+orb_state]
 movsd xmm1,[rip+orb_state+8]
 movsd xmm2,[rip+orb_state+16]
 movsd xmm3,[rip+orb_state+24]
 movsd xmm4,[rsp]
 movsd xmm5,[rsp+8]
 mov eax,6
 call printf@PLT
 add rsp,16
 lea rdi,[rip+orb_end]
 call puts@PLT
 xor eax,eax
.Lorb_return:
 pop rbx
 ret
.Lorb_bad:
 vzeroupper
 lea rdi,[rip+orb_bad]
 call puts@PLT
 mov eax,23
 pop rbx
 ret
# Acceleration a=-mu*z/r^3 in normalized units. Reject nonfinite/near-zero radius.
orb_acc:
 movsd xmm0,[rip+orb_state]
 movsd xmm1,[rip+orb_state+8]
 movapd xmm2,xmm0
 mulsd xmm2,xmm0
 movapd xmm3,xmm1
 mulsd xmm3,xmm1
 addsd xmm2,xmm3
 ucomisd xmm2,[rip+orb_rmin]
 jbe .Lorb_invalid
 jp .Lorb_invalid
 movq rax,xmm2
 mov rdx,0x7ff0000000000000
 and rax,rdx
 cmp rax,rdx
 je .Lorb_invalid
 sqrtsd xmm3,xmm2
 mulsd xmm2,xmm3
 movsd xmm3,[rip+orb_buf+32]
 divsd xmm3,xmm2
 xorpd xmm2,xmm2
 subsd xmm2,xmm3
 mulsd xmm0,xmm2
 mulsd xmm1,xmm2
 mov eax,1
 ret
.Lorb_invalid:
 xor eax,eax
 ret
# E=|v|^2/2-mu/r, J=Im(conj(z)*v). Return E,J and status.
orb_invariants:
 movsd xmm2,[rip+orb_state]
 movsd xmm3,[rip+orb_state+8]
 movsd xmm4,[rip+orb_state+16]
 movsd xmm5,[rip+orb_state+24]
 movapd xmm0,xmm2
 mulsd xmm0,xmm2
 movapd xmm1,xmm3
 mulsd xmm1,xmm3
 addsd xmm0,xmm1
 ucomisd xmm0,[rip+orb_rmin]
 jbe .Lorb_invalid
 jp .Lorb_invalid
 sqrtsd xmm0,xmm0
 movsd xmm1,[rip+orb_buf+32]
 divsd xmm1,xmm0
 movapd xmm0,xmm4
 mulsd xmm0,xmm4
 movapd xmm6,xmm5
 mulsd xmm6,xmm5
 addsd xmm0,xmm6
 mulsd xmm0,[rip+orb_half]
 subsd xmm0,xmm1
 mulsd xmm2,xmm5
 mulsd xmm3,xmm4
 subsd xmm2,xmm3
 movapd xmm1,xmm2
 mov rdx,0x7ff0000000000000
 movq rax,xmm0
 and rax,rdx
 cmp rax,rdx
 je .Lorb_invalid
 movq rax,xmm1
 and rax,rdx
 cmp rax,rdx
 je .Lorb_invalid
 mov eax,1
 ret
.section .note.GNU-stack,"",@progbits
