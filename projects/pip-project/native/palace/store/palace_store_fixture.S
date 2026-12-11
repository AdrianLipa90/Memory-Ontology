.intel_syntax noprefix
# Isolated PNStore media conformance adapter. Only synthetic rows; no PAUX admission.
# Uses exact upstream PNStore media core. Never opens live AUX or owner stores.
.section .rodata
init_cmd: .asciz "init"
append_cmd: .asciz "append"
prepare_cmd: .asciz "prepare"
restore_cmd: .asciz "restore"
failed: .asciz "BLOCKED: fixture media or occurrence mismatch\n"
failed_end:
.section .bss
.align 16
media: .skip 65536
row: .skip 353
ids: .skip 64
.section .text
.global main
.extern strcmp, pnstore_format, pnstore_verify_super, pnstore_recover
.extern pnstore_validate_extent, pnstore_prepare_commit, pnstore_publish_head, memcmp
# Syscalls: open, read, write, close, pwrite64, fsync, flock, lseek.
# Test-only single image, exclusive lock, exact bounded sizes.
main:
 push rbp
 mov rbp,rsp
 push rbx
 push r12
 push r13
 push r14
 push r15
 sub rsp,24
 mov r12,rsi
 mov ebx,edi
 mov r13,-1
 mov r14,-1
 cmp ebx,3
 jb .Lbad
 mov rdi,[r12+8]
 lea rsi,[rip+init_cmd]
 call strcmp@PLT
 test eax,eax
 jz .Linit
 # Existing image. Restore is read-only at the OS boundary.
 mov rdi,[r12+8]
 lea rsi,[rip+restore_cmd]
 call strcmp@PLT
 xor r15d,r15d
 test eax,eax
 jnz .Lwritable
 cmp ebx,3
 jne .Lbad
 jmp .Lopen
.Lwritable:
 cmp ebx,4
 jne .Lbad
 mov r15d,1
 mov rdi,[r12+8]
 lea rsi,[rip+append_cmd]
 call strcmp@PLT
 test eax,eax
 jz .Lopen
 mov rdi,[r12+8]
 lea rsi,[rip+prepare_cmd]
 call strcmp@PLT
 test eax,eax
 jnz .Lbad
 mov r15d,2
.Lopen:
 mov eax,2
 mov rdi,[r12+16]
 xor esi,esi
 test r15d,r15d
 jz .Lopen_flags
 mov esi,2
.Lopen_flags:
 or esi,0x20000 # O_NOFOLLOW
 syscall
 test rax,rax
 js .Lbad
 mov r13,rax
 mov eax,73
 mov rdi,r13
 mov esi,2 # LOCK_EX
 syscall
 test rax,rax
 js .Lbad
 mov eax,8
 mov rdi,r13
 xor esi,esi
 mov edx,2
 syscall
 cmp rax,65536
 jne .Lbad
 mov eax,8
 mov rdi,r13
 xor esi,esi
 xor edx,edx
 syscall
 test rax,rax
 jne .Lbad
 xor eax,eax
 mov rdi,r13
 lea rsi,[rip+media]
 mov edx,65536
 syscall
 cmp rax,65536
 jne .Lbad
 lea rdi,[rip+media]
 mov esi,65536
 call pnstore_verify_super
 test eax,eax
 jz .Lbad
 lea rdi,[rip+media]
 call pnstore_recover
 cmp rax,15
 ja .Lbad
 mov [rsp],rax # current generation
 test rax,rax
 jnz .Lhave_head
 # Empty recovery is valid only with both HEAD slots entirely zero.
 lea rdi,[rip+media+512]
 xor eax,eax
 mov ecx,1024
 repe scasb
 jne .Lbad
.Lhave_head:
 # Check each recovered prefix row and immutable lineage. No competing index.
 mov rbx,1
.Lscan:
 cmp rbx,[rsp]
 ja .Lscanned
 lea rdi,[rip+media]
 mov rsi,rbx
 shl rsi,12
 call pnstore_validate_extent
 test eax,eax
 jz .Lbad
 lea rdi,[rip+media]
 mov rax,rbx
 shl rax,12
 add rdi,rax
 cmp [rdi+8],rbx
 jne .Lbad
 lea rax,[rbx-1]
 cmp [rdi+16],rax
 jne .Lbad
 cmp dword ptr [rdi+88],352
 jne .Lbad
 add rdi,96
 mov rsi,rbx
 call validate_row
 test eax,eax
 jz .Lbad
 inc rbx
 jmp .Lscan
.Lscanned:
 test r15d,r15d
 jz .Lrestore
 # An append fixture is one exact row, independent of the proposed phase.
 mov eax,2
 mov rdi,[r12+24]
 mov esi,0x20000
 syscall
 test rax,rax
 js .Lbad
 mov r14,rax
 xor eax,eax
 mov rdi,r14
 lea rsi,[rip+row]
 mov edx,353
 syscall
 cmp rax,352
 jne .Lbad
 mov eax,3
 mov rdi,r14
 syscall
 mov r14,-1
 mov rbx,[rip+row+16]
 cmp rbx,14
 ja .Lbad
 inc rbx
 lea rdi,[rip+row]
 mov rsi,rbx
 call validate_row
 test eax,eax
 jz .Lbad
 # Fixture IDs are opaque deterministic tokens, not cryptographic checkpoint IDs.
 mov [rip+ids],rbx
 mov [rip+ids+32],rbx
 # Repeated generation must match the exact stored row, never a different one.
 cmp rbx,[rsp]
 ja .Lnew
 lea rdi,[rip+media]
 mov rax,rbx
 shl rax,12
 lea rdi,[rdi+rax+96]
 lea rsi,[rip+row]
 mov edx,352
 call memcmp@PLT
 test eax,eax
 jnz .Lbad
 jmp .Lprepare
