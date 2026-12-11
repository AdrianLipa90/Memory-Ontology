.text
.globl prepare
.type prepare,@function
prepare:
 push %r9
 call pnstore_prepare_commit
 pop %r9
 mov %rax,0(%r9)
 mov %rdx,8(%r9)
 mov %rcx,16(%r9)
 ret
.section .note.GNU-stack,"",@progbits
