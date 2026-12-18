; Bidirectional Room Visitor Counter (Dual IR Sensors + LCD)
; Crystal 11.0592 MHz
; Sensor A (outside) = P2.0 , Sensor B (inside) = P2.1
; LCD 4-bit: RS=P3.0  E=P3.1  D4-D7=P3.4-P3.7

ORG 0000H
    LJMP START

ORG 0030H

START:
    MOV P2, #0FFH
    MOV P3, #00H
    MOV R7, #00H

    ACALL LCD_INIT

    MOV A, #080H
    ACALL LCD_CMD
    MOV DPTR, #MSG1
    ACALL PRINT_STR

    MOV A, #0C0H
    ACALL LCD_CMD
    MOV DPTR, #MSG2
    ACALL PRINT_STR

    ACALL SHOW_COUNT

MAIN:
    JNB P2.0, A_FIRST
    JNB P2.1, B_FIRST
    SJMP MAIN

; A then B = entering
A_FIRST:
    JNB P2.1, ENTRY
    JB P2.0, MAIN
    SJMP A_FIRST

ENTRY:
    CJNE R7, #99, DO_INC
    SJMP WAIT_ENTRY
DO_INC:
    INC R7
    ACALL SHOW_COUNT

WAIT_ENTRY:
    JNB P2.0, WAIT_ENTRY
    JNB P2.1, WAIT_ENTRY
    SJMP MAIN

; B then A = exiting
B_FIRST:
    JNB P2.0, EXIT_ROOM
    JB P2.1, MAIN
    SJMP B_FIRST

EXIT_ROOM:
    MOV A, R7
    JZ WAIT_EXIT
    DEC R7
    ACALL SHOW_COUNT

WAIT_EXIT:
    JNB P2.0, WAIT_EXIT
    JNB P2.1, WAIT_EXIT
    SJMP MAIN

; ---------- show R7 as two digits at line 2, column 9 ----------
SHOW_COUNT:
    MOV A, #0C8H
    ACALL LCD_CMD
    MOV A, R7
    MOV B, #10
    DIV AB
    ADD A, #'0'
    ACALL LCD_DATA
    MOV A, B
    ADD A, #'0'
    ACALL LCD_DATA
    RET

; ---------- print string at DPTR (ends with 0) ----------
PRINT_STR:
    CLR A
    MOVC A, @A+DPTR
    JZ PS_END
    ACALL LCD_DATA
    INC DPTR
    SJMP PRINT_STR
PS_END:
    RET

; ---------- LCD init (4-bit) ----------
LCD_INIT:
    MOV R5, #50
    ACALL DELAY_MS

    MOV A, #030H
    ACALL INIT_NIB
    MOV R5, #5
    ACALL DELAY_MS

    MOV A, #030H
    ACALL INIT_NIB
    MOV R5, #5
    ACALL DELAY_MS

    MOV A, #030H
    ACALL INIT_NIB
    MOV R5, #5
    ACALL DELAY_MS

    MOV A, #020H
    ACALL INIT_NIB
    MOV R5, #5
    ACALL DELAY_MS

    MOV A, #028H        ; 4-bit, 2 lines
    ACALL LCD_CMD
    MOV A, #00CH        ; display on, cursor off
    ACALL LCD_CMD
    MOV A, #006H        ; entry mode
    ACALL LCD_CMD
    MOV A, #001H        ; clear
    ACALL LCD_CMD
    RET

INIT_NIB:
    ANL A, #0F0H
    MOV P3, A
    SETB P3.1
    CLR P3.1
    RET

LCD_CMD:
    MOV R6, A
    ANL A, #0F0H
    MOV P3, A
    SETB P3.1
    CLR P3.1
    MOV A, R6
    SWAP A
    ANL A, #0F0H
    MOV P3, A
    SETB P3.1
    CLR P3.1
    MOV R5, #3
    ACALL DELAY_MS
    RET

LCD_DATA:
    MOV R6, A
    ANL A, #0F0H
    ORL A, #001H        ; RS = 1
    MOV P3, A
    SETB P3.1
    CLR P3.1
    MOV A, R6
    SWAP A
    ANL A, #0F0H
    ORL A, #001H
    MOV P3, A
    SETB P3.1
    CLR P3.1
    MOV R5, #1
    ACALL DELAY_MS
    RET

; ---------- delay R5 milliseconds (11.0592 MHz) ----------
DELAY_MS:
    MOV R4, #230
DM1:
    DJNZ R4, DM1
    MOV R4, #230
DM2:
    DJNZ R4, DM2
    DJNZ R5, DELAY_MS
    RET

MSG1: DB 'Room Visitors', 0
MSG2: DB 'Inside: ', 0

END