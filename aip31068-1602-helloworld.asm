; memory mapping
;   RAM $0000-$1FFF
;   VIA $2000-$200F repeat to $3FFF
;   ROM $E000-$EFFF

; VIA registers
VIA_BASE equ $2000
    include "./lib/via-regs.asm"

    org     $E000

; VIA I2C bigbang subroutines
I2C_VIA_ORX_ADDR  equ VIA_ORA
I2C_VIA_DDRX_ADDR equ VIA_DDRA

I2C_SCL_MASK equ %00000010
I2C_SDA_MASK equ %00000001

    include "./lib/via-sw-i2c.asm"

; I2C subroutines
    include "./lib/aip31068-sw-i2c.asm"

; dummy irq handler
DUMMY_HANDLER
    rti

IRQ_ISR
    lda     VIA_IFR
    anda    #$80
    beq     1f
    lda     VIA_IFR
    anda    #$40
    beq     1f
    ; VIA T1 interrupt
    bita    VIA_T1_L    ; clear T1 interrupt flag
1
    rti

; main
START
    orcc    #%01010000      ; disable FIRQ & IRQ

    ; S = $1FFF
    ldd     #$1FFF
    tfr     d,s

    ; DP = $00
    clra
    tfr     a,dp

    ; VIA PA&PB setup
    clr     VIA_IER
    
    lda     #$FF
    sta     VIA_DDRA
    sta     VIA_DDRB

    clr     VIA_ORA
    clr     VIA_ORB

    ; VIA timer setup
    lda     #%11000000
    sta     VIA_IER     ; enable VIA IRQ & T1INT

    lda     #%00000000
    sta     VIA_ACR     ; VIA ACR T1 one-shot mode

    andcc   #(~%00010000)   ; enable IRQ

    ; I2C setup
    jsr     I2C_Init

; AiP31068 setup
    ; wait for display setup
    ldd     #15500
    jsr     DelayUsingVIAT1

    ; 2 lines, 5x8 font
    lda     #(AIP31068_CMD_FUNCTION_SETUP|AIP31068_CMD_FUNCTION_SETUP_N)
    jsr     AiP31068_SendCmd

    ; display on with blinking cursor
    lda     #(AIP31068_CMD_DISP_ONOFF|AIP31068_CMD_DISP_ONOFF_D|AIP31068_CMD_DISP_ONOFF_C|AIP31068_CMD_DISP_ONOFF_B)
    jsr     AiP31068_SendCmd

    ; move cursor right without shifting display each DDRAM write
    lda     #(AIP31068_CMD_INPUT_MODE|AIP31068_CMD_INPUT_MODE_ID)
    jsr     AiP31068_SendCmd

    ; clear display
    lda     #AIP31068_CMD_DISP_CLEAR
    jsr     AiP31068_SendCmd

    ; wait for display clear
    ldd     #1600
    jsr     DelayUsingVIAT1

; print string
    ldx     #STR_HELLO
    jsr     AiP31068_SendStr    ; print string for line 1
    
    lda     #(AIP31068_CMD_SET_DDRAM_ADDR|$40)
    jsr     AiP31068_SendCmd    ; move to start of line 2
    ldx     #STR_GLACC
    jsr     AiP31068_SendStr    ; print string for line 2

1   ; halt
    sync
    bra     1b

; D - time to delay
DelayUsingVIAT1
    stb     VIA_T1_L
    sta     VIA_T1C_H

    sync

    rts

STR_HELLO
    fcc     "Hello, world!"
    fcb     0

STR_GLACC
    fcc     "Glacc's 6809 SBC"
    fcb     0

    ; vectors
    include "./lib/int-vec-defs.asm"

    org     VEC_RST
    fdb     START
    org     VEC_NMI
    fdb     DUMMY_HANDLER
    org     VEC_SWI
    fdb     DUMMY_HANDLER
    org     VEC_IRQ
    fdb     IRQ_ISR
    org     VEC_FIRQ
    fdb     DUMMY_HANDLER
    org     VEC_SWI2
    fdb     DUMMY_HANDLER
    org     VEC_SWI3
    fdb     DUMMY_HANDLER
