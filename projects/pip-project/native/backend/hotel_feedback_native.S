.intel_syntax noprefix
# Fixed-graph native lowering for PIP_HOTEL_SIMULATION_V0_3.pnv.
# Entry extension of the original pnv-avx2 backend, not a general PNV interpreter.
# Fixture only: CP1 phase/history readout. No live NOEMA, persistence or promotion.
.section .rodata
hf_flag: .asciz "--hotel-feedback"
hf_read: .asciz "rb"
hf_float: .asciz "%lf"
hf_word: .asciz "%1s"
hf_fail: .asciz "BLOCKED: native Hotel graph/input/assertion mismatch"
hf_row: .asciz "ARM %d first_x=%.17g final_x=%.17g final_y=%.17g\n"
hf_summary: .asciz "PASS: PNV fixed-graph lowering; 402 nodes, 128 transitions, 4/4 graph assertions; local CP1 only\n"
hf_min: .asciz "Min potential decrease across kicks: %.17g\n"
.align 8
hf_zero: .double 0.0
hf_one: .double 1.0
hf_two: .double 2.0
hf_half: .double 0.5
hf_pi: .double 3.141592653589793238462643383279502884
hf_kappa: .double 0.009193150006360484
hf_tol: .double 1e-14
hf_graph_begin:
.incbin "PIP_HOTEL_SIMULATION_V0_3.pnv"
hf_graph_end:
.equ HF_GRAPH_LEN, hf_graph_end-hf_graph_begin
.section .bss
.align 8
hf_buffer: .skip HF_GRAPH_LEN+1
hf_values: .skip 48
hf_wordbuf: .skip 2
hf_first: .skip 32
hf_final: .skip 64
hf_minimum: .skip 8
hf_kick_count: .skip 8
.section .text
.global hotel_feedback_main
.extern strcmp, fopen, fclose, fread, ferror, memcmp, fscanf, printf, puts, cos, sin, log

# exact byte preflight: the lowered graph cannot be substituted by a different PNV source.
.type hf_preflight,@function
hf_preflight:
 push rbp
 mov rbp,rsp
 push rbx
 sub rsp,8
 lea rsi,[rip+hf_read]
 call fopen@PLT
 test rax,rax
 jz .Lpf_bad
 mov rbx,rax
 lea rdi,[rip+hf_buffer]
 mov esi,1
 mov edx,HF_GRAPH_LEN+1
 mov rcx,rbx
 call fread@PLT
 cmp rax,HF_GRAPH_LEN
 jne .Lpf_close_bad
 mov rdi,rbx
 call ferror@PLT
 test eax,eax
 jne .Lpf_close_bad
 mov rdi,rbx
 call fclose@PLT
 lea rdi,[rip+hf_buffer]
 lea rsi,[rip+hf_graph_begin]
 mov edx,HF_GRAPH_LEN
 call memcmp@PLT
 test eax,eax
 sete al
 movzx eax,al
 jmp .Lpf_out
.Lpf_close_bad:
 mov rdi,rbx
 call fclose@PLT
.Lpf_bad:
 xor eax,eax
.Lpf_out:
 add rsp,8
 pop rbx
 pop rbp
 ret

# Fixture layout: xA yA xB yB epsilon eta (six finite doubles); reject trailing data.
.type hf_fixture,@function
hf_fixture:
 push rbp
 mov rbp,rsp
 push rbx
 push r12
 lea rsi,[rip+hf_read]
 call fopen@PLT
 test rax,rax
 jz .Lfi_bad
 mov rbx,rax
 xor r12d,r12d
