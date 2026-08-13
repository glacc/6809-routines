    
VIA_BASE equ $2000
    include "lib/via-regs.asm"

    org     $E000

    ; start
    include "lib/start.asm"

    ; VIA setup
    clr     >VIA_IER

    lda     #$EE
    sta     >VIA_PCR

    lda     #$FF
    sta     >VIA_DDRA
    sta     >VIA_DDRB

    clr     >VIA_ORA
    sta     >VIA_ORB

1   ; loop
    inc     >VIA_ORA
    dec     >VIA_ORB

    bra     1b

    org     $FFFE
VEC_RST:
    fdb     START
