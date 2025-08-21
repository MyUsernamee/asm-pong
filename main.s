    global main
    extern IsKeyDown
    extern InitWindow
    extern SetTargetFPS
    extern BeginDrawing
    extern EndDrawing
    extern ClearBackground
    extern WindowShouldClose
    extern GetRenderWidth
    extern GetRenderHeight
    extern DrawRectangle
    extern DrawLine
    extern DrawText
    extern TextFormat

    section .text
main:
    push rbp
    mov rbp, rsp

    mov rdi, 1280
    mov rsi, 720
    mov rdx, window_title
    call InitWindow

    mov edi, 60
    call SetTargetFPS

    call GetRenderWidth
    push rax
    call GetRenderHeight
    push rax

    mov rax, 0
    push rax ; Left Score
    push rax ; Right Score
    push rax ; Left Y Position
    push rax ; Right Y Position
    push rax ; Ball X
    push rax ; Ball Y
    push rax ; Ball V_x
    push rax ; Ball V_y
    push rax ; GameState
    sub rsp, 8

    mov rax, [rbp-16]
    xor rdx, rdx
    mov ecx, 2
    div ecx
    mov [rbp-40], rax
    mov [rbp-48], rax
    mov [rbp-64], rax
    mov rax, [rbp-8]
    xor rdx, rdx
    mov ecx, 2
    div ecx
    mov [rbp-56], rax

    mov rax, 1
    mov [rbp-72], rax
    mov [rbp-80], rax

    main_loop:

        call BeginDrawing 

        mov edi, 0
        call ClearBackground

        call draw_bg
        call draw_scores
        call draw_players
        call draw_ball

        call update_players
        call update_ball

        call EndDrawing

        call WindowShouldClose
        cmp eax, 1
        jne main_loop

    mov rsp, rbp
    pop rbp
    ret

update_ball:
    mov rdi, [rbp-80] ; y 
    add [rbp-64], rdi

    mov rax, rdi
    not rax
    add rax, 1 ; Rax = -rdi
    mov rcx, [rbp-80]

    mov rdx, 0
    cmp [rbp-64], rdx
    cmovl rcx, rax

    mov rdx, [rbp-16]
    cmp [rbp-64], rdx
    cmovg rcx, rax
    mov [rbp-80], rcx

    mov rdi, [rbp-72] ; x
    add [rbp-56], rdi

    ; If the ball is past the players paddle, they lost, reset


    mov rax, rdi
    ret
update_players:
    push rbp

    mov rdi, [rbp-48]
    mov rsi, rdi
    mov rdx, rdi
    mov rcx, rdi
    add rdx, [player_speed]
    sub rcx, [player_speed]

    cmp rdi, [rbp-64]
    cmovl rsi, rdx
    cmovg rsi, rcx

    mov [rbp-48], rsi ; Save new position to stack variable

    push r12
    push r13

    mov rdi, [rbp-40]
    mov rsi, rdi
    mov r12, rdi
    mov r13, rdi
    add r12, [player_speed]
    sub r13, [player_speed]

    mov rdi, 87
    call IsKeyDown
    cmp al, 1
    cmove rsi, r13

    mov rdi, 83
    call IsKeyDown
    cmp al, 1
    cmove rsi, r12

    mov [rbp-40], rsi ; Save new position to stack variable
    
    pop r12
    pop r13
    pop rbp

    ret

draw_bg:

    push rbp
    
    ; For now we draw a litte white line.
    mov rax, [rbp-8]
    xor edx, edx
    mov rcx, 2
    div rcx 
    mov rdi, rax ; X1
    mov rdx, rax ; X2

    mov rsi, 0 ; Y1
    mov rcx, [rbp-16] ; Y1

    mov r8, -1

    call DrawLine

    pop rbp
    ret

draw_scores:

    sub rsp, 8
    mov rax, [rbp - 8]
    xor rdx, rdx
    mov rcx, 4
    div rcx
    mov r12, rax

    mov rdi, score_string
    mov rsi, [rbp-24]
    call TextFormat

    mov rdi, rax
    mov rsi, r12 
    mov rdx, 32
    mov rcx, 16
    mov r8, -1
    call DrawText

    mov rax, r12
    xor rdx, rdx
    mov r12, 3
    mul r12
    mov r12, rax

    mov rdi, score_string
    mov rsi, [rbp-32]
    call TextFormat

    mov rdi, rax
    mov rsi, r12 
    mov rdx, 32
    mov rcx, 16
    mov r8, -1
    call DrawText

    add rsp, 8
    ret

draw_players:

    ; Player player Left's y onto esi
    mov rsi, [rbp - 40]
    mov rdi, [player_offset]
    mov rdx, [player_width]
    mov rcx, [player_height]
    call draw_centered_rect

    ; Player player Right's y onto esi
    mov rdi, [rbp - 8]
    sub rdi, [player_offset]
    mov rsi, [rbp - 48] ; Player Right Y
    mov rdx, [player_width]
    mov rcx, [player_height]
    call draw_centered_rect



    ret

draw_ball:
    
    ; Push ball position into rdi, rsi
    mov rdi, [rbp - 56]
    mov rsi, [rbp - 64]
    mov rdx, [player_width]
    mov rcx, [player_width]
    call draw_centered_rect

    ret


draw_centered_rect:
    push rbp
    mov rbp, rsp
    push rdx
    push rcx

    ; First we calculate half the width and save it to stack
    mov rax, [rbp-8] 
    xor rdx, rdx
    mov rcx, 2
    div rcx
    push rax

    ; Height
    mov rax, [rbp-16] 
    xor rdx, rdx
    mov rcx, 2
    div rcx
    push rax

    ; Get new x and y
    sub rdi, [rbp-24]
    sub rsi, [rbp-32]

    mov rdx, [rbp-8]
    mov rcx, [rbp-16]

    mov r8, -1 ; Make color white

    call DrawRectangle

    mov rsp, rbp
    pop rbp
    ret 
window_title: db "Pong", 0
player_width: dq 8
player_height: dq 64 
player_offset: dq 16
player_speed: dq 2 
score_string: db "%d", 0
