################# CSC258 Assembly Final Project ###################
# This file contains our implementation of Dr Mario.
#
# Student 1: John Ding
# Student 2: Jiakun Chen
#
# We assert that the code submitted here is entirely our own 
# creation, and will indicate otherwise when it is not.
#
######################## Bitmap Display Configuration ########################
# - Unit width in pixels: 2
# - Unit height in pixels: 2
# - Display width in pixels: 64
# - Display height in pixels: 64
# - Base Address for Display:   0x10008000 ($gp)
##############################################################################

    .data
##############################################################################
# Immutable Data
##############################################################################
# The address of the bitmap display. Don't forget to connect it!
ADDR_DSPL:
    .word 0x10008000
# The address of the keyboard. Don't forget to connect it!
ADDR_KBRD:
    .word 0xffff0000
# The address of the copy of the bitmap display
ADDR_DSPL_COPY:     .word   0x10009000
    
WHITE:      .word   0x00ffffff
BLACK:      .word   0x00000000
GRAY:       .word   0x00404040
BROWN:      .word   0x005d3220
TAN:        .word   0x00f5e49c
RED:        .word   0x00ff0000
BLUE:       .word   0x000000ff
GREEN:      .word   0x0000ff00

##############################################################################
# Mutable Data
##############################################################################
IS_PAUSED:          .word   0
IS_GAME_OVER:       .word   0
SCORE: .word 0
##############################################################################
# Code
##############################################################################
	.text
	.globl main

    # Run the game.
main:
    li $v0, 30
    syscall
    move $s2, $a0 #get start time
    
    jal fill_black
    
    # Initialize the game
    lw $t1, GRAY            # $t1 = dark grey
    lw $t0, ADDR_DSPL       # $t0 = base address for display
    
    addi $t2, $t0, 416      # draw the top lid of the bottle?
    sw $t1, 0($t2)
    addi $t2, $t2, 20
    sw $t1, 0($t2)
    addi $t2, $t2, 108
    sw $t1, 0($t2)
    addi $t2, $t2, 20
    sw $t1, 0($t2)
    
    addi $t2, $t0, 648
    addi $sp, $sp, -4       # update $sp
    sw $t2, 0($sp)          # store val into stack
    jal draw_7_init         # call function draw_7
    lw $t2, 0($sp)          # load result position
    addi $t2, $t2, 16       # calculate new start position
    sw $t2, 0($sp)          # store val into stack
    jal draw_7_init         # call function draw_7
    lw $t2, 0($sp)          # load function return value
    addi $sp, $sp, 4
    
    addi $t2, $t0, 776
    add $t8, $zero, $zero
    add $t9, $zero, 23
loop_bottle_body: 
    beq $t8, $t9, bottle_bottem
    jal draw_bottle_body
    addi $t8, $t8, 1
    addi $t2, $t2, 128
    j loop_bottle_body
    
bottle_bottem:
    lw $t1, GRAY            # $t1 = dark grey
    addi $sp, $sp, -4       # update $sp
    sw $t2, 0($sp)          # store val into stack
    jal draw_7_init         # call function draw_7
    lw $t2, 0($sp)          # load result position
    sw $t1, 0($t2)
    sw $t1, 4($t2)
    sw $t1, 8($t2)
    sw $t1, 12($t2)
    addi $t2, $t2, 16       # calculate new start position
    sw $t2, 0($sp)          # store val into stack
    jal draw_7_init         # call function draw_7
    lw $t2, 0($sp)          # load function return value
    addi $sp, $sp, 4
    
    jal draw_virus_box      # Draw the virus box
    jal draw_mario          # Draw mario
    jal viru
    jal viru
    jal viru
    jal viru
    
    li $a2, 480
    li $a3, 484
    jal random_capsule
    
    li $a2, 468
    li $a3, 472
    jal random_capsule
    
    li $a2, 456
    li $a3, 460
    jal random_capsule
    
    li $a2, 444
    li $a3, 448
    jal random_capsule
    
    li $a2, 552
    li $a3, 556
    jal random_capsule
    
    j game_loop
    
