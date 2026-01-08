[org 0x0100]
jmp start

; F1 BIRD TITLE SCREEN
lines:
    dw line1, line2, line3, line4, line5

line1: db '  FFFFF  111         BBBBB  IIII  RRRRR  DDDDD  '
line2: db '  F        1         B  BB   II   R  RR  D   D  '
line3: db '  FFFF     1         BBBB    II   RRRR   D   D  '
line4: db '  F        1         B  BB   II   R  RR  D   D  '
line5: db '  F      11111       BBBBB  IIII  R   R  DDDDD  '

; GAME OVER TITLE 
game_over_lines:
    dw game_over_line1, game_over_line2, game_over_line3, game_over_line4, game_over_line5

game_over_line1: db '  GGGGG   AAA   M   M  EEEEE        OOO   V   V  EEEEE  RRRRR   '
game_over_line2: db '  G      A   A  MM MM  E           O   O  V   V  E      R   R   '
game_over_line3: db '  G GGG  AAAAA  M M M  EEEE        O   O  V   V  EEEE   RRRR    '
game_over_line4: db '  G   G  A   A  M   M  E           O   O   V V   E      R  RR   '
game_over_line5: db '  GGGGG  A   A  M   M  EEEEE        OOO     V    EEEEE  R   R   '

; Menu options
menu_option1: db '>> PRESS ENTER TO START FLYING! <<', 0
menu_option2: db '>> PRESS Q TO QUIT THE NEST <<', 0
menu_option3: db '>> USE SPACEBAR TO FLAP WINGS <<', 0
menu_option4: db '>> DODGE PIPES AND SPIKES! <<', 0
menu_option5: db '>> PRESS N TO CHANGE MODE <<', 0

; BIRD ANIMATION 
bird_animation: db '/^v^\', '\^v^/', '|^v^|', '\^v^/'
anim_frame: db 0
blink_state: db 1

;=======================================
; NIGHT MODE VARIABLES
;=======================================
night_mode: db 0
stars: times 200 db 0  ; Increased to 100 stars (row, col, type)
dot_stars: times 100 db 0  ; 50 dot stars (row, col)
dot_star_count: db 50
star_count: db 100     ; Many more stars!
twinkle_timer: db 0

;=======================================
; BIRD VARIABLES
;=======================================
pattern: db '/^v^\', 0
current_row: db 12
bird_col: db 20
gravity_speed: db 1
jump_strength: db 3
last_time: dw 0

;=======================================
; PIPE VARIABLES
;=======================================
p1_col: db 100
p1_gap: db 10
p2_col: db 80
p2_gap: db 14
p3_col: db 60
p3_gap: db 8
p4_col: db 40
p4_gap: db 12
gap_height equ 6
rnd_seed: dw 0x1234

;=======================================
; GAME STATE VARIABLES
;=======================================
score: dw 0
best_score: dw 0
game_over: db 0
score_msg: db 'SCORE: ', 0
game_over_msg: db 'GAME OVER!', 0
your_score_msg: db '>> YOUR SCORE:   ', 0
best_score_msg: db '>> BEST SCORE:   ', 0
play_again_msg: db '>> PRESS ENTER TO PLAY AGAIN <<', 0
quit_msg: db '>> PRESS Q TO QUIT <<', 0
night_mode_msg: db 'NIGHT MODE: ON', 0
day_mode_msg: db 'NIGHT MODE: OFF', 0
number_buffer: times 6 db 0

;=======================================
; PIPE VARIABLES
;=======================================

pipe_vertical: db 0xBA      ; ║
pipe_fill: db 0xDB          ; █

;=======================================
; CLOUD VARIABLES
;=======================================
cloud1_col: db 79
cloud1_row: db 5

cloud2_col: db 119
cloud2_row: db 12

cloud3_col: db 159
cloud3_row: db 17

cloud_width  equ 13

cloud_line1: db ' _(  )_( )_ ',0
cloud_line2: db '(_   _    _)',0
cloud_line3: db '  (_) (__)  ',0

; CREDITS
person1: db '24L-2566 Ghulam Murtaza', 0
person2: db 'Hassan Shakil 24L-2521', 0
credits_text: db 'Credits', 0


; NIGHT MODE FUNCTIONS
;=======================================
; DRAWING STARS FOR NIGHT MODE
init_stars:
    push ax
    push bx
    push cx
    push dx
    push si
    
    mov si, stars
    mov cl, [star_count]
    mov ch, 0
    
.init_star_loop:
    call get_random
    and al, 0x1F      
    cmp al, 2
    jb .skip_star       ; Skip if too close to top
    cmp al, 22
    ja .skip_star       ; Skip if too close to bottom
    mov [si], al    
    inc si
    
    call get_random
    and al, 0x7F      
    cmp al, 79
    ja .skip_star_col   ; Skip if beyond screen
    mov [si], al       
    inc si
    

    call get_random
    and al, 1           ; 0 or 1 (will choose either * or .)
    mov [si], al        ; Store star type
    inc si
    jmp .star_added
    
.skip_star:
    inc si              ; Skip column byte too
.skip_star_col:
    mov byte [si], 0
    inc si
    mov byte [si], 0    ; Skip type byte too
    inc si
.star_added:
    loop .init_star_loop
    
    
    
    ; Initialize dot stars
    mov si, dot_stars
    mov cl, [dot_star_count]
    mov ch, 0
    
.init_dot_star_loop:
    call get_random
    and al, 0x1F        ; Random row 0-31
    cmp al, 2
    jb .skip_dot_star       ; Skip if close to top
    cmp al, 22
    ja .skip_dot_star       ; Skip if close to bottom
    mov [si], al        ; Store row
    inc si
    
    call get_random
    and al, 0x7F        ; Random column 0-127
    cmp al, 79
    ja .skip_dot_star_col   ; Skip if beyond screen
    mov [si], al        ; Store column
    inc si
    jmp .dot_star_added
    
.skip_dot_star:
    inc si              ; Skip column byte too
.skip_dot_star_col:
    mov byte [si], 0
    inc si
.dot_star_added:
    loop .init_dot_star_loop
    
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

draw_stars:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    
    cmp byte [night_mode], 0
    jne aage
    jmp done_stars
aage:    
    mov si, stars
    mov cl, [star_count]
    mov ch, 0
    
    ; Update twinkle timer
    inc byte [twinkle_timer]
    and byte [twinkle_timer], 0x07  ; Cycle every 8 frames
    