.Lfi_loop:
 mov rdi,rbx
 lea rsi,[rip+hf_float]
 lea rdx,[rip+hf_values]
 lea rdx,[rdx+r12*8]
 xor eax,eax
 call fscanf@PLT
 cmp eax,1
 jne .Lfi_close_bad
 lea rdx,[rip+hf_values]
 mov rax,qword ptr [rdx+r12*8]
 mov rcx,0x7ff0000000000000
 and rax,rcx
 cmp rax,rcx
 je .Lfi_close_bad
 inc r12d
 cmp r12d,6
 jl .Lfi_loop
 mov rdi,rbx
 lea rsi,[rip+hf_word]
 lea rdx,[rip+hf_wordbuf]
 xor eax,eax
 call fscanf@PLT
 cmp eax,-1
 jne .Lfi_close_bad
 mov rdi,rbx
 call ferror@PLT
 test eax,eax
 jne .Lfi_close_bad
 mov rdi,rbx
 call fclose@PLT
 lea rdx,[rip+hf_values]
 xor ecx,ecx
.Lfi_domain:
 movsd xmm0,qword ptr [rdx+rcx*8]
 ucomisd xmm0,qword ptr [rip+hf_zero]
 jb .Lfi_bad
 ucomisd xmm0,qword ptr [rip+hf_one]
 jae .Lfi_bad
 inc ecx
 cmp ecx,4
 jl .Lfi_domain
 movsd xmm0,qword ptr [rip+hf_values+32]
 ucomisd xmm0,qword ptr [rip+hf_zero]
 jbe .Lfi_bad
 movsd xmm1,qword ptr [rip+hf_values+40]
 ucomisd xmm1,qword ptr [rip+hf_zero]
 jbe .Lfi_bad
 # Require eta*L<1, L=kappa*pi^2*(2/eps+1/eps^2).
 movsd xmm2,qword ptr [rip+hf_one]
 divsd xmm2,xmm0
 movapd xmm3,xmm2
 mulsd xmm3,xmm2
 addsd xmm2,xmm2
 addsd xmm3,xmm2
 mulsd xmm3,qword ptr [rip+hf_kappa]
 mulsd xmm3,qword ptr [rip+hf_pi]
 mulsd xmm3,qword ptr [rip+hf_pi]
 mulsd xmm3,xmm1
 ucomisd xmm3,qword ptr [rip+hf_one]
 jp .Lfi_bad
 jae .Lfi_bad
 mov eax,1
 jmp .Lfi_out
.Lfi_close_bad:
 mov rdi,rbx
 call fclose@PLT
.Lfi_bad:
 xor eax,eax
.Lfi_out:
 pop r12
 pop rbx
 pop rbp
 ret

# phase_history.baker: (x,y) -> (2x-b,(y+b)/2), b=floor(2x)
.type hf_baker,@function
hf_baker:
 addsd xmm0,xmm0
 ucomisd xmm0,qword ptr [rip+hf_one]
 jb .Lbk_half
 subsd xmm0,qword ptr [rip+hf_one]
 addsd xmm1,qword ptr [rip+hf_one]
.Lbk_half:
 mulsd xmm1,qword ptr [rip+hf_half]
 ret

# A(u,v,eps)=-kappa*ln((R+eps)/(1+eps)); xmm0,xmm1,xmm2 inputs.
.type hf_action,@function
hf_action:
 push rbp
 mov rbp,rsp
 sub rsp,16
 movsd qword ptr [rbp-8],xmm2
 subsd xmm0,xmm1
 mulsd xmm0,qword ptr [rip+hf_pi]
 addsd xmm0,xmm0
 call cos@PLT
 addsd xmm0,qword ptr [rip+hf_one]
 mulsd xmm0,qword ptr [rip+hf_half]
 addsd xmm0,qword ptr [rbp-8]
 movsd xmm1,qword ptr [rbp-8]
 addsd xmm1,qword ptr [rip+hf_one]
 divsd xmm0,xmm1
 call log@PLT
 mulsd xmm0,qword ptr [rip+hf_kappa]
 xorpd xmm1,xmm1
 subsd xmm1,xmm0
 movapd xmm0,xmm1
 leave
 ret

