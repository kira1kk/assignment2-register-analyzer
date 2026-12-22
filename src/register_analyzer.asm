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
  of_tests_flags    resb 4
  
  ; bitwise results
  and_result   resb 1
  or_result    resb 1
  xor_result   resb 1
  not_result   resb 1
  
section .text
global main

main: 
  mov rbp, rsp
  
  xor eax, eax
  ret