.draw_star_loop:
    mov al, [si]        ; row
    mov bl, [si+1]      ; col
    cmp al, 0
    je .next_star
    cmp bl, 0
    je .next_star
    
    ; Calculating video memory position
    mov ah, 0
    mov dh, 160
    mul dh           
    mov di, ax
    
    mov al, bl       
    mov ah, 0
    shl ax, 1          
    add di, ax
    
    ; Skip if beyond screen
    cmp di, 4000
    jae .next_star
    
    ; alternate twinkle
    test byte [twinkle_timer], 0x04
    jz .bright_star
    
    mov ax, 0x072A      ; dim white * star
    jmp .draw_star
    
.bright_star:
    mov ax, 0x0F2A      ; bright white *star
    
.draw_star:
    mov [es:di], ax
    
.next_star:
    add si, 2
    loop .draw_star_loop
    
    
    ; Draw dot stars
    mov si, dot_stars
    mov cl, [dot_star_count]
    mov ch, 0
    
.draw_dot_star_loop:
    mov al, [si]        ; row
    mov bl, [si+1]      ; col
    cmp al, 0
    je .next_dot_star
    cmp bl, 0
    je .next_dot_star
    
    ; Calculate video memory position
    mov ah, 0
    mov dh, 160
    mul dh             
    mov di, ax
    
    mov al, bl        
    mov ah, 0
    shl ax, 1       
    add di, ax
    
    ; Skip if beyond screen
    cmp di, 4000
    jae .next_dot_star
    
    ; twinkling effect 
    test byte [twinkle_timer], 0x04
    jz .bright_dot
    
    ; Dim dot
    mov ax, 0x072E   
    jmp .draw_dot
    
.bright_dot:
    ; Bright dot
    mov ax, 0x0F2E   
    
.draw_dot:
    mov [es:di], ax
    
.next_dot_star:
    add si, 2
    loop .draw_dot_star_loop
    
done_stars:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

toggle_night_mode:
    xor byte [night_mode], 1
    call init_stars 
    
    ; Reset cloud positions
    mov byte [cloud1_col], 79
    mov byte [cloud2_col], 49  
    mov byte [cloud3_col], 29
    
    ; Random cloud rows again
    call get_random
    and al, 0x0F
    add al, 3
    mov [cloud1_row], al
    
    call get_random  
    and al, 0x0F
    add al, 3
    mov [cloud2_row], al
    
    call get_random
    and al, 0x0F
    add al, 3
    mov [cloud3_row], al
    
    ret

display_night_mode_status:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    
    mov di, 0 * 160 + 60 * 2  ; Row 0, Column 60
    
    cmp byte [night_mode], 1
    jne .day_display
    
    ; Night mode on
    mov si, night_mode_msg
    mov ah, 0x0B  
    jmp .display_msg_loop
    
.day_display:
    mov si, day_mode_msg
    mov ah, 0x3E 
    
.display_msg_loop:
    mov al, [si]
    cmp al, 0
    je .done_status
    mov [es:di], ax
    add di, 2
    inc si
    jmp .display_msg_loop
    
.done_status:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

;=======================================
; MAIN START
;=======================================
start:
    ; Clear screen with cyan background
    mov ax, 0x0003
    int 0x10
    mov ax, 0xB800
    mov es, ax
    
    call init_stars
    call draw_title_screen
    
main_menu:
    ; Update animation frame
    call update_animation
    call draw_title_screen
    
    ; Check for key press
    mov ah, 0x01
    int 0x16
    jz main_menu
    
    ; Get the key
    mov ah, 0x00
    int 0x16
    
    ; Check for Enter key
    cmp al, 0x0D
    je start_game
    
    ; Check for Q or q key
    cmp al, 'Q'
    jne check_q_main
    jmp exit_program
check_q_main:
    cmp al, 'q'
    jne check_n_main
    jmp exit_program
    
    ; Check for N key
check_n_main:
    cmp al, 'N'
    je toggle_night_main
    cmp al, 'n'
    jne main_menu
    
toggle_night_main:
    call toggle_night_mode
    jmp main_menu

start_game:
    ; Reset game state
    mov word [score], 0
    mov byte [game_over], 0
    mov byte [current_row], 12
    mov byte [bird_col], 20
    
    ; Reset cloud positions - start at different columns on right side
    mov byte [cloud1_col], 79    
    mov byte [cloud2_col], 49   
    mov byte [cloud3_col], 29 
    
    ; Random rows for each cloud
    call get_random
    and al, 0x0F
    add al, 3
    mov [cloud1_row], al
    
    call get_random  
    and al, 0x0F
    add al, 3
    mov [cloud2_row], al
    
    call get_random
    and al, 0x0F
    add al, 3
    mov [cloud3_row], al
    
    mov ax, 0x0003
    int 0x10


    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov cx, 2000
    
    cmp byte [night_mode], 1
    jne .day_bg
    mov ax, 0x0020 
    jmp .clear_bg
.day_bg:
    mov ax, 0xB020 
.clear_bg:
    rep stosw

    ; Initialize random seed
    call init_random_seed

    ; Randomize all pipes at startup
    call get_random
    and al, 0x0F
    add al, 5
    mov [p1_gap], al

    call get_random
    and al, 0x0F
    add al, 5
    mov [p2_gap], al

    call get_random
    and al, 0x0F
    add al, 5
    mov [p3_gap], al

    call get_random
    and al, 0x0F
    add al, 5
    mov [p4_gap], al

    ; Reset pipe positions
    mov byte [p1_col], 100
    mov byte [p2_col], 80
    mov byte [p3_col], 60
    mov byte [p4_col], 40

    ; Get initial timer value for bird
    mov ah, 0x00
    int 0x1A
    mov [last_time], dx

;=======================================
; MAIN GAME LOOP
;=======================================
main_loop: 
    ; Clear screen
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov cx, 2000
    
    cmp byte [night_mode], 1
    jne .day_clear
    mov ax, 0x0020 
    jmp .clear_screen
.day_clear:
    mov ax, 0xB020 