# phase_history.projective_kick: (u,v,eta,eps) -> (u-eta*dA/du mod 1,v).
.type hf_kick,@function
hf_kick:
 ucomisd xmm2,qword ptr [rip+hf_zero]
 je .Lkick_zero
 push rbp
 mov rbp,rsp
 sub rsp,48
 movsd qword ptr [rbp-8],xmm0
 movsd qword ptr [rbp-16],xmm1
 movsd qword ptr [rbp-24],xmm2
 movsd qword ptr [rbp-32],xmm3
 subsd xmm0,xmm1
 mulsd xmm0,qword ptr [rip+hf_pi]
 addsd xmm0,xmm0
 movsd qword ptr [rbp-40],xmm0
 call cos@PLT
 addsd xmm0,qword ptr [rip+hf_one]
 mulsd xmm0,qword ptr [rip+hf_half]
 addsd xmm0,qword ptr [rbp-32]
 movsd qword ptr [rbp-48],xmm0
 movsd xmm0,qword ptr [rbp-40]
 call sin@PLT
 mulsd xmm0,qword ptr [rip+hf_kappa]
 mulsd xmm0,qword ptr [rip+hf_pi]
 divsd xmm0,qword ptr [rbp-48]
 mulsd xmm0,qword ptr [rbp-24]
 movsd xmm1,qword ptr [rbp-8]
 subsd xmm1,xmm0
 roundsd xmm0,xmm1,1
 subsd xmm1,xmm0
 movapd xmm0,xmm1
 movsd xmm1,qword ptr [rbp-16]
 leave
.Lkick_zero:
 ret

# Lower the 32 identical graph steps in each arm; retain graph order and exact outputs.
# xmm0=x,xmm1=y,xmm2=eta,xmm3=eps,edi=arm index.
.type hf_lane,@function
hf_lane:
 push rbp
 mov rbp,rsp
 push rbx
 push r12
 sub rsp,64
 mov ebx,edi
 movsd qword ptr [rbp-24],xmm0
 movsd qword ptr [rbp-32],xmm1
 movsd qword ptr [rbp-40],xmm2
 movsd qword ptr [rbp-48],xmm3
 xor r12d,r12d
.Llane_loop:
 movsd xmm0,qword ptr [rbp-24]
 movsd xmm1,qword ptr [rbp-32]
 call hf_baker
 movsd qword ptr [rbp-24],xmm0
 movsd qword ptr [rbp-32],xmm1
 # Independent local diagnostic: potential before kick.
 movsd xmm2,qword ptr [rbp-48]
 call hf_action
 movsd qword ptr [rbp-56],xmm0
 movsd xmm0,qword ptr [rbp-24]
 movsd xmm1,qword ptr [rbp-32]
 movsd xmm2,qword ptr [rbp-40]
 movsd xmm3,qword ptr [rbp-48]
 call hf_kick
 # Reject nonfinite and out-of-carrier outputs (including a rounded y=1).
 ucomisd xmm0,qword ptr [rip+hf_zero]
 jp .Llane_bad
 jb .Llane_bad
 ucomisd xmm0,qword ptr [rip+hf_one]
 jae .Llane_bad
 ucomisd xmm1,qword ptr [rip+hf_zero]
 jp .Llane_bad
 jb .Llane_bad
 ucomisd xmm1,qword ptr [rip+hf_one]
 jae .Llane_bad
 movsd qword ptr [rbp-24],xmm0
 movsd qword ptr [rbp-32],xmm1
 test r12d,r12d
 jne .Llane_no_first
 lea rax,[rip+hf_first]
 movsd qword ptr [rax+rbx*8],xmm0
.Llane_no_first:
 movsd xmm2,qword ptr [rbp-48]
 call hf_action
 movsd xmm1,qword ptr [rbp-56]
 subsd xmm1,xmm0
 movsd xmm2,qword ptr [rip+hf_tol]
 xorpd xmm3,xmm3
 subsd xmm3,xmm2
 ucomisd xmm1,xmm3
 jp .Llane_bad
 jb .Llane_bad
 ucomisd xmm1,qword ptr [rip+hf_minimum]
 jae .Llane_min_done
 movsd qword ptr [rip+hf_minimum],xmm1
