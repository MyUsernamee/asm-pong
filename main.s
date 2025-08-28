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
    push rax ; Ball X rbp-56
    push rax ; Ball Y
    push rax ; Ball V_x
    push rax ; Ball V_y
    push rax ; GameState
    push rax ; Frame Counter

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

    mov rax, 4 ; initial Ball velocity
    mov [rbp-72], rax
    mov [rbp-80], rax

    main_loop:

        add qword [rbp-96], 1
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
    mov rax, [rbp-96]
    xor rdx, rdx
    div qword [ speed_time ] 
    cmp rdx, 0
    jne skip_speed
    cmp qword [rbp-72], 0
    jl skip_speed
    add qword [rbp-72], 1
    skip_speed:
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

    mov rax, rdi
    not rax
    add rax, 1 ; Rax = -rdi

    mov rcx, [rbp-72] ; New vel

    push ball_update_return
    mov rdx, [player_offset] 
    add rdx, [player_width]
    cmp [rbp-56], rdx
    cmovl rcx, rax
    jl left_check

    mov rdx, [rbp-8]
    sub rdx, [player_offset]
    sub rdx, [player_width]
    cmp [rbp-56], rdx
    cmovg rcx, rax
    jg right_check
    
    jmp ball_update_return ; If neither jumped, meaning ball isn't on either side, skip the checks

    ; If the ball is past the players paddle, they lost, reset
    left_check:
    mov rax, [rbp-40]
    sub rax, [half_player_height]
    cmp rax, [rbp-64]
    jg left_lost
    add rax, [player_height]
    cmp rax, [rbp-64]
    jl left_lost
    jmp ball_update_return

    right_check:
    ; If the ball is past the players paddle, they lost, reset
    mov rax, [rbp-48]
    sub rax, [half_player_height]
    cmp rax, [rbp-64]
    jg right_lost
    add rax, [player_height]
    cmp rax, [rbp-64]
    jl right_lost
    jmp ball_update_return

    ball_update_return:

    mov [rbp-72], rcx

    ret

left_lost:
    mov rax, 1
    add [rbp-32], rax
    ret 

right_lost:
    mov rax, 1
    add [rbp-24], rax
    ret
intersect_lines:
    push rbp
    mov rbp, rsp

    mov rsp, rbp
    pop rbp
    ret
predict_ball_position: ; (Ball* ball, int target_x, int height)
    push rbp
    mov rbp, rsp
    push rbx
    push rdi
    push rsi
    push rdx
    
    ; If the ball is moving left, no need to check
    mov rbx, 0
    cmp [rdi-24], rbx
    cmovl rax, rbx
    jl predict_ball_position_exit

    ; Calculate y position of impact
    mov rax, rsi
    sub rax, [rdi-8] 
    xor rdx, rdx
    idiv qword [rdi-24]
    xor rdx, rdx
    imul rax, [rdi-32]
    add rax, [rdi-16]
    mov rsi, rax ; rax = y_0 + v_y((x_t - x_0)/v_x)
    ; RAX = y position of impact
    ; Now we need to mod the y impact and make it negative if the quotient is odd or zero
    ; Thank fully idiv does this already
    cqo
    idiv qword [rbp-32]

    mov rbx, rax 
    sub rbx, 1
    cmp rdx, 0
    cmovl rax, rbx
    imul rbx, [rbp-32]
    imul rbx,  -1
    add rbx, rdx 

    cmp rax, 0
    cmovl rdx, rbx

    mov rbx, rdx 

    imul rdx, -1
    add rdx, [rbp-32]

    and rax, 1
    cmp rax, 1
    cmove rbx, rdx

    mov rax, rbx

    predict_ball_position_exit:

    mov rbx, [rbp-8]

    mov rsp, rbp
    pop rbp
    ret

update_players:
    push rbp
   
    mov rax, [rbp-48]
    mov rdi, rbp
    sub rdi, 48 
    mov rsi, 1280
    mov rdx, 720
    call predict_ball_position

    mov rsi, [rbp-48]
    mov rdx, [rbp-48]
    mov rcx, [rbp-48]
    add rdx, [player_speed]
    sub rcx, [player_speed]

    cmp rax, 0
    je skip_move
    cmp [rbp-48], rax
    cmovl rsi, rdx
    cmovg rsi, rcx
    skip_move:
 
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
half_player_height: dq 32
player_offset: dq 16
player_speed: dq 8 
score_string: db "%d", 0
speed_time: dq 60 