.clear_screen:
    rep stosw
    
    ; DRAW STARS 
    call draw_stars
    
    ; DRAW SPIKE BACKGROUND
    call draw_spikes_bg
    
    ; DRAW SPIKES 
    call draw_spikes
    
    call update_and_draw_clouds

    ; UPDATE PIPES 
    call update_pipes

    ; DRAW PIPES
    call draw_pipe1
    call draw_pipe2
    call draw_pipe3
    call draw_pipe4

    ; UPDATE BIRD 
    call update_bird

    ; DRAW BIRD
    call display_pattern

    ; CHECK FOR COLLISION
    call check_collision
    cmp byte [game_over], 1
    jne ahead_main
    jmp game_over_screen
ahead_main:
    ; UPDATE AND DISPLAY SCORE
    call update_score
    call display_score
    
    ; DISPLAY NIGHT MODE STATUS
    call display_night_mode_status

    ; CHECK FOR KEYS
    mov ah, 0x01
    int 0x16
    jz no_key_main
    
    ; Key is available
    mov ah, 0x00
    int 0x16
    
    ; Check for ESC key to exit
    cmp al, 27
    jne check_N
    jmp exit_program
    ; Check for N key to toggle night mode
check_N:    
    cmp al, 'N'
    je toggle_night_game
    cmp al, 'n'
    je toggle_night_game
    
    ; Check for spacebar for bird jump 
    cmp al, 0x20
    je no_key_main  ; Spacebar is handled in update_bird
    
    jmp no_key_main
    
toggle_night_game:
    call toggle_night_mode
    ; Continue with game loop

no_key_main:
    ; DELAY
    mov cx, 1
    mov dx, 0x6000
    mov ah, 0x86
    int 0x15

    jmp main_loop

draw_title_screen:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    
    ; Clear screen
    xor di, di
    mov cx, 2000
    
    cmp byte [night_mode], 1
    jne .day_title_bg
    mov ax, 0x0020  
    jmp .clear_title
.day_title_bg:
    mov ax, 0xB020
.clear_title:
    rep stosw
    
    ; Draw stars
    cmp byte [night_mode], 1
    jne .no_stars
    call draw_stars
.no_stars:
    
    ; Draw spikes background
    call draw_title_spikes
    
    ; Print main title
    mov bx, lines
    mov dx, 4                 
    mov cx, 5  
    
print_all_lines:
    push cx
    mov si, [bx]             
    mov di, dx              
    imul di, 160            
    add di, (80 - 46) * 2 / 2 ;
    
    call print_title_line
    add bx, 2                 
    inc dx                  
    pop cx
    loop print_all_lines
    
    ; Draw animated bird 
    call draw_animated_bird
    
    ; Print menu
    call print_menu_options
    
    call draw_credits
    
    ; Draw decorative border
    call draw_decorative_border
    
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

print_title_line:
    push di
    push cx
    
    ; Set color based on night mode
    cmp byte [night_mode], 1
    jne .day_colors
    

    mov ax, 0x54DB      
    jmp .set_colors
    
.day_colors:
    mov ax, 0x45DB       
    
.set_colors:
    mov cx, 9 
.extend_left:
    sub di, 2            
    mov [es:di], ax
    loop .extend_left
    pop cx
    pop di
    
    mov cx, 46
.loop_title:
    mov al, [si]
    inc si
    
    cmp byte [night_mode], 1
    jne .day_text
    
    ; Night mode text color
    mov ah, 0x0B       
    cmp al, ' '
    jne .not_space_night
    mov ah, 0x04
.not_space_night:
    jmp .draw_char_title
    
.day_text:
    ; Day mode text color
    mov ah, 0x5E        
    cmp al, ' '
    jne .not_space_day
    mov ah, 0x45    
.not_space_day:

.draw_char_title:
    mov al, 0xDB    
    mov [es:di], ax
    add di, 2
    loop .loop_title
    
    cmp byte [night_mode], 1
    jne .day_right_colors
    mov ax, 0x54DB
    jmp .extend_right_title
.day_right_colors:
    mov ax, 0x45DB        
    
.extend_right_title:
    mov cx, 9
.extend_loop_title:
    mov [es:di], ax
    add di, 2
    loop .extend_loop_title
    ret

draw_animated_bird:
    push si
    push di
    push ax
    push bx
    
    mov di, 11 * 160 + 38 * 2  ; Row 11, centered
    

    mov bl, [anim_frame]
    mov bh, 0
    mov si, bird_animation
    add si, bx
    
    ; Set bird color based on night mode
    cmp byte [night_mode], 1
    jne .day_bird_anim
    mov ah, 0x0B
    jmp .draw_bird_anim
.day_bird_anim:
    mov ah, 0x3E
    
.draw_bird_anim:
    mov cx, 5
.draw_bird_loop:
    mov al, [si]
    mov [es:di], ax
    add di, 2
    inc si
    loop .draw_bird_loop
    
    pop bx
    pop ax
    pop di
    pop si
    ret

update_animation:
    push ax
    
    ; Update animation frame (cycle through 4 frames)
    mov al, [anim_frame]
    add al, 5
    cmp al, 20
    jb .store_frame
    mov al, 0
.store_frame:
    mov [anim_frame], al
    
    ; Toggle blink state
    mov al, [blink_state]
    xor al, 1
    mov [blink_state], al
    
    ;delay
    mov cx, 2
    mov dx, 0x8000
    mov ah, 0x86
    int 0x15
    
    pop ax
    ret

print_menu_options:
    push si
    push di
    push ax
    

    cmp byte [night_mode], 1
    jne .day_menu
    mov ah, 0x9E 
    jmp .print_menu
.day_menu:
    mov ah, 0x5E 
.print_menu:

    ;Menu option 1 
    mov di, 14 * 160 + 24 * 2
    mov si, menu_option1
    call print_menu_line
    
    ;Menu option 2 
    mov di, 16 * 160 + 26 * 2
    mov si, menu_option2
    call print_menu_line
    
    ; Menu option 3
    mov di, 18 * 160 + 25 * 2
    mov si, menu_option3
    call print_menu_line
    
    ; Menu option 4
    mov di, 20 * 160 + 27 * 2
    mov si, menu_option4
    
    ; Apply blinking effect to the last line
    mov al, [blink_state]
    test al, al
    jz .skip_blink
    
    call print_menu_line
    
    ; Menu option 5
    mov di, 1 * 160 + 25 * 2
    mov si, menu_option5
    call print_menu_line
    