viru:
    add $t8, $zero, $ra       # Save the return address to $t8
    
    li $v0, 42                # Syscall for random number generation
    li $a0, 0                 # Random generator ID
    li $a1, 15                  # Generate a random number between 0 and height (exclusive)
    syscall
    
    addi $a2, $a0, 4
    
    li $v0, 42                # Syscall for random number generation
    li $a0, 0                 # Random generator ID
    li $a1, 10            # Generate a random number between 0 and height (exclusive)
    syscall
    
    addi $a3, $a0, 19
    
    li $v0, 42                # Syscall for random number generation
    li $a0, 0                 # Random generator ID
    li $a1, 3            # Generate a random number between 0 and height (exclusive)
    syscall
    add $a1, $zero, $a3
    add $a3, $zero, $a2
    
    beq $a0, 0, set_red
    beq $a0, 1, set_green
    beq $a0, 2, set_blue
set_red:
    lw $a2, RED
    j print_viru
set_green:
    lw $a2, GREEN
    j print_viru
set_blue:
    lw $a2, BLUE
print_viru:
    add $a0, $zero, $a3
    jal draw_pixel
    add $ra, $zero, $t8
    jr $ra

new_capsule:
    lw $t0, ADDR_DSPL       # $t0 = base address for display
    
    addi $a0, $t0, 444
    addi $a1, $t0, 448
    addi $a2, $t0, 552
    addi $a3, $t0, 556
    
    lw $t1, 0($a0)
    lw $t2, 0($a1)
    sw $t1, 0($a2)
    sw $t2, 0($a3)
    
    addi $a0, $a0, 12
    addi $a1, $a1, 12
    addi $a2, $t0, 444
    addi $a3, $t0, 448
    
    lw $t1, 0($a0)
    lw $t2, 0($a1)
    sw $t1, 0($a2)
    sw $t2, 0($a3)
    
    addi $a0, $a0, 12
    addi $a1, $a1, 12
    addi $a2, $a2, 12
    addi $a3, $a3, 12
    
    lw $t1, 0($a0)
    lw $t2, 0($a1)
    sw $t1, 0($a2)
    sw $t2, 0($a3)
    
    addi $a0, $a0, 12
    addi $a1, $a1, 12
    addi $a2, $a2, 12
    addi $a3, $a3, 12
    
    lw $t1, 0($a0)
    lw $t2, 0($a1)
    sw $t1, 0($a2)
    sw $t2, 0($a3)

    li $a2, 480
    li $a3, 484
    jal random_capsule
    
    addi $t3, $t0, 552
    addi $t4, $t0, 556
    lw $t1, 0($t3)
    lw $t2, 0($t4)
    
    addi $t7, $zero, 128
    jal collision_check
    bne $t9, $zero, game_over
    
    j game_loop
    
random_capsule: 
    li $v0, 42
    li $a0, 0
    li $a1, 6
    syscall
    beq $a0, 0, set_0
    beq $a0, 1, set_1
    beq $a0, 2, set_2
    beq $a0, 3, set_3
    beq $a0, 4, set_4
    beq $a0, 5, set_5
set_0:
    li $t1, 0xff0000
    li $t2, 0xff0000
    j print
set_1:
    li $t1, 0x00ff00
    li $t2, 0x00ff00
    j print
set_2:
    li $t1, 0x0000ff
    li $t2, 0x0000ff
    j print
set_3:
    li $t1, 0xff0000
    li $t2, 0x00ff00
    j print
set_4:
    li $t1, 0xff0000
    li $t2, 0x0000ff
    j print
set_5:
    li $t1, 0x00ff00
    li $t2, 0x0000ff
print:
    lw $t0, ADDR_DSPL       # $t0 = base address for display
    add $t3, $t0, $a2
    add $t4, $t0, $a3
    
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    
    jr $ra
    
draw_7_init: 
    add $t8, $zero, $zero   # i = 0
    add $t9, $zero, 7       # loop 7 times
    lw $t7, 0($sp)          # load val from stack
    addi $sp, $sp, 4        # update $sp
    lw $t1, GRAY            # $t1 = dark grey
