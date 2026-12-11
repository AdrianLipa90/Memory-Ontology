# Fixed PNV graph lowering over one caller-owned serial occurrence snapshot.
# No guest book, no write, no phase inference. Fixture ABI only (see README).
.include "hotel_feedback_native.S"
.section .rodata
hc_cycle: .asciz "--hotel-cycle"
hc_advance: .asciz "--hotel-advance"
hc_bad: .asciz "BLOCKED: Hotel snapshot, graph or value domain"
hc_out: .asciz "NOW=%lu MEMORY=%lu OBJECT=%lu PARENT=%ld ROOM=%lu PHASE_PI=%lu/%lu DISTANCE=%lu/%lu\n"
hc_phase: .asciz "RELATION=%.17g PROJECTION=%.17g OVERLAP=%.17g POTENTIAL=%.17g NEXT_X=%.17g HISTORY=%.17g\n"
hc_node: .asciz "%s=(%ld,%ld,%lu,%ld,%lu,%lu) DEPTH=%lu K=%lu PHASE=%.17g\n"
hc_now_label: .asciz "NOW_NODE"
hc_mem_label: .asciz "MEMORY_NODE"
hc_append: .asciz "HOTEL=%lu NOW=(%lu,%lu,%lu,%ld,%lu,%lu) OBSERVATION=(%lu,%lu) WRITE=NONE\n"
hc_max: .double 1.0
hc_graph:
.incbin "PIP_HOTEL_OCCURRENCE_CYCLE_V0_4.pnv"
hc_graph_end:
hc_adv_graph:
.incbin "PIP_HOTEL_ADVANCE_V0_3.pnv"
hc_adv_end:
.section .bss
.align 8
hc_buf: .skip 18505
hc_gbuf: .skip 4096
hc_mode: .skip 8
hc_now: .skip 8
hc_mem: .skip 8
hc_room: .skip 8
hc_num: .skip 8
hc_den: .skip 8
hc_dnum: .skip 8
hc_dden: .skip 8
hc_rel: .skip 8
hc_proj: .skip 8
hc_overlap: .skip 8
hc_potential: .skip 8
hc_next: .skip 8
hc_hist: .skip 8
.section .text
.global hotel_native_dispatch
# dispatch keeps legacy and previous feedback paths intact.
hotel_native_dispatch:
 push rbx
 mov rbx,rsi
 mov rdi,[rbx+8]
 lea rsi,[rip+hc_cycle]
 call strcmp@PLT
 test eax,eax
 jz .Lcycle_mode
 mov rdi,[rbx+8]
 lea rsi,[rip+hc_advance]
 call strcmp@PLT
 test eax,eax
 jz .Ladvance_mode
 mov rsi,rbx
 mov edi,4
 pop rbx
 jmp hotel_feedback_main
.Lcycle_mode:
 mov qword ptr [rip+hc_mode],0
 jmp .Lhc_begin
.Ladvance_mode:
 mov qword ptr [rip+hc_mode],1
.Lhc_begin:
 # exact graph compare; hc_read_file returns length or -1.
 mov rdi,[rbx+16]
 lea rsi,[rip+hc_gbuf]
 mov edx,4096
 call hc_read_file
 lea rsi,[rip+hc_graph]
 mov edx,hc_graph_end-hc_graph
 cmp qword ptr [rip+hc_mode],0
 je .Lhc_graph
 lea rsi,[rip+hc_adv_graph]
 mov edx,hc_adv_end-hc_adv_graph
.Lhc_graph:
 cmp rax,rdx
 jne .Lhc_fail
 lea rdi,[rip+hc_gbuf]
 call memcmp@PLT
 test eax,eax
 jne .Lhc_fail
 mov rdi,[rbx+24]
 lea rsi,[rip+hc_buf]
 mov edx,18505
 call hc_read_file
 cmp rax,56
 jb .Lhc_fail
 lea r8,[rip+hc_buf]
 mov rcx,[r8]
 cmp rcx,1
 jb .Lhc_fail
 cmp rcx,256
 ja .Lhc_fail
 imul rdx,rcx,72
 add rdx,56
 cmp rax,rdx
 jne .Lhc_fail
 lea rdx,[rcx-1]
 cmp [r8+8],rdx
 jne .Lhc_fail
 cmp [r8+16],rcx
 jae .Lhc_fail
 # validate every occupied row, including exact winding, sign, parent and room.
 xor r9d,r9d
 lea r10,[r8+56]
.Lhc_rows:
 cmp [r10+16],r9
 jne .Lhc_fail
 lea rax,[r9-1]
 cmp [r10],rax
 jne .Lhc_fail
 test r9,r9
 jnz .Lhc_nonroot
 cmp qword ptr [r10+8],-1
 jne .Lhc_fail
 jmp .Lhc_sign