.skip_blink:
    ; Night mode option
    mov di, 1 * 160 + 25 * 2
    mov si, menu_option5
    call print_menu_line
    
.done_menu:
    pop ax
    pop di
    pop si
    ret

print_menu_line:
    push cx
    
    cmp byte [night_mode], 1
    jne .day_line
    
    mov ah, 0x4B 
    jmp .print_loop_menu
.day_line:
    mov ah, 0x5E
.print_loop_menu:
    mov al, [si]
    cmp al, 0
    je .done_print_menu
    mov [es:di], ax
    add di, 2
    inc si
    jmp .print_loop_menu
.done_print_menu:
    pop cx
    ret
    
draw_credits:
    push si
    push di
    push ax
    push cx
    push bx
    
  
    mov di, 22 * 160
    

    mov cx, 80
    
    cmp byte [night_mode], 1
    jne .day_credits_bg
    mov ax, 0x34DB  
    jmp .fill_credits_bg
.day_credits_bg:
    mov ax, 0x5E20 
    
.fill_credits_bg:
    mov [es:di], ax
    add di, 2
    loop .fill_credits_bg
    
    mov di, 22 * 160 + 2 * 2
    mov si, person1
    
    cmp byte [night_mode], 1
    jne .day_credits
    mov ah, 0x4B    
    jmp .draw_left_credits
.day_credits:
    mov ah, 0x5E   
    
.draw_left_credits:
    mov al, [si]
    cmp al, 0
    je .draw_right_credits
    mov [es:di], ax
    add di, 2
    inc si
    jmp .draw_left_credits
    
.draw_right_credits:
    mov di, 22 * 160 + 56 * 2
    mov si, person2
    
    cmp byte [night_mode], 1
    jne .day_credits_right
    mov ah, 0x4B   
    jmp .draw_right_loop_credits
.day_credits_right:
    mov ah, 0x5E  
    
.draw_right_loop_credits:
    mov al, [si]
    cmp al, 0
    je .draw_credits_text
    mov [es:di], ax
    add di, 2
    inc si
    jmp .draw_right_loop_credits
    
.draw_credits_text:
    mov di, 22 * 160 + 36 * 2
    mov si, credits_text
    
    cmp byte [night_mode], 1
    jne .day_credits_mid
    mov ah, 0x4B   
    jmp .draw_credits_loop
.day_credits_mid:
    mov ah, 0x5E  
    
.draw_credits_loop:
    mov al, [si]
    cmp al, 0
    je .done_credits
    mov [es:di], ax
    add di, 2
    inc si
    jmp .draw_credits_loop
    
.done_credits:
    pop bx
    pop cx
    pop ax
    pop di
    pop si
    ret   
    
draw_decorative_border:
    push di
    push cx
    push ax
    
    ; Set border color based on night mode
    cmp byte [night_mode], 1
    jne .day_border
    mov ax, 0x0BDB  
    jmp .draw_border
.day_border:
    mov ax, 0x3EDB 
.draw_border:

    mov di, 2 * 160 + 10 * 2
    mov cx, 60
.draw_top_border:
    mov [es:di], ax
    add di, 2
    loop .draw_top_border
    
    mov di, 21 * 160 + 10 * 2
    mov cx, 60
.draw_bottom_border:
    mov [es:di], ax
    add di, 2
    loop .draw_bottom_border
    
    mov di, 4 * 160 + 7 * 2
    mov cx, 16
.draw_left_border1:
    mov [es:di], ax
    add di, 160
    loop .draw_left_border1
    
    mov di, 4 * 160 + 6 * 2
    mov cx, 16
.draw_left_border2:
    mov [es:di], ax
    add di, 160
    loop .draw_left_border2

    mov di, 4 * 160 + 72 * 2
    mov cx, 16
.draw_right_border1:
    mov [es:di], ax
    add di, 160
    loop .draw_right_border1

    mov di, 4 * 160 + 73 * 2
    mov cx, 16
.draw_right_border2:
    mov [es:di], ax
    add di, 160
    loop .draw_right_border2
    
    pop ax
    pop cx
    pop di
    ret

draw_title_spikes:
    push ax
    push cx
    push di
    
    ; Top spikes
    mov di, 0
    mov cx, 80
    
    cmp byte [night_mode], 1
    jne .day_top_spikes
    mov ax, 0x4B1F  
    jmp .draw_top_title
.day_top_spikes:
    mov ax, 0x5F1F 
    
.draw_top_title:
    mov [es:di], ax
    add di, 2
    loop .draw_top_title
    
    ; Bottom spikes 
    mov di, 24 * 160
    mov cx, 80
    
    cmp byte [night_mode], 1
    jne .day_bottom_spikes
    mov ax, 0x4B1E  
    jmp .draw_bottom_title
.day_bottom_spikes:
    mov ax, 0x5F1E 
    
.draw_bottom_title:
    mov [es:di], ax
    add di, 2
    loop .draw_bottom_title
    
    pop di
    pop cx
    pop ax
    ret

;=======================================
; SPIKE BACKGROUND
;=======================================
draw_spikes_bg:
    push ax
    push bx
    push cx
    push dx
    push di

  
    mov di, 0 
    mov cx, 80
    mov al, 0xDB  
    
    cmp byte [night_mode], 1
    jne .day_top_bg
    mov ah, 0x44  
    jmp .draw_top_bg_loop
.day_top_bg:
    mov ah, 0x05 
    
.draw_top_bg_loop:
    mov [es:di], ax
    add di, 2
    loop .draw_top_bg_loop

   
    mov di, 24 * 160  ;
    mov cx, 80
    
    cmp byte [night_mode], 1
    jne .day_bottom_bg
    mov ah, 0x44  
    jmp .draw_bottom_bg_loop
.day_bottom_bg:
    mov ah, 0x05 
    
.draw_bottom_bg_loop:
    mov [es:di], ax
    add di, 2
    loop .draw_bottom_bg_loop

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

;=======================================
; SPIKE CHARACTERS
;=======================================
draw_spikes:
    push ax
    push bx
    push cx
    push dx
    push di

    ;top spikes
    mov di, 0
    mov cx, 40  ; 80 chars / 2 
    
    cmp byte [night_mode], 1
    jne .day_top_spikes_game
    mov ah, 0x4B 
    jmp .draw_top_spikes_game
.day_top_spikes_game:
    mov ah, 0x5E 
    