draw_7_start:
    beq $t8, $t9, draw_7_end
    sw $t1, 0($t7)
    addi $t8, $t8, 1
    addi $t7, $t7, 4
    j draw_7_start
draw_7_end:
    addi $sp, $sp -4        # update $sp
    sw $t7, 0($sp)          # store return value
    jr $ra
    
draw_bottle_body:
    lw $t1, GRAY            # $t1 = dark grey
    sw $t1, 0($t2)
    sw $t1, 68($t2)
    jr $ra


game_loop:
	# 1a. Check if key has been pressed
check_key_pressed:
    

	lw $t0, ADDR_KBRD               # $t0 = base address for keyboard
    lw $t8, 0($t0)                  # Load first word from keyboard
    beq $t8, 1, keyboard_input      # If first word 1, key is pressed
    
    lw $t5, IS_GAME_OVER
    lw $t6, IS_PAUSED
    addu $t5,$t5,$t6
    beq $zero,$t5,gravity
    b check_key_pressed
    
gravity:
    li $v0, 30
    syscall
    move $s3, $a0 #get current time
    
    lw $t5, SCORE
    li $t6, 100
    multu $t5,$t6
    mflo $t5  
    li $t6, 1000
    subu $t5,$t6,$t5
    li $t6, 300
    blt $t5,$t6,MaxPoints
    subu $s3,$s3,$t5
    bgt $s3,$s2, gravity_fall
    b check_key_pressed
     
MaxPoints:
    subi $s3,$s3,300
    bgt $s3,$s2, gravity_fall
    b check_key_pressed
gravity_fall:
    li $v0, 30
    syscall
    move $s2, $a0
    j respond_to_S

    # 1b. Check which key has been pressed
keyboard_input:                     # A key is pressed
    lw $t0, ADDR_KBRD               # $t0 = base address for keyboard
    lw $a0, 4($t0)                  # Load second word from keyboard
    
    beq $a0, 0x71, respond_to_Q     # Check if the key q was pressed
    beq $a0, 0x72, restart_game     # If second word == R: restart game if possible
    done_restarting_game:
    
    lw $t0, IS_GAME_OVER            # The asdw keyboard won't respond after the game is over, only Q can exit the game
    beq $t0, 1, game_loop
    
    beq $a0, 0x70, toggle_pause     # If second word == P: toggle pause
    
    lw $t0 IS_PAUSED
    beq $t0 1 game_loop
    
    beq $a0, 0x61, respond_to_A
    beq $a0, 0x64, respond_to_D
    beq $a0, 0x73, respond_to_S
    beq $a0, 0x77, respond_to_W

    li $v0, 1                       # ask system to print $a0
    syscall

    b check_key_pressed
    # 2a. Check for collisions
	# 2b. Update locations (capsules)
	# 3. Draw the screen
	
respond_to_A:
    addi $t7, $zero, -4
    jal collision_check
    bne $t9, $zero, sleep
    
    addi $t3, $t3, -4
    addi $t4, $t4, -4
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep

respond_to_D:
    addi $t7, $zero, 4
    jal collision_check
    bne $t9, $zero, sleep
    
    addi $t3, $t3, 4
    addi $t4, $t4, 4
    j sleep

respond_to_S:
    addi $t7, $zero, 128
    jal collision_check
    bne $t9, $zero, supported           # Landing on something, then generate a new capsule
    
    addi $t3, $t3, 128
    addi $t4, $t4, 128
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep

respond_to_W:
    sw $zero, 0($t3)
    sw $zero, 0($t4)
    addi $t4,$t4,-4
    beq $t3,$t4 down
    addi $t4,$t4,8
    beq $t3,$t4 up
    addi $t4,$t4,-132
    beq $t3,$t4 left
    addi $t4,$t4,256
    beq $t3,$t4 right

respond_to_Q:
    j exit

right:
    addi $t4,$t4,-128

    addi $t7, $zero, 4
    jal collision_check
    bne $t9, $zero, sleep
    
    li $v0 31   # MIDI Code
    li $a0 90   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall
    addi $t4,$t4,132
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep
    