.Llane_min_done:
 inc qword ptr [rip+hf_kick_count]
 inc r12d
 cmp r12d,32
 jl .Llane_loop
 lea rax,[rip+hf_final]
 mov edx,ebx
 shl edx,4
 movsd xmm0,qword ptr [rbp-24]
 movsd xmm1,qword ptr [rbp-32]
 movsd qword ptr [rax+rdx],xmm0
 movsd qword ptr [rax+rdx+8],xmm1
 mov eax,1
 jmp .Llane_out
.Llane_bad:
 xor eax,eax
.Llane_out:
 add rsp,64
 pop r12
 pop rbx
 pop rbp
 ret

.type hotel_feedback_main,@function
hotel_feedback_main:
 push rbp
 mov rbp,rsp
 push rbx
 push r12
 mov r12,rsi
 mov rdi,qword ptr [r12+8]
 lea rsi,[rip+hf_flag]
 call strcmp@PLT
 test eax,eax
 jne .Lmain_bad
 mov rdi,qword ptr [r12+16]
 call hf_preflight
 test eax,eax
 jz .Lmain_bad
 mov rdi,qword ptr [r12+24]
 call hf_fixture
 test eax,eax
 jz .Lmain_bad
 # SOURCE + active/history projections: graph assertions SAME_X and DIFF_H.
 movsd xmm0,qword ptr [rip+hf_values]
 ucomisd xmm0,qword ptr [rip+hf_values+16]
 jne .Lmain_bad
 movsd xmm0,qword ptr [rip+hf_values+8]
 ucomisd xmm0,qword ptr [rip+hf_values+24]
 je .Lmain_bad
 xor ebx,ebx
.Lmain_lanes:
 lea rax,[rip+hf_values]
 mov edx,ebx
 and edx,1
 shl edx,4
 movsd xmm0,qword ptr [rax+rdx]
 movsd xmm1,qword ptr [rax+rdx+8]
 xorpd xmm2,xmm2
 cmp ebx,2
 jb .Lmain_eta_ready
 movsd xmm2,qword ptr [rip+hf_values+40]
.Lmain_eta_ready:
 movsd xmm3,qword ptr [rip+hf_values+32]
 mov edi,ebx
 call hf_lane
 test eax,eax
 jz .Lmain_bad
 inc ebx
 cmp ebx,4
 jl .Lmain_lanes
 # Graph assertions CONTROL and CAUSAL_DIFFERENCE.
 movsd xmm0,qword ptr [rip+hf_first]
 ucomisd xmm0,qword ptr [rip+hf_first+8]
 jne .Lmain_bad
 movsd xmm0,qword ptr [rip+hf_first+16]
 ucomisd xmm0,qword ptr [rip+hf_first+24]
 je .Lmain_bad
 cmp qword ptr [rip+hf_kick_count],128
 jne .Lmain_bad
 # EMIT each lane's final value only after all assertions have passed.
 xor ebx,ebx
.Lmain_emit:
 lea rax,[rip+hf_first]
 movsd xmm0,qword ptr [rax+rbx*8]
 lea rax,[rip+hf_final]
 mov edx,ebx
 shl edx,4
 movsd xmm1,qword ptr [rax+rdx]
 movsd xmm2,qword ptr [rax+rdx+8]
 lea rdi,[rip+hf_row]
 mov esi,ebx
 mov eax,3
 call printf@PLT
 inc ebx
 cmp ebx,4
 jl .Lmain_emit
 lea rdi,[rip+hf_min]
 movsd xmm0,qword ptr [rip+hf_minimum]
 mov eax,1
 call printf@PLT
 lea rdi,[rip+hf_summary]
 xor eax,eax
 call printf@PLT
 xor eax,eax
 jmp .Lmain_out
.Lmain_bad:
 lea rdi,[rip+hf_fail]
 call puts@PLT
 mov eax,23
.Lmain_out:
 pop r12
 pop rbx
 pop rbp
 ret
.section .note.GNU-stack,"",@progbits