.draw_top_spikes_game:
    mov al, 0x1F  
    mov [es:di], ax
    add di, 2
    add di, 2  
    loop .draw_top_spikes_game

    ; bottom spikes
    mov di, 24 * 160
    mov cx, 40
    
    cmp byte [night_mode], 1
    jne .day_bottom_spikes_game
    mov ah, 0x4B  
    jmp .draw_bottom_spikes_game
.day_bottom_spikes_game:
    mov ah, 0x5E 
    
.draw_bottom_spikes_game:
    mov al, 0x1E 
    mov [es:di], ax
    add di, 2
    add di, 2 
    loop .draw_bottom_spikes_game

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
    
;=======================================
; CLOUD FUNCTIONS
;=======================================
update_and_draw_clouds:
    ; Skip clouds in night mode
    cmp byte [night_mode], 1
    je .skip_clouds_night
    
    call move_clouds

    ;cloud 1 with its own position
    mov al, [cloud1_row]
    mov bl, [cloud1_col]
    call draw_cloud_3line_1

    ;cloud 2 with its own position  
    mov al, [cloud2_row]
    mov bl, [cloud2_col]
    call draw_cloud_3line_2

    ;cloud 3 with its own position
    mov al, [cloud3_row]
    mov bl, [cloud3_col]
    call draw_cloud_3line_3

.skip_clouds_night:
    ret
    
move_clouds:
    ; Move clouds at same speed as pipes 
    sub byte [cloud1_col], 2
    sub byte [cloud2_col], 2  
    sub byte [cloud3_col], 2

    ; Cloud 1 
    mov al, [cloud1_col]
    add al, cloud_width
    cmp al, 0
    jg .ok1_cloud
    mov byte [cloud1_col], 79 
    call get_random
    and al, 15      
    add al, 3    
    mov [cloud1_row], al
.ok1_cloud:

    ; Cloud 2
    mov al, [cloud2_col]
    add al, cloud_width
    cmp al, 0
    jg .ok2_cloud
    mov byte [cloud2_col], 79 
    call get_random
    and al, 15
    add al, 3
    mov [cloud2_row], al
.ok2_cloud:

    ; Cloud 3
    mov al, [cloud3_col]
    add al, cloud_width
    cmp al, 0
    jg .ok3_cloud
    mov byte [cloud3_col], 79 
    call get_random
    and al, 15
    add al, 3
    mov [cloud3_row], al
.ok3_cloud:
    ret

; Separate drawing functions for each cloud
draw_cloud_3line_1:
    push ax
    push bx
    push dx
    push si
    push di
    push cx

    mov si, cloud_line1
    mov dl, 0
    call draw_cloud_line_1

    mov si, cloud_line2
    mov dl, 1
    call draw_cloud_line_1

    mov si, cloud_line3
    mov dl, 2
    call draw_cloud_line_1

    pop cx
    pop di
    pop si
    pop dx
    pop bx
    pop ax
    ret

draw_cloud_3line_2:
    push ax
    push bx
    push dx
    push si
    push di
    push cx

    mov si, cloud_line1
    mov dl, 0
    call draw_cloud_line_2

    mov si, cloud_line2
    mov dl, 1
    call draw_cloud_line_2

    mov si, cloud_line3
    mov dl, 2
    call draw_cloud_line_2

    pop cx
    pop di
    pop si
    pop dx
    pop bx
    pop ax
    ret

draw_cloud_3line_3:
    push ax
    push bx
    push dx
    push si
    push di
    push cx

    mov si, cloud_line1
    mov dl, 0
    call draw_cloud_line_3

    mov si, cloud_line2
    mov dl, 1
    call draw_cloud_line_3

    mov si, cloud_line3
    mov dl, 2
    call draw_cloud_line_3

    pop cx
    pop di
    pop si
    pop dx
    pop bx
    pop ax
    ret

; Separate line drawing functions for each cloud
draw_cloud_line_1:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    add al, dl  ; row offset
    mov ah, 160
    mul ah
    mov di, ax
    
    mov bl, [cloud1_col]  ; Use cloud1's column
    mov bh, 0
    shl bx, 1
    add di, bx

    cmp byte [night_mode], 1
    jne .day_cloud1
    mov ah, 0x17  
    jmp .cloud_loop_1
.day_cloud1:
    mov ah, 0x3F
    
.cloud_loop_1:
    mov cx, cloud_width
.cloud_loop_1_inner:
    mov al, [si]
    cmp al, 0
    je .done_cloud1
    
    ; Only draw if on screen
    mov bl, [cloud1_col]
    mov bh, 0
    mov dx, cloud_width
    sub dx, cx
    add bx, dx
    
    cmp bx, 0
    jl .skip_cloud1
    cmp bx, 79
    jg .skip_cloud1
    
    mov [es:di], ax
    
.skip_cloud1:
    add di, 2
    inc si
    loop .cloud_loop_1_inner

.done_cloud1:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

draw_cloud_line_2:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    add al, dl  
    mov ah, 160
    mul ah
    mov di, ax
    
    mov bl, [cloud2_col] 
    mov bh, 0
    shl bx, 1
    add di, bx

  
    cmp byte [night_mode], 1
    jne .day_cloud2
    mov ah, 0x17  
    jmp .cloud_loop_2
.day_cloud2:
    mov ah, 0x3F 
    
.cloud_loop_2:
    mov cx, cloud_width
.cloud_loop_2_inner:
    mov al, [si]
    cmp al, 0
    je .done_cloud2
    
    ; Only draw if on screen
    mov bl, [cloud2_col]
    mov bh, 0
    mov dx, cloud_width
    sub dx, cx
    add bx, dx
    
    cmp bx, 0
    jl .skip_cloud2
    cmp bx, 79
    jg .skip_cloud2
    
    mov [es:di], ax
    
.skip_cloud2:
    add di, 2
    inc si
    loop .cloud_loop_2_inner

.done_cloud2:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

draw_cloud_line_3:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    add al, dl 
    mov ah, 160
    mul ah
    mov di, ax
    
    mov bl, [cloud3_col] 
    mov bh, 0
    shl bx, 1
    add di, bx

  
    cmp byte [night_mode], 1
    jne .day_cloud3
    mov ah, 0x17 
    jmp .cloud_loop_3
.day_cloud3:
    mov ah, 0x3F  
    