left:
    addi $t4,$t4,128

    addi $t7, $zero, -4
    jal collision_check
    bne $t9, $zero, sleep

    li $v0 31   # MIDI Code
    li $a0 90   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall
    addi $t4,$t4,-132
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep
    
up:
    addi $t4,$t4,-4
    
    addi $t7, $zero, -128
    jal collision_check
    bne $t9, $zero, sleep
    
    li $v0 31   # MIDI Code
    li $a0 90   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall
    addi $t4,$t4,-124
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep
down:
    addi $t4,$t4,4
    
    addi $t7, $zero, 128
    jal collision_check
    bne $t9, $zero, sleep
    
    li $v0 31   # MIDI Code
    li $a0 90   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall
    addi $t4,$t4,124
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    j sleep
    
    # 4. Sleep
sleep: 
    jal draw_pill
    li 		$v0, 32
	li 		$a0, 1
	syscall
	
    # 5. Go back to Step 1
    j game_loop
    
collision_check:    
    # addi $t7, $t7, 4  # right collision block
    # addi $t7, $t7, -4  # left collision block
    # addi $t7, $t7, -128  # top collision block
    # addi $t7, $t7, 128  # bottom collision block
    
    sw $zero, 0($t3)         # clear first block
    sw $zero, 0($t4)         # clear second block
    
    add $t9, $t4, $t7         # the collition detection block for the first pill block
    lw $t9, 0($t9)            # load the color value of the collision block
    bne $t9, $zero, return    # early return if anything is there at t9 where block 1 is going
    
    add $t9, $t3, $t7         # the collision detection block for the second pill block
    lw $t9, 0($t9)            # load the color value of the collision block
return:
    jr $ra


#detection for first pill
clear:
    move $t5, $t3
    bne $t6,$t3, clear_one
    
    
    addi $sp, $sp, -4
    sw $ra, 0($sp) 
    jal removing_sound
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    
    j redraw

drop:
    lw $s0, -128($t5)
    bne $s0,$zero,drop_one
    addi $t3,$t3,4
    
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clear
drop_one:
    sw $zero,-128($t5)
    sw $s0,0($t5)
    addi $t5,$t5,-128
    j drop

clear_one:
    
    sw $zero,0($t3)
    lw $s0, -128($t3)
    bne $s0,$zero,drop
    addi $t3,$t3,4
    
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clear
connect_check:
    move $t7,$t3 #t7 holds the position of the surrent block
    lw $t5, -4($t3)     
    beq $t5,$t1, left_most #t3 would be the leftmost block
    move $t6,$t3
    j connect_check_2
connect_check_2:
    lw $t5,4($t6)
    beq $t5,$t1, right_most #t6 is the rightmost block
    sub $t5, $t6, $t3
    addi $t6,$t6,4
    bgt $t5, 11, clear
    move $t3,$t7 #t3 holds the position of the surrent block
    j connect_checkC
right_most:    
    addi $t6,$t6,4
    j connect_check_2

left_most: 
    addi $t3,$t3,-4
    j connect_check
    

redraw: 
    # sw $t1,0($t7) 
    li $t8,123 #$t8 means a square that's suppose to be cleared is redrawn.
    move $t3,$t7 #t3 holds the position of the surrent block
    j connect_checkC
    
    
    

#column detection FIRST PILL
clearC:
    bgt $t6,$t3, clear_oneC
    
    # addi $t5,$t3,0
    # lw $t5,0($t5)
    # bne $t5,$zero, drop_top 
    
    addi $sp, $sp, -4
    sw $ra, 0($sp) 
    jal removing_sound
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    
    j connect_checkB
    
# drop_top:
    
    # li $t7, 268471752
    # bgt $t5, $t7, reached_bottomt
    
    # lw $t7,128($t5)
    # lw $s5, 0($t5)
    # #check bottom
    # beq $t7,$zero,one_dropt
    # j reached_bottomt
# one_dropt:
    # sw $s5,128($t5)
    # sw $zero, 0($t5)
    # addi $t5,$t5,128

    # j drop_top