.Lnew:
 mov rax,[rsp]
 inc rax
 cmp rbx,rax
 jne .Lbad
 # Do not overwrite a nonempty tail (including interrupted/corrupt extent).
 lea rdi,[rip+media]
 mov rax,rbx
 shl rax,12
 add rdi,rax
 xor eax,eax
 mov ecx,4096
 repe scasb
 jne .Lbad
.Lprepare:
 lea rdi,[rip+media]
 lea rsi,[rip+ids]
 lea rdx,[rip+ids+32]
 lea rcx,[rip+row]
 mov r8d,352
 call pnstore_prepare_commit
 cmp rax,rbx
 jne .Lbad
 cmp rcx,2
 je .Lreplay
 cmp rcx,1
 jne .Lbad
 mov [rsp+8],rdx
 mov r10,rdx
 lea rsi,[rip+media]
 add rsi,rdx
 mov rdi,r13
 mov edx,4096
 mov eax,18
 syscall
 cmp rax,4096
 jne .Lbad
 mov eax,74
 mov rdi,r13
 syscall
 test rax,rax
 js .Lbad
 cmp r15d,2 # simulate exit after durable extent, before publishing HEAD
 je .Lok
 lea rdi,[rip+media]
 mov rsi,rbx
 mov rdx,[rsp+8]
 call pnstore_publish_head
 cmp rax,rbx
 jne .Lbad
 mov r10d,512
 test bl,1
 jnz .Lhead_slot
 mov r10d,1024
.Lhead_slot:
 lea rsi,[rip+media]
 add rsi,r10
 mov rdi,r13
 mov edx,512
 mov eax,18
 syscall
 cmp rax,512
 jne .Lbad
 mov eax,74
 mov rdi,r13
 syscall
 test rax,rax
 js .Lbad
 jmp .Lok
.Lreplay:
 cmp rbx,[rsp]
 ja .Lbad
 jmp .Lok
.Lrestore:
 # Return only rows in the recovered committed prefix, in generation order.
 mov rbx,1
.Lrestore_loop:
 cmp rbx,[rsp]
 ja .Lok
 lea rsi,[rip+media]
 mov rax,rbx
 shl rax,12
 lea rsi,[rsi+rax+96]
 mov eax,1
 mov edi,1
 mov edx,352
 syscall
 cmp rax,352
 jne .Lbad
 inc rbx
 jmp .Lrestore_loop
.Linit:
 cmp ebx,3
 jne .Lbad
 lea rdi,[rip+media]
 mov esi,65536
 call pnstore_format
 test eax,eax
 jz .Lbad
 mov eax,2
 mov rdi,[r12+16]
 mov esi,0x200c1 # O_NOFOLLOW|O_EXCL|O_CREAT|O_WRONLY
 mov edx,0600
 syscall
 test rax,rax
 js .Lbad
 mov r13,rax
 mov eax,1
 mov rdi,r13
 lea rsi,[rip+media]
 mov edx,65536
 syscall
 cmp rax,65536
 jne .Lbad
 mov eax,74
 mov rdi,r13
 syscall
 test rax,rax
 js .Lbad
.Lok:
 xor ebx,ebx
 jmp .Lexit
.Lbad:
 mov eax,1
 mov edi,2
 lea rsi,[rip+failed]
 mov edx,failed_end-failed-1
 syscall
 mov ebx,23
.Lexit:
 test r14,r14
 js .Lclose_media
 mov eax,3
 mov rdi,r14
 syscall
.Lclose_media:
 test r13,r13
 js .Lreturn
 mov eax,3
 mov rdi,r13
 syscall
.Lreturn:
 mov eax,ebx
 add rsp,24
 pop r15
 pop r14
 pop r13
 pop r12
 pop rbx
 pop rbp
 ret
# rdi=row, rsi=one-based generation. Preserve all exact phase bytes.
validate_row:
 lea rax,[rsi-1]
 cmp [rdi+16],rax
 jne .Linvalid
 lea rcx,[rax-1]
 cmp [rdi],rcx
 jne .Linvalid
 test rax,rax
 jnz .Lnot_root
 cmp qword ptr [rdi+8],-1
 jne .Linvalid
 jmp .Lsign
.Lnot_root:
 cmp [rdi+8],rax
 jne .Linvalid
.Lsign:
 mov rcx,rax
 and ecx,1
 add ecx,ecx
 neg ecx
 inc ecx
 movsxd rcx,ecx
 cmp [rdi+24],rcx
 jne .Linvalid
 add rax,rax
 cmp [rdi+32],rax
 jne .Linvalid
 cmp qword ptr [rdi+40],0
 je .Linvalid
 mov rcx,[rdi+48]
 cmp rcx,62
 ja .Linvalid
 mov eax,1
 shl rax,cl
 cmp [rdi+56],rax
 jae .Linvalid
 xor ecx,ecx
 mov rdx,0x7ff0000000000000
.Lfinite:
 mov rax,[rdi+64+rcx*8]
 and rax,rdx
 cmp rax,rdx
 je .Linvalid
 inc ecx
 cmp ecx,36
 jb .Lfinite
 mov eax,1
 ret
.Linvalid:
 xor eax,eax
 ret
.section .note.GNU-stack,"",@progbits