.cloud_loop_3:
    mov cx, cloud_width
.cloud_loop_3_inner:
    mov al, [si]
    cmp al, 0
    je .done_cloud3
    
    mov bl, [cloud3_col]
    mov bh, 0
    mov dx, cloud_width
    sub dx, cx
    add bx, dx
    
    cmp bx, 0
    jl .skip_cloud3
    cmp bx, 79
    jg .skip_cloud3
    
    mov [es:di], ax
    
.skip_cloud3:
    add di, 2
    inc si
    loop .cloud_loop_3_inner

.done_cloud3:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
    
;=======================================
; BIRD FUNCTIONS
;=======================================
update_bird:
    ; Check if enough time has passed for gravity
    mov ah, 0x00
    int 0x1A
    sub dx, [last_time]
    cmp dx, 3
    jb .check_input_bird

    ; Time to apply gravity
    mov ah, 0x00
    int 0x1A
    mov [last_time], dx
    call apply_gravity

.check_input_bird:
    ; Check for key press
    mov ah, 0x01
    int 0x16
    jz .done_bird

    mov ah, 0x00
    int 0x16

    ; Check ifspacebar
    cmp al, 0x20
    jne .done_bird

    ; Spacebar pressed
    call jump_up
    
    ; clear keyboard buffer
    mov ah, 0x0C
    mov al, 0x00
    int 0x21
    
.done_bird:
    ret

apply_gravity:
    ; Clear current position
    call clear_pattern

    ; Move down due to gravity
    mov al, [current_row]
    add al, [gravity_speed]

    ; Check if at bottom
    cmp al, 24
    jbe .not_at_bottom
    mov al, 24
.not_at_bottom:
    mov [current_row], al
    ret

jump_up:
    ; Clear current position
    call clear_pattern

    ; Move up
    mov al, [current_row]
    sub al, [jump_strength]

    ; Check if at top
    jnc .not_at_top
    mov al, 0
.not_at_top:
    mov [current_row], al

    ;clear keyboard buffer
    mov ah, 0x0C
    mov al, 0x00
    int 0x21
    ret

display_pattern:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov al, [current_row]
    mov ah, 160
    mul ah
    mov bl, [bird_col]
    mov bh, 0
    shl bx, 1
    add ax, bx
    mov di, ax

    ; Set bird color 
    cmp byte [night_mode], 1
    jne .day_bird_display
    

    mov ah, 0x0B   
    jmp .display_bird_pattern
    
.day_bird_display:
    mov ah, 0x3E  

.display_bird_pattern:
    ; Display the bird pattern
    mov si, pattern
.display_loop_bird:
    mov al, [si]
    cmp al, 0
    je .display_done_bird

    mov [es:di], ax

    add di, 2
    inc si
    jmp .display_loop_bird
.display_done_bird:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

clear_pattern:
    push ax
    push bx
    push cx
    push dx
    push di

    mov al, [current_row]
    mov ah, 160
    mul ah
    mov bl, [bird_col]
    mov bh, 0
    shl bx, 1
    add ax, bx
    mov di, ax

    ; Clear 5 characters with appropriate background
    mov cx, 5
    
    cmp byte [night_mode], 1
    jne .day_clear_bird
    mov ax, 0x0020  ; Blue background for night mode
    jmp .clear_loop_bird
.day_clear_bird:
    mov ax, 0xB020  ; Cyan background for day mode
    
.clear_loop_bird:
    mov [es:di], ax
    add di, 2
    loop .clear_loop_bird

    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret

;=======================================
; PIPE FUNCTIONS
;=======================================
update_pipes:
    ; MOVE PIPES LEFT
    dec byte [p1_col]
    dec byte [p2_col]
    dec byte [p3_col]
    dec byte [p4_col]

    ; RESET PIPE 1 IF OFF SCREEN + NEW RANDOM GAP
    cmp byte [p1_col], 0
    jg p1_ok_pipe
    mov byte [p1_col], 79
    call get_random
    and al, 0x0F
    add al, 5
    mov [p1_gap], al
p1_ok_pipe:
    cmp byte [p2_col], 0
    jg p2_ok_pipe
    mov byte [p2_col], 79
    call get_random
    and al, 0x0F
    add al, 5
    mov [p2_gap], al
p2_ok_pipe:
    cmp byte [p3_col], 0
    jg p3_ok_pipe
    mov byte [p3_col], 79
    call get_random
    and al, 0x0F
    add al, 5
    mov [p3_gap], al
p3_ok_pipe:
    cmp byte [p4_col], 0
    jg p4_ok_pipe
    mov byte [p4_col], 79
    call get_random
    and al, 0x0F
    add al, 5
    mov [p4_gap], al
p4_ok_pipe:
    ret

; Individual pipe drawing function
draw_pipe1:
    mov dl, 1
    mov bl, [p1_gap]
    mov bh, bl
    add bh, gap_height
    mov cl, [p1_col]
    jmp draw_pipe_common

draw_pipe2:
    mov dl, 1
    mov bl, [p2_gap]
    mov bh, bl
    add bh, gap_height
    mov cl, [p2_col]
    jmp draw_pipe_common

draw_pipe3:
    mov dl, 1
    mov bl, [p3_gap]
    mov bh, bl
    add bh, gap_height
    mov cl, [p3_col]
    jmp draw_pipe_common

draw_pipe4:
    mov dl, 1
    mov bl, [p4_gap]
    mov bh, bl
    add bh, gap_height
    mov cl, [p4_col]
    jmp draw_pipe_common

draw_pipe_common:
    cmp dl, 24
    je pipe_done_common

    ; Skip if inside gap
    cmp dl, bl
    jae check_bottom_gap_pipe
    jmp draw_pipe_blocks_pipe
check_bottom_gap_pipe:
    cmp dl, bh
    jb skip_pipe_row_pipe

draw_pipe_blocks_pipe:
    push cx
    push dx

    dec cl
    call draw_pipe_char
    inc cl
    call draw_pipe_char_fill
    inc cl
    call draw_pipe_char

.draw_done_pipe:
    pop dx
    pop cx

skip_pipe_row_pipe:
    inc dl
    jmp draw_pipe_common
pipe_done_common:
    ret

draw_pipe_char:
    push ax
    mov al, [pipe_vertical]
    
    cmp byte [night_mode], 1
    jne .day_pipe_char
    mov ah, 0x3B   
    jmp .draw_pipe_char_main