# reached_bottomt:
    # addi $sp, $sp, -4
    # sw $ra, 0($sp) 
    # jal removing_sound
    # lw $ra, 0($sp)
    # addi $sp, $sp, 4
    
    # j connect_checkB
    
    
    
clear_oneC:
    sw $zero,0($t6)
    addi $t5,$t6,-4
    j drop_all_the_way
    
    # addi $t6,$t6,-128
    
    # lw $t5, SCORE
    # addi $t5,$t5,1
    # sw $t5, SCORE
    
    # j clearC
      
drop_all_the_way:
    
    li $t7, 268471752
    bgt $t5, $t7, reached_bottom
    
    lw $t7,128($t5)
    lw $s5, 0($t5)
    #check bottom
    beq $t7,$zero,one_drop
    addi $t5,$t6,4
    j drop_all_the_wayL

drop_all_the_wayL:
    li $t7, 268471752
    bgt $t5, $t7, reached_bottom_l
    lw $t7,128($t5)
    lw $s5, 0($t5)
    #check bottom
    beq $t7,$zero,one_dropL 
    
    #end drop, proceed next
    addi $t6,$t6,-128
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearC
    
one_drop:
    sw $s5,128($t5)
    sw $zero, 0($t5)
    addi $t5,$t5,128

    j drop_all_the_way
    
reached_bottom:
    addi $t5,$t6,4
    j drop_all_the_wayL
one_dropL:
    sw $s5,128($t5)
    sw $zero, 0($t5)
    addi $t5,$t5,128
    j drop_all_the_wayL
reached_bottom_l:
    addi $t6,$t6,-128
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearC
    
connect_checkC:
    lw $t5, -128($t3)     
    beq $t5,$t1, left_mostC #t3 would be the highest block
    move $t6,$t3
    j connect_check_2C
connect_check_2C:
    lw $t5,128($t6)
    beq $t5,$t1, right_mostC #t6 is the lowest 
    sub $t5, $t6, $t3
    addi $t3, $t3, -128
    bgt $t5, 383, clearC
    beq $t8,123,redraw_clear
    j connect_checkB
    
right_mostC:    
    addi $t6,$t6,128
    j connect_check_2C

left_mostC: 
    addi $t3,$t3,-128
    j connect_checkC

redraw_clear:
    # sw $zero,0($t7) 
    j connect_checkB






#Detection for the second pill
clearB:
    move $t5, $t4
    bne $t6,$t4, clear_oneB
    
    addi $sp, $sp, -4
    sw $ra, 0($sp) 
    jal removing_sound
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    
    j redrawB
    
dropB:
    lw $s0, -128($t5)
    bne $s0,$zero,drop_oneB
    addi $t4,$t4,4
    
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearB
drop_oneB:
    sw $zero,-128($t5)
    sw $s0,0($t5)
    addi $t5,$t5,-128
    j dropB
    
clear_oneB:
    sw $zero,0($t4)
    lw $s0, -128($t4)
    bne $s0,$zero,dropB
    addi $t4,$t4,4
    
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearB
    
connect_checkB:
    move $t7,$t4 #t7 holds the position of the surrent block
    lw $t5, -4($t4)     
    beq $t5,$t2, left_mostB #t4 would be the leftmost block
    move $t6,$t4
    j connect_check_2B
connect_check_2B:
    lw $t5,4($t6)
    beq $t5,$t2, right_mostB #t6 is the rightmost block
    sub $t5, $t6, $t4
    addi $t6,$t6,4
    bgt $t5, 11, clearB
    move $t4,$t7 #RESET T4
    j connect_checkBC
right_mostB:    
    addi $t6,$t6,4
    j connect_check_2B

left_mostB: 
    addi $t4,$t4,-4
    j connect_checkB
    
redrawB: 
    # sw $t2,0($t7) 
    li $t8,148 #$t8 means a square that's suppose to be cleared is redrawn.
    move $t4,$t7 #RESET T4
    j connect_checkBC
    
#column detection SECOND PILL

clearBC:
    bgt $t6,$t4, clear_oneBC
    
    addi $sp, $sp, -4
    sw $ra, 0($sp) 
    jal removing_sound
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    
    jr $ra
