default rel

section .data
  value_a     dq 100
  value_b     dq 250
  value_c     dq 500
  byte_data   db 0x3A
  word_data   dw 0x1234
  
  numbers   dq 10, 20, 30, 40, 50
  
  bit_a   db 0x3C
  bit_b   db 0x0F
  
section .bss
  ; addressing mode results
  direct_result     resq 1
  indirect_result   resq 1
  indexed_result    resq 1
  second_element    resq 1
  third_element     resq 1
  fifth_element     resq 1
  
  ; flag experiments
  sub_zero_result   resq 1
  borrow_result     resw 1
  overflow_result   resb 1
  zf_test_flags     resb 4
  borrow_flags      resb 4
  of_test_flags     resb 4
  
  ; bitwise results
  and_result   resb 1
  or_result    resb 1
  xor_result   resb 1
  not_result   resb 1
  
section .text
global main

main: 
  mov  rbp, rsp
  push rbx
  
  ; Register operations
  ; task 1: register assignment
  mov rax, [value_a]
  mov rbx, [value_b]
  mov rcx, [value_c]
  xor edx, edx
  mov al, [byte_data]
  mov dx, [word_data]
  
  ; task 2: register relationships
  mov rax, 0x123456789ABCDEF0
  mov al, 0x55
  mov ax, 0x1122
  mov eax, 0xAABBCCDD
  nop
  
  mov rbx, 0x1111222233334444
  mov bl, 0xAA
  mov bh, 0xBB
  mov bx, 0xCCCC
  mov ebx, 0xDDDDDDDD
  
  mov rcx, 0x5555666677778888
  mov cl, 0xAA
  mov ch, 0xBB
  mov cx, 0xCCCC
  mov ecx, 0xDDDDDDDD
  
  mov rdx, 0x9999AAAABBBBCCCC
  mov dl, 0x11
  mov dh, 0x22
  mov dx, 0x3333
  mov edx, 0x44444444
  
  ; Addressing modes
  ; register and immediate addressing
  mov rax, rbx
  mov rcx, 100
  mov rdx, 0x1234
  
  ; direct memory addressing
  mov rax, [numbers]
  mov [direct_result], rax
  
  ; register indirect addressing
  lea rbx, [numbers]
  mov rax, [rbx]
  mov [indirect_result], rax
  
  ; based-indexed addressing 
  mov rcx, 2
  mov rax, [rbx + rcx*8]
  mov [indexed_result], rax
  
  ; displacement and indexed addressing
  mov rax, [rbx + 8]
  mov [second_element], rax
  mov rcx, 1
  mov rax, [rbx + rcx*8 + 8]
  mov [third_element], rax
  mov rcx, 2
  mov rax, [rbx + rcx*8 + 16]
  mov [fifth_element], rax
  
  ; Processor flags
  ; zero flag
  mov  rax, 25
  sub  rax, 25
  setz byte [zf_test_flags]
  setc byte [zf_test_flags + 1]
  sets byte [zf_test_flags + 2]
  seto byte [zf_test_flags + 3]
  mov  [sub_zero_result], rax
  
  ; carry flag and sign flag
  mov  ax, 3
  sub  ax, 5
  setz byte [borrow_flags]
  setc byte [borrow_flags + 1]
  sets byte [borrow_flags + 2]
  seto byte [borrow_flags + 3]
  mov  [borrow_result], ax
  
  ; overflow flag
  mov  al, 127
  add  al, 1
  setz byte [of_test_flags]
  setc byte [of_test_flags + 1]
  sets byte [of_test_flags + 2]
  seto byte [of_test_flags + 3]
  mov  [overflow_result], al
  
  ; Bitwise operations
  mov al, [bit_a]
  and al, [bit_b]
  mov [and_result], al
  
  mov al, [bit_a]
  or  al, [bit_b]
  mov [or_result], al
  
  mov al, [bit_a]
  xor al, [bit_b]
  mov [xor_result], al
  
  mov al, [bit_a]
  not al
  mov [not_result], al
  
  pop rbx
  xor eax, eax
  ret