.Lhc_nonroot:
 cmp [r10+8],r9
 jne .Lhc_fail
.Lhc_sign:
 mov eax,r9d
 and eax,1
 add eax,eax
 neg eax
 inc eax
 cdqe
 cmp [r10+24],rax
 jne .Lhc_fail
 lea rax,[r9+r9]
 cmp [r10+32],rax
 jne .Lhc_fail
 cmp qword ptr [r10+40],0
 je .Lhc_fail
 mov rcx,[r10+48]
 cmp rcx,62
 ja .Lhc_fail
 mov eax,1
 shl rax,cl
 cmp [r10+56],rax
 jae .Lhc_fail
 movsd xmm0,[r10+64]
 xorpd xmm1,xmm1
 ucomisd xmm0,xmm1
 jp .Lhc_fail
 jb .Lhc_fail
 ucomisd xmm0,[rip+hc_max]
 jae .Lhc_fail
 inc r9
 add r10,72
 cmp r9,[r8]
 jb .Lhc_rows
 # select NOW and recalled occurrence from same immutable chain.
 imul rax,[r8+8],72
 lea rax,[r8+rax+56]
 mov [rip+hc_now],rax
 imul rax,[r8+16],72
 lea rax,[r8+rax+56]
 mov [rip+hc_mem],rax
 cmp qword ptr [rip+hc_mode],1
 je .Lhc_append
 # check finite parameter domain for eta>=0, eps>0, eta*L<1.
 movsd xmm0,[r8+32]
 xorpd xmm1,xmm1
 ucomisd xmm0,xmm1
 jp .Lhc_fail
 jbe .Lhc_fail
 mov rax,[r8+32]
 mov rdx,0x7ff0000000000000
 and rax,rdx
 cmp rax,rdx
 je .Lhc_fail
 movsd xmm1,[r8+24]
 xorpd xmm2,xmm2
 ucomisd xmm1,xmm2
 jp .Lhc_fail
 jb .Lhc_fail
 mov rax,[r8+24]
 and rax,rdx
 cmp rax,rdx
 je .Lhc_fail
 ucomisd xmm1,xmm2
 je .Lhc_params_ok
 movsd xmm2,[rip+hf_one]
 divsd xmm2,xmm0
 movapd xmm3,xmm2
 mulsd xmm3,xmm2
 addsd xmm2,xmm2
 addsd xmm3,xmm2
 mulsd xmm3,[rip+hf_kappa]
 mulsd xmm3,[rip+hf_pi]
 mulsd xmm3,[rip+hf_pi]
 mulsd xmm3,xmm1
 ucomisd xmm3,[rip+hf_one]
 jp .Lhc_fail
 jae .Lhc_fail
.Lhc_params_ok:
 # Euler room index, exact root angle; prefix metric on LSB-first words.
 mov rsi,[rip+hc_mem]
 mov rdi,[rip+hc_now]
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
 jnz .Lhc_diff
 mov rax,[rdi+48]
 cmp rax,[rsi+48]
 jne .Lhc_dist
 mov qword ptr [rip+hc_dnum],0
 xor ecx,ecx
 jmp .Lhc_dist
.Lhc_diff:
 bsf rax,rax
 cmp rax,rcx
 cmovb rcx,rax