clear_oneBC:
    sw $zero,0($t6)
    
    addi $t5,$t6,-4
    j drop_all_the_wayB
    
    # lw $t5, SCORE
    # addi $t5,$t5,1
    # sw $t5, SCORE
    
    # j clearBC
    
drop_all_the_wayB:
    
    li $t7, 268471752
    bgt $t5, $t7, reached_bottomB
    
    lw $t7,128($t5)
    lw $s5, 0($t5)
    #check bottom
    beq $t7,$zero,one_dropB
    addi $t5,$t6,4
    j drop_all_the_wayLB

drop_all_the_wayLB:
    li $t7, 268471752
    bgt $t5, $t7, reached_bottom_lB
    lw $t7,128($t5)
    lw $s5, 0($t5)
    #check bottom
    beq $t7,$zero,one_dropLB
    
    #end drop, proceed next
    addi $t6,$t6,-128
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearBC
    
one_dropB:
    sw $s5,128($t5)
    sw $zero, 0($t5)
    addi $t5,$t5,128

    j drop_all_the_wayB
    
reached_bottomB:
    addi $t5,$t6,4
    j drop_all_the_wayLB
one_dropLB:
    sw $s5,128($t5)
    sw $zero, 0($t5)
    addi $t5,$t5,128
    j drop_all_the_wayLB
reached_bottom_lB:
    addi $t6,$t6,-128
    lw $t5, SCORE
    addi $t5,$t5,1
    sw $t5, SCORE
    
    j clearBC    

connect_checkBC:
    lw $t5, -128($t4)     
    beq $t5,$t2, left_mostBC #t4 would be the leftmost block
    move $t6,$t4
    j connect_check_2BC
connect_check_2BC:
    lw $t5,128($t6)
    beq $t5,$t2, right_mostBC #t6 is the rightmost block
    sub $t5, $t6, $t4
    addi $t4,$t4,-128
    bgt $t5, 383, clearBC
    beq $t8,148,redraw_clearB
    jr $ra
    
right_mostBC:    
    addi $t6,$t6,128
    j connect_check_2BC

left_mostBC: 
    addi $t4,$t4,-128
    j connect_checkBC

redraw_clearB:    
    # sw $zero,0($t7)
    jr $ra

removing_sound:
    li $v0 31   # MIDI Code
    li $a0 45   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall
    jr $ra



draw_pill:
    sw $t1, 0($t3)
    sw $t2, 0($t4)
    jr $ra

supported:
    li $v0 31   # MIDI Code
    li $a0 60   # Note
    li $a1 200  # Duration (ms)
    li $a2 15   # Instrument type
    li $a3 30   # Volumne
    syscall

    jal draw_pill
    jal connect_check
    j new_capsule
    
draw_mario:
    add $t8, $zero, $ra       # Save the return address to $t8

    lw $a2, WHITE
    
    li $a0, 24
    li $a1, 8
    li $a3, 2
    jal draw_vert_line

    li $a0, 22
    li $a1, 14
    li $a3, 2
    jal draw_horz_line

    li $a0, 24
    li $a1, 14
    li $a3, 5
    jal draw_vert_line
    
    li $a0, 25
    li $a1, 13
    li $a3, 6
    jal draw_vert_line
    
    li $a0, 27
    li $a1, 13
    li $a3, 6
    jal draw_vert_line

    li $a0, 28
    li $a1, 14
    li $a3, 5
    jal draw_vert_line

    li $a0, 29
    li $a1, 14
    li $a3, 2
    jal draw_vert_line
    
    li $a0, 26
    li $a1, 15
    jal draw_pixel
    
    li $a0, 26
    li $a1, 16
    jal draw_pixel
   
    li $a0, 26
    li $a1, 11
    jal draw_pixel
    
    lw $a2, TAN
   
    li $a0, 25
    li $a1, 10
    li $a3, 3
    jal draw_horz_line

    li $a0, 24
    li $a1, 11
    jal draw_pixel
    
    li $a0, 27
    li $a1, 11
    jal draw_pixel

    li $a0, 25
    li $a1, 12
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 21
    li $a1, 14
    jal draw_pixel
    
    li $a0, 29
    li $a1, 16
    jal draw_pixel
    
    lw $a2, GRAY
    
    li $a0, 25
    li $a1, 9
    li $a3, 4
    jal draw_horz_line
    
    lw $a2, BLUE
    
    li $a0, 26
    li $a1, 13
    li $a3, 2
    jal draw_vert_line
    
    lw $a2, BROWN
    
    li $a0, 28
    li $a1, 10
    li $a3, 2
    jal draw_horz_line
    
    li $a0, 28
    li $a1, 11
    li $a3, 2
    jal draw_horz_line
    
    li $a0, 28
    li $a1, 12
    li $a3, 2
    jal draw_horz_line
    
    li $a0, 23
    li $a1, 19
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 27
    li $a1, 19
    li $a3, 3
    jal draw_horz_line
    
    add $ra, $zero, $t8       # Load the return address from $t8
    jr $ra
    
