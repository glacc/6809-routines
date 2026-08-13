START:

    orcc    #%01010000  ; disable interrupts

    lda     #$1F
    ldb     #$FF
    tfr     d,s         ; stack initialization

    clra
    tfr     a,dp        ; dp = $00
