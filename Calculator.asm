.486
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
include \masm32\include\masm32.inc
include \masm32\include\user32.inc
includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\masm32.lib
includelib \masm32\lib\user32.lib

.data

num1    dd 0
num2    dd 0
operation dd 0

result_num dd 0
remainder_num dd 0

prompt1      db "Enter first number: ", 0
prompt2      db "Enter second number: ", 0
prompt_op    db "Enter operation (1=ADD,2=SUB,3=MUL,4=DIV): ", 0

input1       db 32 dup(0)
input2       db 32 dup(0)
input_op     db 32 dup(0)

add_msg      db "Addition: ", 0
sub_msg      db "Subtraction: ", 0
mul_msg      db "Multiplication: ", 0
div_msg      db "Division: ", 0
remainder_txt db " remainder ", 0

space_plus   db " + ", 0
space_minus  db " - ", 0
space_mult   db " x ", 0
space_div    db " / ", 0
space_equal  db " = ", 0

output_msg   db 128 dup(0)
temp_str     db 32 dup(0)

error_msg    db "Invalid operation! Use 1,2,3,4", 0
div_error    db "Cannot divide by zero!", 0
title_msg    db "Calculator Result", 0

.code
start:

; Get first number from user
invoke StdOut, addr prompt1
invoke StdIn, addr input1, 32
invoke atodw, addr input1
mov [num1], eax

; Get second number from user
invoke StdOut, addr prompt2
invoke StdIn, addr input2, 32
invoke atodw, addr input2
mov [num2], eax

; Get operation from user
invoke StdOut, addr prompt_op
invoke StdIn, addr input_op, 32
invoke atodw, addr input_op
mov [operation], eax

mov eax, [num1]
mov ebx, [num2]
mov ecx, [operation]

cmp ecx, 1
je do_add

cmp ecx, 2
je do_sub

cmp ecx, 3
je do_mul

cmp ecx, 4
je do_div

jmp invalid_op

do_add:
    add eax, ebx
    mov [result_num], eax

    invoke lstrcpy, addr output_msg, addr add_msg
    invoke dwtoa, [num1], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_plus
    invoke dwtoa, [num2], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_equal
    invoke dwtoa, [result_num], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    jmp show_result

do_sub:
    sub eax, ebx
    mov [result_num], eax

    invoke lstrcpy, addr output_msg, addr sub_msg
    invoke dwtoa, [num1], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_minus
    invoke dwtoa, [num2], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_equal
    invoke dwtoa, [result_num], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    jmp show_result

do_mul:
    mul ebx
    mov [result_num], eax

    invoke lstrcpy, addr output_msg, addr mul_msg
    invoke dwtoa, [num1], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_mult
    invoke dwtoa, [num2], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_equal
    invoke dwtoa, [result_num], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    jmp show_result

do_div:
    cmp ebx, 0
    je div_by_zero_error
    xor edx, edx
    div ebx
    mov [result_num], eax
    mov [remainder_num], edx

    invoke lstrcpy, addr output_msg, addr div_msg
    invoke dwtoa, [num1], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_div
    invoke dwtoa, [num2], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    invoke lstrcat, addr output_msg, addr space_equal
    invoke dwtoa, [result_num], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str

    cmp [remainder_num], 0
    je show_result

    invoke lstrcat, addr output_msg, addr remainder_txt
    invoke dwtoa, [remainder_num], addr temp_str
    invoke lstrcat, addr output_msg, addr temp_str
    jmp show_result

invalid_op:
    invoke MessageBox, 0, addr error_msg, addr title_msg, MB_OK
    jmp finish

div_by_zero_error:
    invoke MessageBox, 0, addr div_error, addr title_msg, MB_OK
    jmp finish

show_result:
    invoke MessageBox, 0, addr output_msg, addr title_msg, MB_OK

finish:
    invoke ExitProcess, 0

end start