draw_virus_box:
    add $t8, $zero, $ra       # Save the return address to $t8

    lw $a2, GRAY
    
    li $a0, 23
    li $a1, 23
    li $a3, 7
    jal draw_horz_line
    
    li $a0, 23
    li $a1, 29
    li $a3, 7
    jal draw_horz_line
    
    li $a0, 23
    li $a1, 23
    li $a3, 7
    jal draw_vert_line
 
    li $a0, 29
    li $a1, 23
    li $a3, 7
    jal draw_vert_line
    
    lw $a2, BLUE
    li $a0, 26
    li $a1, 25
    jal draw_pixel
    
    lw $a2, RED
    li $a0, 27
    li $a1, 27
    jal draw_pixel
    
    lw $a2, GREEN
    li $a0, 25
    li $a1, 27
    jal draw_pixel
 
    add $ra, $zero, $t8       # Load the return address from $t8
    jr $ra
    
draw_horz_line:
# $a0 = X pos
# $a1 = Y pos
# $a2 = color
# $a3 = length

    beq $a3, $zero, return    # Break when done (length == 0)
    add $t9, $zero, $ra       # Save the original return address
    jal draw_pixel          # Draw a pixel
    add $ra, $zero, $t9       # Load the original return address
    addi $a0, $a0, 1          # Increment the X pos
    addi $a3, $a3, -1         # Decrease the length by 1
    
    j draw_horz_line        # Back to top

draw_vert_line:
# $a0 = X pos
# $a1 = Y pos
# $a2 = color
# $a3 = length

    beq $a3, $zero, return  # Break when done (length == 0)
    add $t9, $zero, $ra       # Save the original return address
    jal draw_pixel          # Draw a pixel
    add $ra, $zero, $t9       # Load the original return address
    addi $a1, $a1, 1          # Increment the Y pos
    addi $a3, $a3, -1         # Decrease the length by 1
    
    j draw_vert_line        # Back to top

draw_pixel:
# $a0 = X pos
# $a1 = Y pos
# $a2 = color
# $ra = return address

    lw $t0, ADDR_DSPL   # Load the address of the copy of the board
    
    sll $t5, $a0, 2       # Multiply the X pos by 4 (shift left 2)
    add $t0, $t0, $t5     # Add the X pos to the root
    
    sll $t5, $a1, 2       # Multiply the Y pos by 4 (shift left 2)
    sll $t5, $t5, 5       # Multiply the Y pos by 32 (shift left 5)
    add $t0, $t0, $t5     # Add the Y pos to the root

    sw $a2, 0($t0)       # Draw the pixel
    jr $ra              # Return to function call

game_over:
    li $v0, 31   # MIDI Code
    li $a0, 30   # Note
    li $a1, 2000  # Duration (ms)
    li $a2, 15   # Instrument type
    li $a3, 30   # Volumne
    syscall
    
    jal draw_game_over
    
    addi $t0, $zero, 1
    sw $t0, IS_GAME_OVER
    j game_loop