.day_pipe_char:
    mov ah, 0x7F 
.draw_pipe_char_main:
    call draw_single_pipe_char
    pop ax
    ret

draw_pipe_char_fill:
    push ax
    mov al, [pipe_fill]
    
    cmp byte [night_mode], 1
    jne .day_pipe_fill
    mov ah, 0x14   
    jmp .draw_pipe_fill_main
.day_pipe_fill:
    mov ah, 0x05 
.draw_pipe_fill_main:
    call draw_single_pipe_char
    pop ax
    ret

draw_single_pipe_char:
    push bx
    push di
    push cx
    push ax    
    ;check boyunds
    cmp cl, 80
    jae .skip_drawing_pipe
    cmp cl, 0
    jl .skip_drawing_pipe

    mov al, dl
    mov ah, 160
    mul ah
    mov bl, cl
    shl bl, 1
    xor bh, bh
    add ax, bx
    mov di, ax
    
    pop ax     
    push ax 
    mov [es:di], ax

.skip_drawing_pipe:
    pop ax       
    pop cx
    pop di
    pop bx
    ret

;=======================================
; COLLISION DETECTION
;=======================================
check_collision:
    push ax
    push bx
    push cx
    
    ; Check collision with each pipe
    call check_pipe_collision1
    call check_pipe_collision2  
    call check_pipe_collision3
    call check_pipe_collision4
    
    ; Check collision with spikes
    call check_spike_collision
    
    pop cx
    pop bx
    pop ax
    ret

check_pipe_collision1:
    mov cl, [p1_col]
    mov bl, [p1_gap]
    jmp check_single_pipe_collision

check_pipe_collision2:
    mov cl, [p2_col]
    mov bl, [p2_gap]
    jmp check_single_pipe_collision

check_pipe_collision3:
    mov cl, [p3_col]
    mov bl, [p3_gap]
    jmp check_single_pipe_collision

check_pipe_collision4:
    mov cl, [p4_col]
    mov bl, [p4_gap]
    ; Fall through

check_single_pipe_collision:
    ; Check if pipe is near bird column
    mov al, [bird_col]
    add al, 2  ; Center of bird
    
    ; Check if bird is within pipe column range
    sub al, cl
    cmp al, 2
    jg .no_collision_pipe
    cmp al, -2
    jl .no_collision_pipe
    
    ; Check if bird is outside pipe gap
    mov al, [current_row]
    cmp al, bl
    jb .collision_pipe  ; Above gap
    add bl, gap_height
    cmp al, bl
    jae .collision_pipe ; Below gap
    jmp .no_collision_pipe

.collision_pipe:
    mov byte [game_over], 1
.no_collision_pipe:
    ret

check_spike_collision:
    ; Check if bird touches top spikes
    mov al, [current_row]
    cmp al, 0
    je .spike_collision_detect
    
    ; Check if bird touches bottom spikes 
    cmp al, 24
    je .spike_collision_detect
    
    ret
    
.spike_collision_detect:
    mov byte [game_over], 1
    ret

;=======================================
; SCORE SYSTEM
;=======================================
update_score:
    push ax
    push bx
    push cx
    
    ; Check pipe 1 - when it passes the bird
    mov al, [p1_col]
    cmp al, 18
    jne .check_pipe2_score
    inc word [score]
    
.check_pipe2_score:
    mov al, [p2_col]
    cmp al, 18
    jne .check_pipe3_score
    inc word [score]
    
.check_pipe3_score:
    mov al, [p3_col]
    cmp al, 18
    jne .check_pipe4_score
    inc word [score]
    
.check_pipe4_score:
    mov al, [p4_col]
    cmp al, 18
    jne .done_score
    inc word [score]
    
.done_score:
    pop cx
    pop bx
    pop ax
    ret

display_score:
    push ax
    push bx
    push cx
    push dx 
    push si
    push di
    
    ; Display score at top left
    mov di, 0  ; Row 0, Col 0
    mov si, score_msg
    
    cmp byte [night_mode], 1
    jne .day_score
    mov ah, 0x0B 
    jmp .display_msg_score
.day_score:
    mov ah, 0x3E
    
.display_msg_score:
    mov al, [si]
    cmp al, 0
    je .display_number_score
    mov [es:di], ax
    add di, 2
    inc si
    jmp .display_msg_score
    
.display_number_score:
    ; Convert score to string and display
    mov ax, [score]
    call number_to_string

    mov si, number_buffer
    
    cmp byte [night_mode], 1
    jne .day_score_num
    mov ah, 0x0B  
    jmp .display_num_loop_score
.day_score_num:
    mov ah, 0x3E 
    
.display_num_loop_score:
    mov al, [si]
    cmp al, 0
    je .done_display_score
    mov [es:di], ax
    add di, 2
    inc si
    jmp .display_num_loop_score
    
.done_display_score:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; Helper function to convert number to string
number_to_string:
    push ax
    push bx
    push cx
    push dx
    push si
    
    mov si, number_buffer
    mov bx, 10
    
    ; Clear buffer
    mov byte [si], '0'
    mov byte [si+1], 0
    
    ; Handle zero case
    cmp ax, 0
    je .done_number
    
    mov cx, 0
.convert_loop_number:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz .convert_loop_number
    
    ; Pop digits
    mov si, number_buffer
.pop_loop_number:
    pop dx
    add dl, '0'
    mov [si], dl
    inc si
    loop .pop_loop_number
    
    mov byte [si], 0
    
.done_number:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

;=======================================
; GAME OVER SCREEN WITH BIG TEXT
;=======================================
game_over_screen:
    ; Update best score
    mov ax, [score]
    cmp ax, [best_score]
    jle best_score_updated_gameover
    mov [best_score], ax
best_score_updated_gameover:

    ; Clear screen
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov cx, 2000
    
    cmp byte [night_mode], 1
    jne .day_gameover
    mov ax, 0x1CDB  
    jmp .clear_gameover
.day_gameover:
    mov ax, 0x64DB
.clear_gameover:
    rep stosw
    
    ; Display big game over title
    mov bx, game_over_lines
    mov dx, 2                 
    mov cx, 5                 
    
