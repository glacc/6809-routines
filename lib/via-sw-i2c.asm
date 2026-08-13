; defs
;   I2C_VIA_ORX_ADDR  - which VIA ORX  will be used
;   I2C_VIA_DDRX_ADDR - which VIA DDRX will be used
;
;   I2C_SCL_MASK - which PXy will be used as SCL
;   I2C_SDA_MASK - which PXy will be used as SDA
;

I2C_SCL_MASK_INV equ ~I2C_SCL_MASK
I2C_SDA_MASK_INV equ ~I2C_SDA_MASK

I2C_LDA_ADDR_WR macro
    lda     #((\1<<1)|0)
    endm

I2C_LDA_ADDR_RD macro
    lda     #((\1<<1)|1)
    endm

I2C_Init
    pshs    a

    lda     >I2C_VIA_DDRX_ADDR
    ora     #(I2C_SCL_MASK|I2C_SDA_MASK)
    sta     >I2C_VIA_DDRX_ADDR

    lda     >I2C_VIA_ORX_ADDR
    ora     #(I2C_SCL_MASK|I2C_SDA_MASK)
    sta     >I2C_VIA_ORX_ADDR

    puls    a

    rts

I2C_Start
    pshs    a

    lda     >I2C_VIA_ORX_ADDR
    anda    #I2C_SDA_MASK_INV
    sta     >I2C_VIA_ORX_ADDR   ; SDA = 0
    anda    #I2C_SCL_MASK_INV
    sta     >I2C_VIA_ORX_ADDR   ; SCL = 0

    puls    a

    rts

I2C_Stop
    pshs    a

    lda     >I2C_VIA_ORX_ADDR
    ora     #I2C_SCL_MASK
    sta     >I2C_VIA_ORX_ADDR   ; SCL = 1
    ora     #I2C_SDA_MASK
    sta     >I2C_VIA_ORX_ADDR   ; SDA = 1

    puls    a

    rts

; A - data to write
; return ACK status to register A
I2C_WriteByte
    pshs    b

    pshs    a       ; s+1 - data

    lda     #8
    pshs    a       ; s+0 - loop_counter

    ldb     1,s     ; B = data

1   ; loop before ACK
    andb    #$80
    beq     2f
    ; MSB == 1
    lda     >I2C_VIA_ORX_ADDR
    ora     #I2C_SDA_MASK       ; SDA = 1
    bra     3f
2   ; MSB == 0
    lda     >I2C_VIA_ORX_ADDR
    anda    #I2C_SDA_MASK_INV   ; SDA = 0
3
    sta     >I2C_VIA_ORX_ADDR   ; update SDA pin

    ora     #I2C_SCL_MASK
    sta     >I2C_VIA_ORX_ADDR   ; SCL = 1

    ldb     1,s
    aslb
    stb     1,s                 ; data <<= 1

    anda    #I2C_SCL_MASK_INV
    sta     >I2C_VIA_ORX_ADDR   ; SCL = 0
    
    dec     ,s
    bne     1b      ; if loop_counter-- != 0 then loop

    ; get ACK
    ldb     >I2C_VIA_DDRX_ADDR
    andb    #I2C_SDA_MASK_INV
    stb     >I2C_VIA_DDRX_ADDR  ; set SDA pin to input mode

    ldb     >I2C_VIA_ORX_ADDR
    orb     #I2C_SCL_MASK
    stb     >I2C_VIA_ORX_ADDR   ; SCL = 1

    ldb     >I2C_VIA_ORX_ADDR
    andb    #I2C_SDA_MASK
    beq     1f
    ; SDA == 1 (negate)
    clra            ; A = 0
    bra     2f
1   ; SDA == 0 (assert)
    lda     #1      ; A = 1
2
    ldb     >I2C_VIA_ORX_ADDR
    andb    #I2C_SCL_MASK_INV
    stb     >I2C_VIA_ORX_ADDR   ; SCL = 0

    andb    #I2C_SDA_MASK_INV
    stb     >I2C_VIA_ORX_ADDR   ; SDA = 0

    ldb     >I2C_VIA_DDRX_ADDR
    orb     #I2C_SDA_MASK
    stb     >I2C_VIA_DDRX_ADDR  ; set SDA pin to output mode

    puls    b
    puls    b
    puls    b

    rts