fill_black:
# $t0 = overridden
# $t1 = overridden
# $t2 = overridden
    lw $t0, ADDR_DSPL    # Load the address of the copy of the board
    lw $t1, BLACK        # Load black
    li $t2, 1024         # Initialize a counter that counts from 1024 -> 0
    
    fill_black_loop:
        sw $t1, 0($t0)       # Save black to the current location on the copy of the board
        addi $t0, $t0, 4      # Increase the current location on the bitmap
        addi $t2, $t2, -1     # Decrease the counter by one
        bne $t2, $zero, fill_black_loop   # If counter != 0: loop again
    jr $ra

draw_game_over:
    add $t8, $zero, $ra       # Save the return address to $t8
    
    jal fill_black
    lw $a2, WHITE
    
    # Draw GAME OVER message
    
    li $a0, 3
    li $a1, 5
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 6
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 12
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 13
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 10
    li $a1, 5
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 10
    li $a1, 6
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 10
    li $a1, 9
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 10
    li $a1, 10
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 5
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 6
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 5
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 6
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 8
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 9
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 12
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 13
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 18
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 19
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 25
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 26
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 18
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 19
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 25
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 26
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 21
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 17
    li $a1, 22
    li $a3, 3
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 18
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 19
    li $a3, 5
    jal draw_horz_line
     
    li $a0, 24
    li $a1, 22
    li $a3, 4
    jal draw_horz_line
    
    li $a0, 24
    li $a1, 23
    li $a3, 5
    jal draw_horz_line
    
    li $a0, 3
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 7
    li $a1, 9
    li $a3, 5
    jal draw_vert_line
         
    li $a0, 6
    li $a1, 9
    li $a3, 2
    jal draw_vert_line
         
    li $a0, 10
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 14
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 17
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
     
    li $a0, 19
    li $a1, 5
    li $a3, 5
    jal draw_vert_line
         
    li $a0, 21
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
    
    li $a0, 24
    li $a1, 5
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 3
    li $a1, 18
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 7
    li $a1, 18
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 10
    li $a1, 18
    li $a3, 5
    jal draw_vert_line
    
    li $a0, 14
    li $a1, 18
    li $a3, 5
    jal draw_vert_line
         
    li $a0, 11
    li $a1, 21
    li $a3, 5
    jal draw_vert_line
         
    li $a0, 13
    li $a1, 21
    li $a3, 5
    jal draw_vert_line
         
    li $a0, 12
    li $a1, 24
    li $a3, 3
    jal draw_vert_line
         
    li $a0, 17
    li $a1, 18
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 24
    li $a1, 18
    li $a3, 9
    jal draw_vert_line
         
    li $a0, 28
    li $a1, 18
    li $a3, 4
    jal draw_vert_line
         
    li $a0, 28
    li $a1, 23
    li $a3, 4
    jal draw_vert_line
    
    add $ra, $zero, $t8       # Load the return address from $t8
    jr $ra

restart_game:
    lw $t0, IS_GAME_OVER
    beq $t0, 0, done_restarting_game      # If game is not over do nothing

    sw $zero, IS_GAME_OVER
    j main  
    
toggle_pause:
    lw $t9, IS_PAUSED
    
    beq $t9, 0, pause_game
    beq $t9, 1, resume_game
    
    pause_game:
        addi $t9, $zero, 1
        sw $t9, IS_PAUSED
        
        jal draw_pause_sign 
        j game_loop
        
    resume_game:
        add $t9, $zero, $zero
        sw $t9, IS_PAUSED
        j cancel_pause_sign  
        
draw_pause_sign:

    add $t8, $zero, $ra       # Save the return address to $t8
    lw $a2, WHITE
    
    li $a0, 27
    li $a1, 2
    li $a3, 3
    jal draw_vert_line
    
    li $a0, 29
    li $a1, 2
    li $a3, 3
    jal draw_vert_line
    
    add $ra, $zero, $t8       # Load the return address from $t8
    jr $ra
    
cancel_pause_sign: 
    lw $a2, BLACK
    
    li $a0, 27
    li $a1, 2
    li $a3, 3
    jal draw_vert_line
    
    li $a0, 29
    li $a1, 2
    li $a3, 3
    jal draw_vert_line
    
    j game_loop
    
exit:
    li $v0, 10              # terminate the program gracefully
    syscall