print_game_over_lines:
    push cx
    mov si, [bx]              
    mov di, dx              
    imul di, 160             
    add di, (80 - 62) * 2 / 2 
    
    call print_game_over_line
    add bx, 2                 
    inc dx                  
    pop cx
    loop print_game_over_lines
    

    mov di, 10 * 160 + 30 * 2
    mov si, your_score_msg
    
    cmp byte [night_mode], 1
    jne .day_gameover_text
    mov ah, 0x0B 
    jmp .print_your_score
.day_gameover_text:
    mov ah, 0x5B 
    
.print_your_score:
    call print_line_gameover
    
    ; Display current score
    mov di, 10 * 160 + 45 * 2
    mov ax, [score]
    call number_to_string
    
    cmp byte [night_mode], 1
    jne .day_gameover_score
    mov ah, 0x0B 
    jmp .print_score_num
.day_gameover_score:
    mov ah, 0x5B  
    
.print_score_num:
    mov si, number_buffer
    call print_line_gameover

    mov di, 12 * 160 + 30 * 2
    mov si, best_score_msg
    
    cmp byte [night_mode], 1
    jne .day_gameover_best
    mov ah, 0x0B 
    jmp .print_best_score
.day_gameover_best:
    mov ah, 0x5B 
    
.print_best_score:
    call print_line_gameover
    
    ; Display best score
    mov di, 12 * 160 + 45 * 2
    mov ax, [best_score]
    call number_to_string
    
    cmp byte [night_mode], 1
    jne .day_gameover_best_num
    mov ah, 0x0B  
    jmp .print_best_num
.day_gameover_best_num:
    mov ah, 0x5B 
    
.print_best_num:
    mov si, number_buffer
    call print_line_gameover

    mov di, 15 * 160 + 24 * 2
    mov si, play_again_msg
    
    cmp byte [night_mode], 1
    jne .day_gameover_play
    mov ah, 0x0B 
    jmp .print_play_again
.day_gameover_play:
    mov ah, 0x5B  
    
.print_play_again:
    call print_line_gameover

    mov di, 17 * 160 + 29 * 2
    mov si, quit_msg
    
    cmp byte [night_mode], 1
    jne .day_gameover_quit
    mov ah, 0x0B  
    jmp .print_quit
.day_gameover_quit:
    mov ah, 0x5B  
    
.print_quit:
    call print_line_gameover
    

    mov di, 19 * 160 + 25 * 2  
    mov si, menu_option5
    
    cmp byte [night_mode], 1
    jne .day_gameover_mode
    mov ah, 0x0B 
    jmp .print_mode
.day_gameover_mode:
    mov ah, 0x5B 

.print_mode:
call print_line_gameover
    
game_over_input:
    ; Wait for key press
    mov ah, 0x00
    int 0x16
    
    ; Check for Enter key
    cmp al, 0x0D
    je restart_game
    

    cmp al, 'Q'
    jne check_q2
    jmp exit_program
check_q2:    
    cmp al, 'q'
    jne check_n
    jmp exit_program
    ; Check for N key
check_n:    
    cmp al, 'N'
    je toggle_night_gameover
    cmp al, 'n'
    je toggle_night_gameover
    
    jmp game_over_input ; if any other key

toggle_night_gameover:
    call toggle_night_mode
    jmp game_over_screen 

restart_game:
    ; Reset game state
    mov word [score], 0
    mov byte [game_over], 0
    mov byte [current_row], 12
    mov byte [bird_col], 20
    jmp start_game

; Helper function to print game over title line
print_game_over_line:
    push di
    push cx
    
    cmp byte [night_mode], 1
    jne .day_gameover_border
    

    mov ax, 0x10DB       
    jmp .extend_left_gameover
    
.day_gameover_border:
    mov ax, 0x45DB       
    
.extend_left_gameover:
    mov cx, 9 
.extend_left_loop_gameover:
    sub di, 2           
    mov [es:di], ax
    loop .extend_left_loop_gameover
    pop cx
    pop di
    
    mov cx, 62           
.loop_gameover:
    mov al, [si]
    inc si
    
    cmp byte [night_mode], 1
    jne .day_gameover_text_main
    
    mov ah, 0x9B         
    cmp al, ' '
    jne .not_space_gameover_night
    mov ah, 0x10         
.not_space_gameover_night:
    jmp .draw_char_gameover
    
.day_gameover_text_main:
    mov ah, 0xFF         
    cmp al, ' '
    jne .not_space_gameover_day
    mov ah, 0x55        
.not_space_gameover_day:

.draw_char_gameover:
    mov al, 0xDB       
    mov [es:di], ax
    add di, 2
    loop .loop_gameover
    
    cmp byte [night_mode], 1
    jne .day_gameover_right
    
    mov ax, 0x10DB        
    jmp .extend_right_gameover
    
.day_gameover_right:
    mov ax, 0x45DB      
    
.extend_right_gameover:
    mov cx, 9
.extend_right_loop_gameover:
    mov [es:di], ax
    add di, 2
    loop .extend_right_loop_gameover
    ret
    
print_line_gameover:
    push di
    push si
.print_loop_gameover:
    mov al, [si]
    cmp al, 0
    je .print_done_gameover
    mov [es:di], ax
    add di, 2
    inc si
    jmp .print_loop_gameover
.print_done_gameover:
    pop si
    pop di
    ret

;=======================================
; RANDOM NUMBER FUNCTIONS
;=======================================
init_random_seed:
    push ax
    push bx
    push cx
    push dx

    mov ax, [0x046C]
    mov [rnd_seed], ax

    mov ah, 0x00
    int 0x1A
    xor ax, cx
    xor ax, dx
    xor [rnd_seed], ax

    cmp word [rnd_seed], 0
    jnz seed_ok_random
    mov word [rnd_seed], 0xABCD
seed_ok_random:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

get_random:
    push bx
    push cx

    mov ax, [rnd_seed]
    mov bx, ax
    shl ax, 7
    xor ax, bx
    mov bx, ax
    shr ax, 5
    xor ax, bx
    mov bx, ax
    shl ax, 3
    xor ax, bx
    mov [rnd_seed], ax

    mov bx, [0x046C]
    xor al, bl

    pop cx
    pop bx
    ret

;=======================================
; EXIT
;=======================================
exit_program:
    ; Reset best score when quitting
    mov word [best_score], 0
    mov ax,0x0003 ; clear screen then exit
    int 0x10
    mov ax, 0x4C00
    int 0x21