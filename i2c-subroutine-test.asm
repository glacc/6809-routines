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

    ; dummy irq handler
DUMMY_HANDLER
    rti

    ; main
START
    orcc    #%01010000  ; disable interrupts

    ; S = $1FFF
    ldd     #$1FFF
    tfr     d,s

    ; DP = $00
    clra
    tfr     a,dp

    ; VIA setup
    clr     >VIA_IER
    
    lda     #$FF
    sta     >VIA_DDRA
    sta     >VIA_DDRB

    clr     >VIA_ORA
    clr     >VIA_ORB

    ; I2C setup
    jsr     I2C_Init

1
    jsr     I2C_Start

    I2C_LDA_ADDR_WR $67
    jsr     I2C_WriteByte

    lda     #$A5
    jsr     I2C_WriteByte

    lda     #$5A
    jsr     I2C_WriteByte

    jsr     I2C_WriteByte

    jsr     I2C_Stop

    lda     >VIA_ORA
    lsra
    lsra
    inca
    asla
    asla
    pshs    a
    lda     >VIA_ORA
    anda    #%00000011
    ora     0,s
    sta     >VIA_ORA
    puls    a

    bra     1b

    ; vectors
    include "./lib/int-vec-defs.asm"

    org     VEC_RST
    fdb     START
    org     VEC_NMI
    fdb     DUMMY_HANDLER
    org     VEC_SWI
    fdb     DUMMY_HANDLER
    org     VEC_IRQ
    fdb     DUMMY_HANDLER
    org     VEC_FIRQ
    fdb     DUMMY_HANDLER
    org     VEC_SWI2
    fdb     DUMMY_HANDLER
    org     VEC_SWI3
    fdb     DUMMY_HANDLER