.Lhc_dist:
 mov eax,1
 shl rax,cl
 mov [rip+hc_dden],rax
 # phase readout explicitly supplied by owner, not inferred from genealogy.
 movsd xmm0,[rdi+64]
 subsd xmm0,[rsi+64]
 movsd [rip+hc_rel],xmm0
 mulsd xmm0,[rip+hf_pi]
 addsd xmm0,xmm0
 call cos@PLT
 movsd [rip+hc_proj],xmm0
 addsd xmm0,[rip+hf_one]
 mulsd xmm0,[rip+hf_half]
 movsd [rip+hc_overlap],xmm0
 mov rdi,[rip+hc_now]
 mov rsi,[rip+hc_mem]
 movsd xmm0,[rdi+64]
 movsd xmm1,[rsi+64]
 movsd xmm2,[rip+hc_buf+32]
 call hf_action
 ucomisd xmm0,xmm0
 jp .Lhc_fail
 movq rax,xmm0
 mov rdx,0x7ff0000000000000
 and rax,rdx
 cmp rax,rdx
 je .Lhc_fail
 movsd [rip+hc_potential],xmm0
 mov rdi,[rip+hc_now]
 mov rsi,[rip+hc_mem]
 movsd xmm0,[rdi+64]
 movsd xmm1,[rsi+64]
 call hf_baker
 movsd xmm2,[rip+hc_buf+24]
 movsd xmm3,[rip+hc_buf+32]
 call hf_kick
 ucomisd xmm0,[rip+hf_zero]
 jp .Lhc_fail
 jb .Lhc_fail
 ucomisd xmm0,[rip+hf_one]
 jae .Lhc_fail
 ucomisd xmm1,[rip+hf_zero]
 jp .Lhc_fail
 jb .Lhc_fail
 ucomisd xmm1,[rip+hf_one]
 jae .Lhc_fail
 movsd [rip+hc_next],xmm0
 movsd [rip+hc_hist],xmm1
 # Emit metadata and read-only result. Stack alignment: 8 entry push +32 args.
 mov rdi,[rip+hc_now]
 mov rax,[rip+hc_mem]
 mov rsi,[rdi+16]
 mov rdx,[rax+16]
 mov rcx,[rax+40]
 mov r8,[rax]
 mov r9,[rip+hc_room]
 sub rsp,32
 mov rax,[rip+hc_num]
 mov [rsp],rax
 mov rax,[rip+hc_den]
 mov [rsp+8],rax
 mov rax,[rip+hc_dnum]
 mov [rsp+16],rax
 mov rax,[rip+hc_dden]
 mov [rsp+24],rax
 lea rdi,[rip+hc_out]
 xor eax,eax
 call printf@PLT
 add rsp,32
 lea rdi,[rip+hc_now_label]
 mov rsi,[rip+hc_now]
 call hc_emit_node
 lea rdi,[rip+hc_mem_label]
 mov rsi,[rip+hc_mem]
 call hc_emit_node
 lea rdi,[rip+hc_phase]
 movsd xmm0,[rip+hc_rel]
 movsd xmm1,[rip+hc_proj]
 movsd xmm2,[rip+hc_overlap]
 movsd xmm3,[rip+hc_potential]
 movsd xmm4,[rip+hc_next]
 movsd xmm5,[rip+hc_hist]
 mov eax,6
 call printf@PLT
 jmp .Lhc_ok
.Lhc_append:
 # Separate explicit realized object/observation. No durable mutation.
 mov rax,[rip+hc_now]
 mov rsi,[rax+16]
 mov r9,[rax+24]
 neg r9
 mov rdx,rsi
 lea rcx,[rsi+1]
 mov r8,rcx
 mov rax,[rip+hc_buf+40]
 test rax,rax
 jz .Lhc_fail
 mov r10,[rip+hc_buf+48]
 test r10,r10
 jz .Lhc_fail
 sub rsp,32
 lea r11,[rcx+rcx]
 mov [rsp],r11
 mov [rsp+8],rax
 mov [rsp+16],rcx
 mov [rsp+24],r10
 lea rdi,[rip+hc_append]
 xor eax,eax
 call printf@PLT
 add rsp,32
.Lhc_ok:
 xor eax,eax
 pop rbx
 ret
.Lhc_fail:
 lea rdi,[rip+hc_bad]
 call puts@PLT
 mov eax,23
 pop rbx
 ret
# Emit full original six-slot occurrence, explicit room and phase readouts.
# rdi=label, rsi=row.
hc_emit_node:
 push rbx
 mov rbx,rsi
 mov rsi,rdi
 mov rdx,[rbx]
 mov rcx,[rbx+8]
 mov r8,[rbx+16]
 mov r9,[rbx+24]
 sub rsp,32
 mov rax,[rbx+32]
 mov [rsp],rax
 mov rax,[rbx+40]
 mov [rsp+8],rax
 mov rax,[rbx+48]
 mov [rsp+16],rax
 mov rax,[rbx+56]
 mov [rsp+24],rax
 movsd xmm0,[rbx+64]
 lea rdi,[rip+hc_node]
 mov eax,1
 call printf@PLT
 add rsp,32
 pop rbx
 ret

# Read at most capacity; full or error rejected. Caller validates exact lengths.
# rdi=path,rsi=buffer,rdx=capacity; returns signed size or -1.
hc_read_file:
 push rbp
 mov rbp,rsp
 push rbx
 push r12
 push r13
 push r14
 mov r12,rsi
 mov r13,rdx
 lea rsi,[rip+hf_read]
 call fopen@PLT
 test rax,rax
 jz .Lrf_bad
 mov rbx,rax
 mov rdi,r12
 mov esi,1
 mov rdx,r13
 mov rcx,rbx
 call fread@PLT
 mov r14,rax
 mov rdi,rbx
 call ferror@PLT
 test eax,eax
 jnz .Lrf_close_bad
 cmp r14,r13
 jae .Lrf_close_bad
 mov rdi,rbx
 call fclose@PLT
 mov rax,r14
 jmp .Lrf_out
.Lrf_close_bad:
 mov rdi,rbx
 call fclose@PLT
.Lrf_bad:
 mov rax,-1
.Lrf_out:
 pop r14
 pop r13
 pop r12
 pop rbx
 pop rbp
 ret
.section .note.GNU-stack,"",@progbits
