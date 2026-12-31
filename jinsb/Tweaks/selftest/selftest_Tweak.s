	.build_version ios, 15, 0	sdk_version 26, 5
	.ptrauth_abi_version 0
	.ptrauth_abi_version 0
                                        ; Start of file scope inline assembly
	.linker_option "-framework", "CydiaSubstrate"


                                        ; End of file scope inline assembly
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	2                               ; -- Begin function -[STView initWithFrame:]
"-[STView initWithFrame:]":             ; @"\01-[STView initWithFrame:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	sub	sp, sp, #80
	stp	d11, d10, [sp, #16]             ; 16-byte Folded Spill
	stp	d9, d8, [sp, #32]               ; 16-byte Folded Spill
	stp	x20, x19, [sp, #48]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #64]             ; 16-byte Folded Spill
	add	x29, sp, #64
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset b8, -40
	.cfi_offset b9, -48
	.cfi_offset b10, -56
	.cfi_offset b11, -64
	mov.16b	v8, v3
	mov.16b	v9, v2
	mov.16b	v10, v1
	mov.16b	v11, v0
Lloh0:
	adrp	x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGE
Lloh1:
	ldr	x8, [x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGEOFF]
	stp	x0, x8, [sp]
Lloh2:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_@PAGE
Lloh3:
	ldr	x20, [x8, _OBJC_SELECTOR_REFERENCES_@PAGEOFF]
	mov	x0, sp
	mov	x1, x20
	bl	_objc_msgSendSuper2
	mov	x19, x0
	cbz	x0, LBB0_2
; %bb.1:
Lloh4:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_@PAGE
Lloh5:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_@PAGEOFF]
	bl	_objc_alloc
	mov	x8, #4630826316843712512        ; =0x4044000000000000
	fmov	d3, x8
	fmov	d0, #1.00000000
	fmov	d1, #2.00000000
	fmov	d2, #30.00000000
	mov	x1, x20
	bl	_objc_msgSend
Lloh6:
	adrp	x8, _OBJC_IVAR_$_STView._label@PAGE
Lloh7:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._label@PAGEOFF]
	add	x20, x19, x8
	ldr	x8, [x20]
	str	x0, [x20]
	mov	x0, x8
	bl	_objc_release
	ldr	x0, [x20]
Lloh8:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.2@PAGE
Lloh9:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.2@PAGEOFF]
Lloh10:
	adrp	x2, l__unnamed_cfstring_@PAGE
Lloh11:
	add	x2, x2, l__unnamed_cfstring_@PAGEOFF
	bl	_objc_msgSend
	ldr	x0, [x20]
Lloh12:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.4@PAGE
Lloh13:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.4@PAGEOFF]
	mov	w2, #1                          ; =0x1
	bl	_objc_msgSend
	ldr	x2, [x20]
Lloh14:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.6@PAGE
Lloh15:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.6@PAGEOFF]
	mov	x0, x19
	bl	_objc_msgSend
Lloh16:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.7@PAGE
Lloh17:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.7@PAGEOFF]
Lloh18:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.9@PAGE
Lloh19:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.9@PAGEOFF]
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x20, x0
Lloh20:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.11@PAGE
Lloh21:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.11@PAGEOFF]
	mov	x0, x19
	mov	x2, x20
	bl	_objc_msgSend
	mov	x0, x20
	bl	_objc_release
Lloh22:
	adrp	x8, _OBJC_IVAR_$_STView._saved@PAGE
Lloh23:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._saved@PAGEOFF]
	add	x8, x19, x8
	stp	d11, d10, [x8]
	stp	d9, d8, [x8, #16]
LBB0_2:
	mov	x0, x19
	ldp	x29, x30, [sp, #64]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #48]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #32]               ; 16-byte Folded Reload
	ldp	d11, d10, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #80
	retab
	.loh AdrpLdr	Lloh2, Lloh3
	.loh AdrpLdr	Lloh0, Lloh1
	.loh AdrpLdr	Lloh22, Lloh23
	.loh AdrpLdr	Lloh20, Lloh21
	.loh AdrpLdr	Lloh18, Lloh19
	.loh AdrpAdrp	Lloh16, Lloh18
	.loh AdrpLdr	Lloh16, Lloh17
	.loh AdrpLdr	Lloh14, Lloh15
	.loh AdrpLdr	Lloh12, Lloh13
	.loh AdrpAdd	Lloh10, Lloh11
	.loh AdrpLdr	Lloh8, Lloh9
	.loh AdrpLdr	Lloh6, Lloh7
	.loh AdrpLdr	Lloh4, Lloh5
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView layoutSubviews]
"-[STView layoutSubviews]":             ; @"\01-[STView layoutSubviews]"
	.cfi_startproc
; %bb.0:
	pacibsp
	sub	sp, sp, #64
	stp	d9, d8, [sp, #16]               ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset b8, -40
	.cfi_offset b9, -48
	mov	x19, x0
Lloh24:
	adrp	x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGE
Lloh25:
	ldr	x8, [x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGEOFF]
	stp	x0, x8, [sp]
Lloh26:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.13@PAGE
Lloh27:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.13@PAGEOFF]
	mov	x0, sp
	bl	_objc_msgSendSuper2
Lloh28:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.15@PAGE
Lloh29:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.15@PAGEOFF]
	mov	x0, x19
	bl	_objc_msgSend
Lloh30:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.17@PAGE
Lloh31:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.17@PAGEOFF]
	add	w2, w0, #1
	mov	x0, x19
	bl	_objc_msgSend
Lloh32:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.19@PAGE
Lloh33:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.19@PAGEOFF]
	mov	x0, x19
	bl	_objc_msgSend
	fmov	d0, #0.50000000
	fmul	d8, d2, d0
Lloh34:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.21@PAGE
Lloh35:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.21@PAGEOFF]
	mov	x0, x19
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x19, x0
Lloh36:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.23@PAGE
Lloh37:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.23@PAGEOFF]
	movi.2d	v0, #0000000000000000
	movi.2d	v1, #0000000000000000
	fmov	d3, #10.00000000
	mov.16b	v2, v8
	bl	_objc_msgSend
	mov	x0, x19
	bl	_objc_release
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #16]               ; 16-byte Folded Reload
	add	sp, sp, #64
	retab
	.loh AdrpLdr	Lloh36, Lloh37
	.loh AdrpLdr	Lloh34, Lloh35
	.loh AdrpLdr	Lloh32, Lloh33
	.loh AdrpLdr	Lloh30, Lloh31
	.loh AdrpLdr	Lloh28, Lloh29
	.loh AdrpLdr	Lloh26, Lloh27
	.loh AdrpLdr	Lloh24, Lloh25
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView hitTest:withEvent:]
"-[STView hitTest:withEvent:]":         ; @"\01-[STView hitTest:withEvent:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	sub	sp, sp, #48
	stp	x20, x19, [sp, #16]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #32]             ; 16-byte Folded Spill
	add	x29, sp, #32
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x0
Lloh38:
	adrp	x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGE
Lloh39:
	ldr	x8, [x8, l_OBJC_CLASSLIST_SUP_REFS_$_@PAGEOFF]
	stp	x0, x8, [sp]
Lloh40:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.25@PAGE
Lloh41:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.25@PAGEOFF]
	mov	x0, sp
	bl	_objc_msgSendSuper2
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x20, x0
	cmp	x0, x19
	csel	x19, xzr, x0, eq
	mov	x0, x19
	bl	_objc_retain
	mov	x0, x20
	bl	_objc_release
	mov	x0, x19
	ldp	x29, x30, [sp, #32]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #48
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp591
	brk	#0xc471
Ltmp591:
	b	_objc_autoreleaseReturnValue
	.loh AdrpLdr	Lloh40, Lloh41
	.loh AdrpLdr	Lloh38, Lloh39
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView tapped:]
"-[STView tapped:]":                    ; @"\01-[STView tapped:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x0
Lloh42:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.27@PAGE
Lloh43:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.27@PAGEOFF]
	bl	_objc_msgSend
Lloh44:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.29@PAGE
Lloh45:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.29@PAGEOFF]
	add	w2, w0, #1
	mov	x0, x19
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp592
	brk	#0xc471
Ltmp592:
	b	_objc_msgSend
	.loh AdrpLdr	Lloh44, Lloh45
	.loh AdrpLdr	Lloh42, Lloh43
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function +[STView kind]
"+[STView kind]":                       ; @"\01+[STView kind]"
	.cfi_startproc
; %bb.0:
Lloh46:
	adrp	x0, l__unnamed_cfstring_.32@PAGE
Lloh47:
	add	x0, x0, l__unnamed_cfstring_.32@PAGEOFF
	ret
	.loh AdrpAdd	Lloh46, Lloh47
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView label]
"-[STView label]":                      ; @"\01-[STView label]"
	.cfi_startproc
; %bb.0:
Lloh48:
	adrp	x8, _OBJC_IVAR_$_STView._label@PAGE
Lloh49:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._label@PAGEOFF]
	add	x8, x0, x8
	ldr	x0, [x8]
	ret
	.loh AdrpLdr	Lloh48, Lloh49
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView setLabel:]
"-[STView setLabel:]":                  ; @"\01-[STView setLabel:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x2
Lloh50:
	adrp	x8, _OBJC_IVAR_$_STView._label@PAGE
Lloh51:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._label@PAGEOFF]
	add	x20, x0, x8
	mov	x0, x2
	bl	_objc_retain
	ldr	x0, [x20]
	str	x19, [x20]
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp593
	brk	#0xc471
Ltmp593:
	b	_objc_release
	.loh AdrpLdr	Lloh50, Lloh51
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView saved]
"-[STView saved]":                      ; @"\01-[STView saved]"
	.cfi_startproc
; %bb.0:
Lloh52:
	adrp	x8, _OBJC_IVAR_$_STView._saved@PAGE
Lloh53:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._saved@PAGEOFF]
	add	x8, x0, x8
	ldp	d0, d1, [x8]
	ldp	d2, d3, [x8, #16]
	ret
	.loh AdrpLdr	Lloh52, Lloh53
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView setSaved:]
"-[STView setSaved:]":                  ; @"\01-[STView setSaved:]"
	.cfi_startproc
; %bb.0:
Lloh54:
	adrp	x8, _OBJC_IVAR_$_STView._saved@PAGE
Lloh55:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._saved@PAGEOFF]
	add	x8, x0, x8
	stp	d0, d1, [x8]
	stp	d2, d3, [x8, #16]
	ret
	.loh AdrpLdr	Lloh54, Lloh55
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView layouts]
"-[STView layouts]":                    ; @"\01-[STView layouts]"
	.cfi_startproc
; %bb.0:
Lloh56:
	adrp	x8, _OBJC_IVAR_$_STView._layouts@PAGE
Lloh57:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._layouts@PAGEOFF]
	add	x8, x0, x8
	ldr	w0, [x8]
	ret
	.loh AdrpLdr	Lloh56, Lloh57
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView setLayouts:]
"-[STView setLayouts:]":                ; @"\01-[STView setLayouts:]"
	.cfi_startproc
; %bb.0:
Lloh58:
	adrp	x8, _OBJC_IVAR_$_STView._layouts@PAGE
Lloh59:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._layouts@PAGEOFF]
	add	x8, x0, x8
	str	w2, [x8]
	ret
	.loh AdrpLdr	Lloh58, Lloh59
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView taps]
"-[STView taps]":                       ; @"\01-[STView taps]"
	.cfi_startproc
; %bb.0:
Lloh60:
	adrp	x8, _OBJC_IVAR_$_STView._taps@PAGE
Lloh61:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._taps@PAGEOFF]
	add	x8, x0, x8
	ldr	w0, [x8]
	ret
	.loh AdrpLdr	Lloh60, Lloh61
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView setTaps:]
"-[STView setTaps:]":                   ; @"\01-[STView setTaps:]"
	.cfi_startproc
; %bb.0:
Lloh62:
	adrp	x8, _OBJC_IVAR_$_STView._taps@PAGE
Lloh63:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._taps@PAGEOFF]
	add	x8, x0, x8
	str	w2, [x8]
	ret
	.loh AdrpLdr	Lloh62, Lloh63
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STView .cxx_destruct]
"-[STView .cxx_destruct]":              ; @"\01-[STView .cxx_destruct]"
	.cfi_startproc
; %bb.0:
Lloh64:
	adrp	x8, _OBJC_IVAR_$_STView._label@PAGE
Lloh65:
	ldrsw	x8, [x8, _OBJC_IVAR_$_STView._label@PAGEOFF]
	add	x0, x0, x8
	mov	x1, #0                          ; =0x0
	b	_objc_storeStrong
	.loh AdrpLdr	Lloh64, Lloh65
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STObserver note:]
"-[STObserver note:]":                  ; @"\01-[STObserver note:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x22, x21, [sp, #-48]!           ; 16-byte Folded Spill
	stp	x20, x19, [sp, #16]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #32]             ; 16-byte Folded Spill
	add	x29, sp, #32
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	mov	x19, x0
Lloh66:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.63@PAGE
Lloh67:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.63@PAGEOFF]
	mov	x0, x2
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x20, x0
Lloh68:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.68@PAGE
Lloh69:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.68@PAGEOFF]
Lloh70:
	adrp	x2, l__unnamed_cfstring_.66@PAGE
Lloh71:
	add	x2, x2, l__unnamed_cfstring_.66@PAGEOFF
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x21, x0
Lloh72:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.70@PAGE
Lloh73:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.70@PAGEOFF]
	mov	x0, x19
	mov	x2, x21
	bl	_objc_msgSend
	mov	x0, x21
	bl	_objc_release
	mov	x0, x20
	ldp	x29, x30, [sp, #32]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #16]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp], #48             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp594
	brk	#0xc471
Ltmp594:
	b	_objc_release
	.loh AdrpLdr	Lloh72, Lloh73
	.loh AdrpAdd	Lloh70, Lloh71
	.loh AdrpLdr	Lloh68, Lloh69
	.loh AdrpLdr	Lloh66, Lloh67
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STObserver got]
"-[STObserver got]":                    ; @"\01-[STObserver got]"
	.cfi_startproc
; %bb.0:
	ldr	x0, [x0, #8]
	ret
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STObserver setGot:]
"-[STObserver setGot:]":                ; @"\01-[STObserver setGot:]"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x2
	mov	x20, x0
	mov	x0, x2
	bl	_objc_retain
	ldr	x0, [x20, #8]
	str	x19, [x20, #8]
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp595
	brk	#0xc471
Ltmp595:
	b	_objc_release
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function -[STObserver .cxx_destruct]
"-[STObserver .cxx_destruct]":          ; @"\01-[STObserver .cxx_destruct]"
	.cfi_startproc
; %bb.0:
	add	x0, x0, #8
	mov	x1, #0                          ; =0x0
	b	_objc_storeStrong
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ; -- Begin function st_run
lCPI18_0:
	.quad	0x4051800000000000              ; double 70
lCPI18_1:
	.quad	0x4041800000000000              ; double 35
lCPI18_10:
	.long	536870912                       ; 0x20000000
	.long	32                              ; 0x20
lCPI18_11:
	.long	3254779904                      ; 0xc2000000
	.long	0                               ; 0x0
lCPI18_12:
	.quad	0x4059400000000000              ; double 101
	.section	__TEXT,__literal16,16byte_literals
	.p2align	4, 0x0
lCPI18_2:
	.quad	0x3fe0000000000000              ; double 0.5
	.quad	0x3ff8000000000000              ; double 1.5
lCPI18_3:
	.quad	0x4004000000000000              ; double 2.5
	.quad	0x400c000000000000              ; double 3.5
lCPI18_4:
	.quad	0x4012000000000000              ; double 4.5
	.quad	0x4016000000000000              ; double 5.5
lCPI18_5:
	.quad	0x401a000000000000              ; double 6.5
	.quad	0x401e000000000000              ; double 7.5
lCPI18_6:
	.quad	0x4021000000000000              ; double 8.5
	.quad	0x4023000000000000              ; double 9.5
lCPI18_7:
	.quad	0x4025000000000000              ; double 10.5
	.quad	0x4027000000000000              ; double 11.5
lCPI18_8:
	.quad	0x4029000000000000              ; double 12.5
	.quad	0x402b000000000000              ; double 13.5
lCPI18_9:
	.quad	0x402d000000000000              ; double 14.5
	.quad	0x402f000000000000              ; double 15.5
	.section	__TEXT,__text,regular,pure_instructions
	.globl	_st_run
	.p2align	2
_st_run:                                ; @st_run
Lfunc_begin0:
	.cfi_startproc
	.cfi_personality 155, ___objc_personality_v0
	.cfi_lsda 16, Lexception0
; %bb.0:
	pacibsp
	stp	d11, d10, [sp, #-128]!          ; 16-byte Folded Spill
	stp	d9, d8, [sp, #16]               ; 16-byte Folded Spill
	stp	x28, x27, [sp, #32]             ; 16-byte Folded Spill
	stp	x26, x25, [sp, #48]             ; 16-byte Folded Spill
	stp	x24, x23, [sp, #64]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #80]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #96]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #112]            ; 16-byte Folded Spill
	add	x29, sp, #112
	sub	sp, sp, #720
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	.cfi_offset w25, -72
	.cfi_offset w26, -80
	.cfi_offset w27, -88
	.cfi_offset w28, -96
	.cfi_offset b8, -104
	.cfi_offset b9, -112
	.cfi_offset b10, -120
	.cfi_offset b11, -128
Lloh74:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh75:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh76:
	ldr	x8, [x8]
	stur	x8, [x29, #-136]
	adrp	x8, _g_fail@PAGE
	str	wzr, [x8, _g_fail@PAGEOFF]
	bl	_objc_autoreleasePoolPush
	str	x0, [sp, #64]                   ; 8-byte Folded Spill
Lloh77:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.81@PAGE
Lloh78:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.81@PAGEOFF]
Lloh79:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.83@PAGE
Lloh80:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.83@PAGEOFF]
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x19, x0
Lloh81:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.19@PAGE
Lloh82:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.19@PAGEOFF]
	bl	_objc_msgSend
	mov.16b	v8, v2
	mov.16b	v9, v3
	mov	x0, x19
	bl	_objc_release
Lloh83:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.7@PAGE
Lloh84:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.7@PAGEOFF]
Lloh85:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.9@PAGE
Lloh86:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.9@PAGEOFF]
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	stp	xzr, xzr, [sp, #408]
	stp	xzr, xzr, [sp, #392]
Lloh87:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.85@PAGE
Lloh88:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.85@PAGEOFF]
Ltmp0:
	add	x2, sp, #416
	add	x3, sp, #408
	add	x4, sp, #400
	add	x5, sp, #392
	str	x0, [sp, #72]                   ; 8-byte Folded Spill
	bl	_objc_msgSend
Ltmp1:
; %bb.1:
	mov	x8, #4636737291354636288        ; =0x4059000000000000
	fmov	d0, x8
	fcmp	d8, d0
	cset	w8, gt
	and	w8, w8, w0
	ldp	d1, d0, [sp, #408]
	ldr	d2, [sp, #392]
	cmp	w8, #1
	fmov	d3, #1.00000000
	fccmp	d0, d3, #0, eq
	b.ne	LBB18_5
; %bb.2:
	fcmp	d1, #0.0
	b.ne	LBB18_5
; %bb.3:
	fcmp	d2, d3
	b.ne	LBB18_5
; %bb.4:
Lloh89:
	adrp	x8, l_.str.89@PAGE
Lloh90:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_6
LBB18_5:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh91:
	adrp	x8, l_.str.90@PAGE
Lloh92:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_6:
	ldr	d3, [sp, #400]
Ltmp2:
	stp	d3, d2, [sp, #40]
	stp	d0, d1, [sp, #24]
	stp	d8, d9, [sp, #8]
Lloh93:
	adrp	x0, l__unnamed_cfstring_.88@PAGE
Lloh94:
	add	x0, x0, l__unnamed_cfstring_.88@PAGEOFF
	str	x8, [sp]
	bl	_rl_log
Ltmp3:
; %bb.7:
Lloh95:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.91@PAGE
Lloh96:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.91@PAGEOFF]
Lloh97:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.93@PAGE
Lloh98:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.93@PAGEOFF]
Ltmp4:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp5:
; %bb.8:
	mov	x19, x0
Lloh99:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.95@PAGE
Lloh100:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.95@PAGEOFF]
Ltmp6:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	str	x0, [sp, #120]                  ; 8-byte Folded Spill
Ltmp7:
; %bb.9:
Ltmp8:
	mov	x0, x19
	bl	_objc_release
Ltmp9:
; %bb.10:
Lloh101:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.97@PAGE
Lloh102:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.97@PAGEOFF]
Ltmp10:
	ldr	x0, [sp, #120]                  ; 8-byte Folded Reload
	str	x1, [sp, #96]                   ; 8-byte Folded Spill
	bl	_objc_msgSend
Ltmp11:
; %bb.11:
	cbz	x0, LBB18_13
; %bb.12:
Lloh103:
	adrp	x8, l_.str.89@PAGE
Lloh104:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_14
LBB18_13:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh105:
	adrp	x8, l_.str.90@PAGE
Lloh106:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_14:
Ltmp12:
	ldr	x9, [sp, #120]                  ; 8-byte Folded Reload
	stp	x8, x9, [sp]
Lloh107:
	adrp	x0, l__unnamed_cfstring_.100@PAGE
Lloh108:
	add	x0, x0, l__unnamed_cfstring_.100@PAGEOFF
	bl	_rl_log
Ltmp13:
; %bb.15:
Ltmp14:
Lloh109:
	adrp	x0, l__unnamed_cfstring_.103@PAGE
Lloh110:
	add	x0, x0, l__unnamed_cfstring_.103@PAGEOFF
	bl	_rl_NSClassFromString
Ltmp15:
; %bb.16:
Ltmp16:
	mov	x19, x0
Lloh111:
	adrp	x0, l__unnamed_cfstring_.106@PAGE
Lloh112:
	add	x0, x0, l__unnamed_cfstring_.106@PAGEOFF
	bl	_rl_NSClassFromString
Ltmp17:
; %bb.17:
	mov	x20, x0
	cbnz	x19, LBB18_27
; %bb.18:
	cbz	x20, LBB18_27
; %bb.19:
Ltmp18:
	mov	x0, x20
	bl	_rl_NSStringFromClass
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp19:
; %bb.20:
	mov	x21, x0
Lloh113:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.108@PAGE
Lloh114:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.108@PAGEOFF]
Ltmp20:
Lloh115:
	adrp	x2, l__unnamed_cfstring_.106@PAGE
Lloh116:
	add	x2, x2, l__unnamed_cfstring_.106@PAGEOFF
	bl	_objc_msgSend
Ltmp21:
; %bb.21:
	tbz	w0, #0, LBB18_26
; %bb.22:
Lloh117:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGE
Lloh118:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGEOFF]
Ltmp24:
	bl	_objc_opt_class
Ltmp25:
; %bb.23:
	cmp	x20, x0
	cset	w19, eq
Ltmp26:
	mov	x0, x21
	bl	_objc_release
Ltmp27:
; %bb.24:
	tbz	w19, #0, LBB18_27
; %bb.25:
Lloh119:
	adrp	x21, l_.str.89@PAGE
Lloh120:
	add	x21, x21, l_.str.89@PAGEOFF
	b	LBB18_28
LBB18_26:
Ltmp22:
	mov	x0, x21
	bl	_objc_release
Ltmp23:
LBB18_27:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh121:
	adrp	x21, l_.str.90@PAGE
Lloh122:
	add	x21, x21, l_.str.90@PAGEOFF
LBB18_28:
Ltmp28:
	mov	x0, x20
	bl	_rl_NSStringFromClass
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp29:
; %bb.29:
Ltmp30:
	mov	x19, x0
	stp	x21, x0, [sp]
Lloh123:
	adrp	x0, l__unnamed_cfstring_.112@PAGE
Lloh124:
	add	x0, x0, l__unnamed_cfstring_.112@PAGEOFF
	bl	_rl_log
Ltmp31:
; %bb.30:
Ltmp32:
	mov	x0, x19
	bl	_objc_release
Ltmp33:
; %bb.31:
Lloh125:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGE
Lloh126:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGEOFF]
Ltmp34:
	bl	_objc_alloc
Ltmp35:
; %bb.32:
Lloh127:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_@PAGE
Lloh128:
	ldr	x20, [x8, _OBJC_SELECTOR_REFERENCES_@PAGEOFF]
Ltmp36:
Lloh129:
	adrp	x8, lCPI18_0@PAGE
Lloh130:
	ldr	d8, [x8, lCPI18_0@PAGEOFF]
	mov	x8, #4635329916471083008        ; =0x4054000000000000
	fmov	d3, x8
	fmov	d0, #5.00000000
	fmov	d1, #6.00000000
	mov	x1, x20
	mov.16b	v2, v8
	bl	_objc_msgSend
Ltmp37:
; %bb.33:
	mov	x22, x0
Lloh131:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGE
Lloh132:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGEOFF]
Ltmp38:
	bl	_objc_opt_class
	mov	x1, x0
Ltmp39:
; %bb.34:
Ltmp40:
	mov	x0, x22
	bl	_objc_opt_isKindOfClass
Ltmp41:
; %bb.35:
	adrp	x27, _OBJC_SELECTOR_REFERENCES_.117@PAGE
	adrp	x19, _OBJC_SELECTOR_REFERENCES_.21@PAGE
	tbz	w0, #0, LBB18_51
; %bb.36:
Lloh133:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGE
Lloh134:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGEOFF]
Ltmp42:
	bl	_objc_opt_class
	mov	x1, x0
Ltmp43:
; %bb.37:
Ltmp44:
	mov	x0, x22
	bl	_objc_opt_isKindOfClass
Ltmp45:
; %bb.38:
Lloh135:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.115@PAGE
Lloh136:
	ldr	x21, [x8, _OBJC_SELECTOR_REFERENCES_.115@PAGEOFF]
	tbz	w0, #0, LBB18_52
; %bb.39:
Ltmp46:
	mov	x0, x22
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp47:
; %bb.40:
	mov	x23, x0
	ldr	x1, [x27, _OBJC_SELECTOR_REFERENCES_.117@PAGEOFF]
Ltmp48:
	str	x1, [sp, #104]                  ; 8-byte Folded Spill
	bl	_objc_msgSend
Ltmp49:
; %bb.41:
	cmp	x0, #1
	b.ne	LBB18_183
; %bb.42:
Ltmp52:
	mov	x0, x22
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp53:
; %bb.43:
	mov	x24, x0
Lloh137:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.119@PAGE
Lloh138:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.119@PAGEOFF]
Ltmp54:
	mov	x2, #0                          ; =0x0
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp55:
; %bb.44:
	mov	x25, x0
	ldr	x28, [x19, _OBJC_SELECTOR_REFERENCES_.21@PAGEOFF]
Ltmp56:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp57:
; %bb.45:
	cmp	x25, x0
	cset	w26, eq
Ltmp58:
	bl	_objc_release
Ltmp59:
; %bb.46:
Ltmp60:
	mov	x0, x25
	bl	_objc_release
Ltmp61:
; %bb.47:
Ltmp62:
	mov	x0, x24
	bl	_objc_release
Ltmp63:
; %bb.48:
Ltmp64:
	mov	x0, x23
	bl	_objc_release
Ltmp65:
; %bb.49:
	tbz	w26, #0, LBB18_52
; %bb.50:
Lloh139:
	adrp	x25, l_.str.89@PAGE
Lloh140:
	add	x25, x25, l_.str.89@PAGEOFF
	b	LBB18_53
LBB18_51:
Lloh141:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.115@PAGE
Lloh142:
	ldr	x21, [x8, _OBJC_SELECTOR_REFERENCES_.115@PAGEOFF]
LBB18_52:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
	ldr	x8, [x27, _OBJC_SELECTOR_REFERENCES_.117@PAGEOFF]
	str	x8, [sp, #104]                  ; 8-byte Folded Spill
	ldr	x28, [x19, _OBJC_SELECTOR_REFERENCES_.21@PAGEOFF]
Lloh143:
	adrp	x25, l_.str.90@PAGE
Lloh144:
	add	x25, x25, l_.str.90@PAGEOFF
LBB18_53:
Ltmp66:
	mov	x0, x22
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp67:
; %bb.54:
Ltmp68:
	mov	x21, x0
	ldr	x1, [sp, #104]                  ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp69:
; %bb.55:
Ltmp70:
	mov	x24, x0
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp71:
; %bb.56:
	mov	x23, x0
Lloh145:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.124@PAGE
Lloh146:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.124@PAGEOFF]
Ltmp72:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp73:
; %bb.57:
Ltmp74:
	mov	x19, x0
	stp	x24, x0, [sp, #8]
	str	x25, [sp]
Lloh147:
	adrp	x0, l__unnamed_cfstring_.122@PAGE
Lloh148:
	add	x0, x0, l__unnamed_cfstring_.122@PAGEOFF
	bl	_rl_log
Ltmp75:
; %bb.58:
Ltmp76:
	mov	x0, x19
	bl	_objc_release
Ltmp77:
; %bb.59:
Ltmp78:
	mov	x0, x23
	bl	_objc_release
Ltmp79:
; %bb.60:
Ltmp80:
	mov	x0, x21
	bl	_objc_release
Ltmp81:
; %bb.61:
Lloh149:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.126@PAGE
Lloh150:
	ldr	x23, [x8, _OBJC_SELECTOR_REFERENCES_.126@PAGEOFF]
Ltmp82:
	mov	x0, x22
	mov	x1, x23
	bl	_objc_msgSend
Ltmp83:
; %bb.62:
Ltmp84:
	mov	x8, #4635329916471083008        ; =0x4054000000000000
	fmov	d7, x8
	fmov	d4, #5.00000000
	fmov	d5, #6.00000000
	mov.16b	v6, v8
	bl	_CGRectEqualToRect
Ltmp85:
; %bb.63:
	cbz	w0, LBB18_73
; %bb.64:
Lloh151:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.127@PAGE
Lloh152:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.127@PAGEOFF]
Ltmp86:
	mov	x0, x22
	bl	_objc_msgSend
Ltmp87:
; %bb.65:
Ltmp88:
	mov.16b	v8, v0
	mov.16b	v9, v1
	mov.16b	v10, v2
	mov.16b	v11, v3
	mov	x0, x22
	mov	x1, x23
	bl	_objc_msgSend
Ltmp89:
; %bb.66:
Ltmp90:
	mov.16b	v4, v0
	mov.16b	v5, v1
	mov.16b	v6, v2
	mov.16b	v7, v3
	mov.16b	v0, v8
	mov.16b	v1, v9
	mov.16b	v2, v10
	mov.16b	v3, v11
	bl	_CGRectEqualToRect
Ltmp91:
; %bb.67:
	cbz	w0, LBB18_73
; %bb.68:
Lloh153:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.129@PAGE
Lloh154:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.129@PAGEOFF]
Ltmp92:
	mov	x0, x22
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp93:
; %bb.69:
	mov	x19, x0
Lloh155:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.131@PAGE
Lloh156:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.131@PAGEOFF]
Ltmp94:
	ldr	x2, [sp, #72]                   ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp95:
; %bb.70:
Ltmp96:
	mov	x21, x0
	mov	x0, x19
	bl	_objc_release
Ltmp97:
; %bb.71:
	tbz	w21, #0, LBB18_73
; %bb.72:
Lloh157:
	adrp	x8, l_.str.89@PAGE
Lloh158:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_74
LBB18_73:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh159:
	adrp	x8, l_.str.90@PAGE
Lloh160:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_74:
Ltmp98:
	str	x8, [sp]
Lloh161:
	adrp	x0, l__unnamed_cfstring_.134@PAGE
Lloh162:
	add	x0, x0, l__unnamed_cfstring_.134@PAGEOFF
	bl	_rl_log
Ltmp99:
; %bb.75:
Lloh163:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.136@PAGE
Lloh164:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.136@PAGEOFF]
Ltmp100:
	mov	x0, x22
	bl	_objc_msgSend
Ltmp101:
; %bb.76:
Lloh165:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.138@PAGE
Lloh166:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.138@PAGEOFF]
Ltmp102:
	mov	x0, x22
	bl	_objc_msgSend
Ltmp103:
; %bb.77:
Lloh167:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.15@PAGE
Lloh168:
	ldr	x21, [x8, _OBJC_SELECTOR_REFERENCES_.15@PAGEOFF]
Ltmp104:
	mov	x0, x22
	mov	x1, x21
	bl	_objc_msgSend
Ltmp105:
; %bb.78:
	cmp	w0, #1
	b.lt	LBB18_84
; %bb.79:
Ltmp106:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp107:
; %bb.80:
Ltmp108:
	mov	x19, x0
	mov	x1, x23
	bl	_objc_msgSend
Ltmp109:
; %bb.81:
Lloh169:
	adrp	x8, lCPI18_1@PAGE
Lloh170:
	ldr	d0, [x8, lCPI18_1@PAGEOFF]
	fcmp	d2, d0
	cset	w24, eq
Ltmp110:
	mov	x0, x19
	bl	_objc_release
Ltmp111:
; %bb.82:
	tbz	w24, #0, LBB18_84
; %bb.83:
Lloh171:
	adrp	x19, l_.str.89@PAGE
Lloh172:
	add	x19, x19, l_.str.89@PAGEOFF
	b	LBB18_85
LBB18_84:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh173:
	adrp	x19, l_.str.90@PAGE
Lloh174:
	add	x19, x19, l_.str.90@PAGEOFF
LBB18_85:
Ltmp112:
	mov	x0, x22
	mov	x1, x21
	bl	_objc_msgSend
Ltmp113:
; %bb.86:
Ltmp114:
	mov	x24, x0
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp115:
; %bb.87:
Ltmp116:
	mov	x21, x0
	mov	x1, x23
	bl	_objc_msgSend
Ltmp117:
; %bb.88:
Ltmp118:
	str	d2, [sp, #16]
	stp	x19, x24, [sp]
Lloh175:
	adrp	x0, l__unnamed_cfstring_.141@PAGE
Lloh176:
	add	x0, x0, l__unnamed_cfstring_.141@PAGEOFF
	bl	_rl_log
Ltmp119:
; %bb.89:
Ltmp120:
	mov	x0, x21
	bl	_objc_release
Ltmp121:
; %bb.90:
Lloh177:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.25@PAGE
Lloh178:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.25@PAGEOFF]
Ltmp122:
	fmov	d0, #3.00000000
	fmov	d1, #3.00000000
	mov	x0, x22
	mov	x1, x19
	mov	x2, #0                          ; =0x0
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	str	x0, [sp, #88]                   ; 8-byte Folded Spill
Ltmp123:
; %bb.91:
Ltmp124:
	mov	x8, #4633641066610819072        ; =0x404e000000000000
	fmov	d0, x8
	mov	x0, x22
	mov	x1, x19
	mov.16b	v1, v0
	mov	x2, #0                          ; =0x0
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	str	x0, [sp, #80]                   ; 8-byte Folded Spill
Ltmp125:
; %bb.92:
Ltmp126:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp127:
; %bb.93:
	ldp	x8, x9, [sp, #80]               ; 16-byte Folded Reload
	cmp	x9, x0
	ccmp	x8, #0, #0, eq
	cset	w19, eq
Ltmp128:
	bl	_objc_release
Ltmp129:
; %bb.94:
	tbz	w19, #0, LBB18_96
; %bb.95:
Lloh179:
	adrp	x8, l_.str.89@PAGE
Lloh180:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_97
LBB18_96:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh181:
	adrp	x8, l_.str.90@PAGE
Lloh182:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_97:
Ltmp130:
	str	x8, [sp]
Lloh183:
	adrp	x0, l__unnamed_cfstring_.144@PAGE
Lloh184:
	add	x0, x0, l__unnamed_cfstring_.144@PAGEOFF
	bl	_rl_log
Ltmp131:
; %bb.98:
Lloh185:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.145@PAGE
Lloh186:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.145@PAGEOFF]
Ltmp132:
	bl	_objc_alloc
Ltmp133:
; %bb.99:
Ltmp134:
	movi.2d	v0, #0000000000000000
	movi.2d	v1, #0000000000000000
	fmov	d2, #10.00000000
	fmov	d3, #10.00000000
	mov	x1, x20
	bl	_objc_msgSend
	str	x0, [sp, #112]                  ; 8-byte Folded Spill
Ltmp135:
; %bb.100:
Lloh187:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.146@PAGE
Lloh188:
	ldr	x3, [x8, _OBJC_SELECTOR_REFERENCES_.146@PAGEOFF]
Lloh189:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.148@PAGE
Lloh190:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.148@PAGEOFF]
Ltmp136:
	ldr	x0, [sp, #112]                  ; 8-byte Folded Reload
	mov	x2, x22
	mov	w4, #64                         ; =0x40
	bl	_objc_msgSend
Ltmp137:
; %bb.101:
Lloh191:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.150@PAGE
Lloh192:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.150@PAGEOFF]
Ltmp138:
	ldr	x0, [sp, #112]                  ; 8-byte Folded Reload
	mov	w2, #64                         ; =0x40
	bl	_objc_msgSend
Ltmp139:
; %bb.102:
Lloh193:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.27@PAGE
Lloh194:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.27@PAGEOFF]
Ltmp140:
	mov	x0, x22
	bl	_objc_msgSend
Ltmp141:
; %bb.103:
	cmp	w0, #1
	b.ne	LBB18_112
; %bb.104:
Lloh195:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGE
Lloh196:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGEOFF]
Lloh197:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.151@PAGE
Lloh198:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.151@PAGEOFF]
Ltmp142:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp143:
; %bb.105:
	mov	x21, x0
Lloh199:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.108@PAGE
Lloh200:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.108@PAGEOFF]
Ltmp144:
Lloh201:
	adrp	x2, l__unnamed_cfstring_.32@PAGE
Lloh202:
	add	x2, x2, l__unnamed_cfstring_.32@PAGEOFF
	bl	_objc_msgSend
Ltmp145:
; %bb.106:
	tbz	w0, #0, LBB18_111
; %bb.107:
Lloh203:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGE
Lloh204:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.113@PAGEOFF]
Lloh205:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.153@PAGE
Lloh206:
	ldr	x2, [x8, _OBJC_SELECTOR_REFERENCES_.153@PAGEOFF]
Lloh207:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.155@PAGE
Lloh208:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.155@PAGEOFF]
Ltmp148:
	bl	_objc_msgSend
Ltmp149:
; %bb.108:
Ltmp150:
	mov	x19, x0
	mov	x0, x21
	bl	_objc_release
Ltmp151:
; %bb.109:
	tbz	w19, #0, LBB18_112
; %bb.110:
Lloh209:
	adrp	x8, l_.str.89@PAGE
Lloh210:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_113
LBB18_111:
Ltmp146:
	mov	x0, x21
	bl	_objc_release
Ltmp147:
LBB18_112:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh211:
	adrp	x8, l_.str.90@PAGE
Lloh212:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_113:
Ltmp152:
	str	x8, [sp]
Lloh213:
	adrp	x0, l__unnamed_cfstring_.158@PAGE
Lloh214:
	add	x0, x0, l__unnamed_cfstring_.158@PAGEOFF
	bl	_rl_log
Ltmp153:
; %bb.114:
Ltmp154:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp155:
; %bb.115:
Ltmp156:
	mov	x21, x0
	bl	_rl_object_getClass
Ltmp157:
; %bb.116:
Ltmp158:
Lloh215:
	adrp	x1, l_.str.159@PAGE
Lloh216:
	add	x1, x1, l_.str.159@PAGEOFF
	bl	_rl_class_getInstanceVariable
Ltmp159:
; %bb.117:
Ltmp160:
	mov	x24, x0
	mov	x0, x21
	bl	_objc_release
Ltmp161:
; %bb.118:
	adrp	x26, _OBJC_SELECTOR_REFERENCES_.161@PAGE
	cbz	x24, LBB18_128
; %bb.119:
Ltmp162:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp163:
; %bb.120:
Ltmp164:
	mov	x19, x0
	mov	x0, x24
	bl	_rl_ivar_getOffset
Ltmp165:
; %bb.121:
	ldr	x0, [x19, x0]
	str	x0, [sp, #128]                  ; 8-byte Folded Spill
	bl	_objc_retain
Ltmp166:
	mov	x0, x19
	bl	_objc_release
Ltmp167:
; %bb.122:
	ldr	x8, [sp, #128]                  ; 8-byte Folded Reload
	cbz	x8, LBB18_128
; %bb.123:
Ltmp168:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp169:
; %bb.124:
	mov	x24, x0
	ldr	x21, [x26, _OBJC_SELECTOR_REFERENCES_.161@PAGEOFF]
Ltmp170:
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp171:
; %bb.125:
	mov	x25, x0
	ldr	x8, [sp, #128]                  ; 8-byte Folded Reload
	cmp	x8, x0
	b.eq	LBB18_176
; %bb.126:
Ltmp172:
	mov	x0, x25
	bl	_objc_release
Ltmp173:
; %bb.127:
Ltmp174:
	mov	x0, x24
	bl	_objc_release
Ltmp175:
	b	LBB18_129
LBB18_128:
	str	xzr, [sp, #128]                 ; 8-byte Folded Spill
LBB18_129:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
	ldr	x21, [x26, _OBJC_SELECTOR_REFERENCES_.161@PAGEOFF]
Lloh217:
	adrp	x19, l_.str.90@PAGE
Lloh218:
	add	x19, x19, l_.str.90@PAGEOFF
LBB18_130:
Ltmp186:
	ldr	x0, [sp, #128]                  ; 8-byte Folded Reload
	bl	_rl_object_getClassName
Ltmp187:
; %bb.131:
Ltmp188:
	stp	x19, x0, [sp]
Lloh219:
	adrp	x0, l__unnamed_cfstring_.165@PAGE
Lloh220:
	add	x0, x0, l__unnamed_cfstring_.165@PAGEOFF
	bl	_rl_log
Ltmp189:
; %bb.132:
	str	xzr, [sp, #144]
Ltmp190:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp191:
; %bb.133:
Ltmp192:
	mov	x24, x0
Lloh221:
	adrp	x1, l_.str.159@PAGE
Lloh222:
	add	x1, x1, l_.str.159@PAGEOFF
	add	x2, sp, #144
	mov	w3, #8                          ; =0x8
	mov	w4, #0                          ; =0x0
	bl	_rl_ivar_bytes
Ltmp193:
; %bb.134:
Ltmp194:
	mov	x25, x0
	mov	x0, x24
	bl	_objc_release
Ltmp195:
; %bb.135:
Ltmp196:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp197:
; %bb.136:
Ltmp198:
	mov	x19, x0
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp199:
; %bb.137:
Ltmp200:
	mov	x24, x0
	mov	x0, x19
	bl	_objc_release
Ltmp201:
; %bb.138:
	ldr	x8, [sp, #144]
	str	x8, [sp, #384]
Ltmp202:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp203:
; %bb.139:
Ltmp204:
	mov	x19, x0
Lloh223:
	adrp	x1, l_.str.159@PAGE
Lloh224:
	add	x1, x1, l_.str.159@PAGEOFF
	add	x2, sp, #384
	mov	w3, #8                          ; =0x8
	mov	w4, #1                          ; =0x1
	bl	_rl_ivar_bytes
Ltmp205:
; %bb.140:
Ltmp206:
	mov	x26, x0
	mov	x0, x19
	bl	_objc_release
Ltmp207:
; %bb.141:
Ltmp208:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp209:
; %bb.142:
Ltmp210:
	mov	x19, x0
Lloh225:
	adrp	x1, l_.str.166@PAGE
Lloh226:
	add	x1, x1, l_.str.166@PAGEOFF
	add	x2, sp, #384
	mov	w3, #8                          ; =0x8
	mov	w4, #0                          ; =0x0
	bl	_rl_ivar_bytes
Ltmp211:
; %bb.143:
Ltmp212:
	mov	x27, x0
	mov	x0, x19
	bl	_objc_release
Ltmp213:
; %bb.144:
	str	xzr, [sp, #376]
Ltmp214:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp215:
; %bb.145:
Ltmp216:
	mov	x19, x0
Lloh227:
	adrp	x1, l_.str.159@PAGE
Lloh228:
	add	x1, x1, l_.str.159@PAGEOFF
	add	x2, sp, #376
	mov	w3, #8                          ; =0x8
	mov	w4, #0                          ; =0x0
	bl	_rl_ivar_bytes
Ltmp217:
; %bb.146:
Ltmp218:
	mov	x0, x19
	bl	_objc_release
Ltmp219:
; %bb.147:
	cbnz	w25, LBB18_157
; %bb.148:
	cbnz	w26, LBB18_157
; %bb.149:
	cbz	w27, LBB18_157
; %bb.150:
	ldr	x8, [sp, #144]
	cbz	x8, LBB18_157
; %bb.151:
	ldr	x9, [sp, #376]
	cmp	x9, x8
	b.ne	LBB18_157
; %bb.152:
Ltmp220:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp221:
; %bb.153:
Ltmp222:
	mov	x25, x0
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp223:
; %bb.154:
	cmp	x0, x24
	cset	w19, eq
Ltmp224:
	bl	_objc_release
Ltmp225:
; %bb.155:
Ltmp226:
	mov	x0, x25
	bl	_objc_release
Ltmp227:
; %bb.156:
	tbnz	w19, #0, LBB18_175
LBB18_157:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh229:
	adrp	x8, l_.str.90@PAGE
Lloh230:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_158:
Ltmp228:
	str	x8, [sp]
Lloh231:
	adrp	x0, l__unnamed_cfstring_.169@PAGE
Lloh232:
	add	x0, x0, l__unnamed_cfstring_.169@PAGEOFF
	bl	_rl_log
Ltmp229:
; %bb.159:
Ltmp230:
Lloh233:
	adrp	x0, l_.str.170@PAGE
Lloh234:
	add	x0, x0, l_.str.170@PAGEOFF
	bl	_rl_getClass
Ltmp231:
; %bb.160:
Ltmp232:
Lloh235:
	adrp	x1, l_.str.171@PAGE
Lloh236:
	add	x1, x1, l_.str.171@PAGEOFF
	mov	x2, #0                          ; =0x0
	bl	_rl_objc_allocateClassPair
Ltmp233:
; %bb.161:
	mov	x21, x0
	cbz	x0, LBB18_163
; %bb.162:
Ltmp234:
	mov	x0, x21
	bl	_rl_objc_registerClassPair
Ltmp235:
LBB18_163:
	cmp	x21, #0
	cset	w19, ne
Ltmp236:
Lloh237:
	adrp	x0, l_.str.170@PAGE
Lloh238:
	add	x0, x0, l_.str.170@PAGEOFF
	bl	_rl_getClass
Ltmp237:
; %bb.164:
Ltmp238:
Lloh239:
	adrp	x1, l_.str.171@PAGE
Lloh240:
	add	x1, x1, l_.str.171@PAGEOFF
	mov	x2, #0                          ; =0x0
	bl	_rl_objc_allocateClassPair
Ltmp239:
; %bb.165:
Ltmp240:
	mov	x25, x0
	mov	x0, x21
	bl	_objc_alloc
Ltmp241:
; %bb.166:
Ltmp242:
	fmov	d0, #1.00000000
	fmov	d1, #2.00000000
	fmov	d2, #3.00000000
	fmov	d3, #4.00000000
	mov	x1, x20
	bl	_objc_msgSend
Ltmp243:
; %bb.167:
	mov	x20, x0
	cmp	x25, x21
	csel	w8, wzr, w19, ne
	cmp	w8, #1
	b.ne	LBB18_173
; %bb.168:
Ltmp244:
Lloh241:
	adrp	x0, l_.str.170@PAGE
Lloh242:
	add	x0, x0, l_.str.170@PAGEOFF
	bl	_rl_getClass
	mov	x1, x0
Ltmp245:
; %bb.169:
Ltmp246:
	mov	x0, x20
	bl	_objc_opt_isKindOfClass
Ltmp247:
; %bb.170:
	tbz	w0, #0, LBB18_173
; %bb.171:
Ltmp248:
	mov	x0, x20
	bl	_rl_object_getClassName
Ltmp249:
; %bb.172:
Lloh243:
	adrp	x1, l_.str.171@PAGE
Lloh244:
	add	x1, x1, l_.str.171@PAGEOFF
	bl	_strcmp
	cbz	w0, LBB18_184
LBB18_173:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh245:
	adrp	x19, l_.str.90@PAGE
Lloh246:
	add	x19, x19, l_.str.90@PAGEOFF
	cbz	x20, LBB18_187
LBB18_174:
Ltmp252:
	mov	x0, x20
	bl	_rl_object_getClassName
Ltmp253:
	b	LBB18_188
LBB18_175:
Lloh247:
	adrp	x8, l_.str.89@PAGE
Lloh248:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_158
LBB18_176:
Ltmp176:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp177:
; %bb.177:
Ltmp178:
	mov	x19, x0
	bl	_rl_object_getClassName
Ltmp179:
; %bb.178:
Lloh249:
	adrp	x1, l_.str.162@PAGE
Lloh250:
	add	x1, x1, l_.str.162@PAGEOFF
	bl	_strcmp
	cmp	w0, #0
	cset	w27, eq
Ltmp180:
	mov	x0, x19
	bl	_objc_release
Ltmp181:
; %bb.179:
Ltmp182:
	mov	x0, x25
	bl	_objc_release
Ltmp183:
; %bb.180:
Ltmp184:
	mov	x0, x24
	bl	_objc_release
Ltmp185:
; %bb.181:
	tbz	w27, #0, LBB18_129
; %bb.182:
Lloh251:
	adrp	x19, l_.str.89@PAGE
Lloh252:
	add	x19, x19, l_.str.89@PAGEOFF
	b	LBB18_130
LBB18_183:
Ltmp50:
	mov	x0, x23
	bl	_objc_release
Ltmp51:
	b	LBB18_52
LBB18_184:
Ltmp250:
	mov	x0, x20
	mov	x1, x23
	bl	_objc_msgSend
Ltmp251:
; %bb.185:
	fmov	d0, #3.00000000
	fcmp	d2, d0
	b.ne	LBB18_173
; %bb.186:
Lloh253:
	adrp	x19, l_.str.89@PAGE
Lloh254:
	add	x19, x19, l_.str.89@PAGEOFF
	cbnz	x20, LBB18_174
LBB18_187:
Lloh255:
	adrp	x0, l_.str.175@PAGE
Lloh256:
	add	x0, x0, l_.str.175@PAGEOFF
LBB18_188:
Ltmp254:
	stp	x19, x0, [sp]
Lloh257:
	adrp	x0, l__unnamed_cfstring_.174@PAGE
Lloh258:
	add	x0, x0, l__unnamed_cfstring_.174@PAGEOFF
	bl	_rl_log
Ltmp255:
; %bb.189:
Ltmp256:
Lloh259:
	adrp	x0, l_.str.170@PAGE
Lloh260:
	add	x0, x0, l_.str.170@PAGEOFF
	bl	_rl_getClass
Ltmp257:
; %bb.190:
Lloh261:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.23@PAGE
Lloh262:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.23@PAGEOFF]
Ltmp258:
	bl	_rl_class_getInstanceMethod
Ltmp259:
; %bb.191:
	mov	x23, x0
	cbz	x0, LBB18_202
; %bb.192:
Ltmp260:
	mov	x0, x23
	mov	w1, #2                          ; =0x2
	bl	_rl_method_copyArgumentType
Ltmp261:
; %bb.193:
	mov	x21, x0
	cbz	x0, LBB18_201
; %bb.194:
Lloh263:
	adrp	x1, l_.str.176@PAGE
Lloh264:
	add	x1, x1, l_.str.176@PAGEOFF
	mov	x0, x21
	mov	w2, #8                          ; =0x8
	bl	_strncmp
	cbnz	w0, LBB18_200
; %bb.195:
Ltmp262:
	mov	x0, x23
	bl	_rl_method_getNumberOfArguments
Ltmp263:
; %bb.196:
	cmp	w0, #3
	b.ne	LBB18_200
; %bb.197:
Ltmp264:
Lloh265:
	adrp	x0, l_.str.170@PAGE
Lloh266:
	add	x0, x0, l_.str.170@PAGEOFF
	bl	_rl_getClass
Ltmp265:
; %bb.198:
Lloh267:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.178@PAGE
Lloh268:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.178@PAGEOFF]
Ltmp266:
	bl	_rl_class_getInstanceMethod
Ltmp267:
; %bb.199:
	cbz	x0, LBB18_411
LBB18_200:
	mov	x23, x21
	b	LBB18_203
LBB18_201:
	mov	x23, #0                         ; =0x0
LBB18_202:
Lloh269:
	adrp	x21, l_.str.182@PAGE
Lloh270:
	add	x21, x21, l_.str.182@PAGEOFF
LBB18_203:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh271:
	adrp	x8, l_.str.90@PAGE
Lloh272:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_204:
Ltmp268:
	stp	x8, x21, [sp]
Lloh273:
	adrp	x0, l__unnamed_cfstring_.181@PAGE
Lloh274:
	add	x0, x0, l__unnamed_cfstring_.181@PAGEOFF
	bl	_rl_log
Ltmp269:
; %bb.205:
	add	x19, sp, #432
	mov	x0, x23
	bl	_free
	mov	w8, #1                          ; =0x1
	strb	w8, [sp, #375]
	strb	wzr, [sp, #374]
	movi.2d	v0, #0000000000000000
	stp	q0, q0, [x19, #96]
	stp	q0, q0, [x19, #64]
	stp	q0, q0, [x19, #32]
	stp	q0, q0, [x19]
Lloh275:
	adrp	x8, lCPI18_2@PAGE
Lloh276:
	ldr	q0, [x8, lCPI18_2@PAGEOFF]
Lloh277:
	adrp	x8, lCPI18_3@PAGE
Lloh278:
	ldr	q1, [x8, lCPI18_3@PAGEOFF]
	stp	q0, q1, [x19, #128]
Lloh279:
	adrp	x8, lCPI18_4@PAGE
Lloh280:
	ldr	q0, [x8, lCPI18_4@PAGEOFF]
Lloh281:
	adrp	x8, lCPI18_5@PAGE
Lloh282:
	ldr	q1, [x8, lCPI18_5@PAGEOFF]
	stp	q0, q1, [x19, #160]
Lloh283:
	adrp	x8, lCPI18_6@PAGE
Lloh284:
	ldr	q0, [x8, lCPI18_6@PAGEOFF]
Lloh285:
	adrp	x8, lCPI18_7@PAGE
Lloh286:
	ldr	q1, [x8, lCPI18_7@PAGEOFF]
	stp	q0, q1, [x19, #192]
Lloh287:
	adrp	x8, lCPI18_8@PAGE
Lloh288:
	ldr	q0, [x8, lCPI18_8@PAGEOFF]
Lloh289:
	adrp	x8, lCPI18_9@PAGE
Lloh290:
	ldr	q1, [x8, lCPI18_9@PAGEOFF]
	stp	q0, q1, [x19, #224]
Ltmp270:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp271:
; %bb.206:
	mov	x23, x0
	adrp	x25, _OBJC_CLASSLIST_REFERENCES_$_.184@PAGE
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.184@PAGEOFF]
Lloh291:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.187@PAGE
Lloh292:
	ldr	x21, [x8, _OBJC_SELECTOR_REFERENCES_.187@PAGEOFF]
Ltmp272:
Lloh293:
	adrp	x3, l_.str.185@PAGE
Lloh294:
	add	x3, x3, l_.str.185@PAGEOFF
	add	x2, sp, #375
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp273:
; %bb.207:
Ltmp274:
	mov	x19, x0
Lloh295:
	adrp	x1, l_.str.183@PAGE
Lloh296:
	add	x1, x1, l_.str.183@PAGEOFF
	mov	x0, x23
	mov	x2, x19
	mov	w3, #1                          ; =0x1
	bl	_rl_objc_setAssociatedObject
Ltmp275:
; %bb.208:
Ltmp276:
	mov	x0, x19
	bl	_objc_release
Ltmp277:
; %bb.209:
Ltmp278:
	mov	x0, x23
	bl	_objc_release
Ltmp279:
; %bb.210:
Ltmp280:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp281:
; %bb.211:
	mov	x23, x0
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.184@PAGEOFF]
Ltmp282:
Lloh297:
	adrp	x3, l_.str.189@PAGE
Lloh298:
	add	x3, x3, l_.str.189@PAGEOFF
	add	x2, sp, #560
	mov	x1, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp283:
; %bb.212:
Ltmp284:
	mov	x19, x0
Lloh299:
	adrp	x1, l_.str.188@PAGE
Lloh300:
	add	x1, x1, l_.str.188@PAGEOFF
	mov	x0, x23
	mov	x2, x19
	mov	w3, #1                          ; =0x1
	bl	_rl_objc_setAssociatedObject
Ltmp285:
; %bb.213:
Ltmp286:
	mov	x0, x19
	bl	_objc_release
Ltmp287:
; %bb.214:
Ltmp288:
	mov	x0, x23
	bl	_objc_release
Ltmp289:
; %bb.215:
Ltmp290:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp291:
; %bb.216:
Ltmp292:
	mov	x19, x0
Lloh301:
	adrp	x1, l_.str.183@PAGE
Lloh302:
	add	x1, x1, l_.str.183@PAGEOFF
	bl	_rl_objc_getAssociatedObject
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp293:
; %bb.217:
Ltmp294:
	mov	x21, x0
	mov	x0, x19
	bl	_objc_release
Ltmp295:
; %bb.218:
Ltmp296:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp297:
; %bb.219:
Ltmp298:
	mov	x19, x0
Lloh303:
	adrp	x1, l_.str.188@PAGE
Lloh304:
	add	x1, x1, l_.str.188@PAGEOFF
	bl	_rl_objc_getAssociatedObject
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp299:
; %bb.220:
Ltmp300:
	mov	x23, x0
	mov	x0, x19
	bl	_objc_release
Ltmp301:
; %bb.221:
Lloh305:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.191@PAGE
Lloh306:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.191@PAGEOFF]
Ltmp302:
	add	x2, sp, #374
	mov	x0, x21
	mov	x1, x19
	bl	_objc_msgSend
Ltmp303:
; %bb.222:
Ltmp304:
	add	x2, sp, #432
	mov	x0, x23
	mov	x1, x19
	bl	_objc_msgSend
Ltmp305:
; %bb.223:
	ldrb	w8, [sp, #374]
	cmp	w8, #1
	b.ne	LBB18_232
; %bb.224:
	add	x0, sp, #560
	add	x1, sp, #432
	mov	w2, #128                        ; =0x80
	bl	_memcmp
	cbnz	w0, LBB18_232
; %bb.225:
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.184@PAGEOFF]
Ltmp306:
	bl	_objc_opt_class
	mov	x1, x0
Ltmp307:
; %bb.226:
Ltmp308:
	mov	x0, x21
	bl	_objc_opt_isKindOfClass
Ltmp309:
; %bb.227:
	tbz	w0, #0, LBB18_232
; %bb.228:
Ltmp310:
	mov	x0, x21
	bl	_objc_retainAutorelease
Ltmp311:
; %bb.229:
Lloh307:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.193@PAGE
Lloh308:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.193@PAGEOFF]
Ltmp312:
	mov	x0, x21
	bl	_objc_msgSend
Ltmp313:
; %bb.230:
	ldrb	w8, [x0]
	cmp	w8, #66
	b.ne	LBB18_232
; %bb.231:
	ldrb	w8, [x0, #1]
	cbz	w8, LBB18_412
LBB18_232:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh309:
	adrp	x19, l_.str.90@PAGE
Lloh310:
	add	x19, x19, l_.str.90@PAGEOFF
LBB18_233:
	ldrb	w25, [sp, #374]
	add	x0, sp, #560
	add	x1, sp, #432
	mov	w2, #128                        ; =0x80
	bl	_memcmp
Lloh311:
	adrp	x8, l_.str.197@PAGE
Lloh312:
	add	x8, x8, l_.str.197@PAGEOFF
Lloh313:
	adrp	x9, l_.str.198@PAGE
Lloh314:
	add	x9, x9, l_.str.198@PAGEOFF
	cmp	w0, #0
	csel	x8, x9, x8, eq
Ltmp314:
	stp	x25, x8, [sp, #8]
	str	x19, [sp]
Lloh315:
	adrp	x0, l__unnamed_cfstring_.196@PAGE
Lloh316:
	add	x0, x0, l__unnamed_cfstring_.196@PAGEOFF
	bl	_rl_log
Ltmp315:
; %bb.234:
Lloh317:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.199@PAGE
Lloh318:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.199@PAGEOFF]
Lloh319:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.204@PAGE
Lloh320:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.204@PAGEOFF]
Ltmp316:
Lloh321:
	adrp	x2, l__unnamed_cfstring_.202@PAGE
Lloh322:
	add	x2, x2, l__unnamed_cfstring_.202@PAGEOFF
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp317:
; %bb.235:
Ltmp318:
	mov	x19, x0
	bl	_rl_UIImagePNGRepresentation
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp319:
; %bb.236:
Ltmp320:
	mov	x25, x0
	mov	x0, x19
	bl	_objc_release
Ltmp321:
; %bb.237:
Ltmp322:
	mov	x0, x25
	bl	_objc_retainAutorelease
Ltmp323:
; %bb.238:
Lloh323:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.206@PAGE
Lloh324:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.206@PAGEOFF]
Ltmp324:
	mov	x0, x25
	bl	_objc_msgSend
Ltmp325:
; %bb.239:
Ltmp326:
	mov	x26, x0
	mov	x0, x25
	ldr	x1, [sp, #96]                   ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp327:
; %bb.240:
	cmp	x0, #101
	b.lo	LBB18_245
; %bb.241:
	ldrb	w8, [x26, #1]
	cmp	w8, #80
	b.ne	LBB18_245
; %bb.242:
	ldrb	w8, [x26, #2]
	cmp	w8, #78
	b.ne	LBB18_245
; %bb.243:
	ldrb	w8, [x26, #3]
	cmp	w8, #71
	b.ne	LBB18_245
; %bb.244:
Lloh325:
	adrp	x19, l_.str.89@PAGE
Lloh326:
	add	x19, x19, l_.str.89@PAGEOFF
	b	LBB18_246
LBB18_245:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh327:
	adrp	x19, l_.str.90@PAGE
Lloh328:
	add	x19, x19, l_.str.90@PAGEOFF
LBB18_246:
Ltmp328:
	mov	x0, x25
	ldr	x1, [sp, #96]                   ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp329:
; %bb.247:
Ltmp330:
	stp	x19, x0, [sp]
Lloh329:
	adrp	x0, l__unnamed_cfstring_.209@PAGE
Lloh330:
	add	x0, x0, l__unnamed_cfstring_.209@PAGEOFF
	bl	_rl_log
Ltmp331:
; %bb.248:
Ltmp332:
	mov	x0, x25
	bl	_objc_release
Ltmp333:
; %bb.249:
Ltmp334:
	mov	x0, x23
	bl	_objc_release
Ltmp335:
; %bb.250:
Ltmp336:
	mov	x0, x21
	bl	_objc_release
Ltmp337:
; %bb.251:
Ltmp338:
	mov	x0, x20
	bl	_objc_release
Ltmp339:
; %bb.252:
Ltmp340:
	mov	x0, x24
	bl	_objc_release
Ltmp341:
; %bb.253:
Ltmp342:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp343:
; %bb.254:
Ltmp344:
	mov	x19, x0
Lloh331:
	adrp	x1, l_.str.210@PAGE
Lloh332:
	add	x1, x1, l_.str.210@PAGEOFF
Lloh333:
	adrp	x2, l__unnamed_cfstring_.213@PAGE
Lloh334:
	add	x2, x2, l__unnamed_cfstring_.213@PAGEOFF
	mov	w3, #769                        ; =0x301
	bl	_rl_objc_setAssociatedObject
Ltmp345:
; %bb.255:
Ltmp346:
	mov	x0, x19
	bl	_objc_release
Ltmp347:
; %bb.256:
Ltmp348:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp349:
; %bb.257:
Ltmp350:
	mov	x19, x0
Lloh335:
	adrp	x1, l_.str.210@PAGE
Lloh336:
	add	x1, x1, l_.str.210@PAGEOFF
	bl	_rl_objc_getAssociatedObject
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp351:
; %bb.258:
	mov	x21, x0
Lloh337:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.131@PAGE
Lloh338:
	ldr	x24, [x8, _OBJC_SELECTOR_REFERENCES_.131@PAGEOFF]
Ltmp352:
Lloh339:
	adrp	x2, l__unnamed_cfstring_.213@PAGE
Lloh340:
	add	x2, x2, l__unnamed_cfstring_.213@PAGEOFF
	mov	x1, x24
	bl	_objc_msgSend
Ltmp353:
; %bb.259:
Ltmp354:
	mov	x20, x0
	mov	x0, x21
	bl	_objc_release
Ltmp355:
; %bb.260:
Ltmp356:
	mov	x0, x19
	bl	_objc_release
Ltmp357:
; %bb.261:
	tbz	w20, #0, LBB18_263
; %bb.262:
Lloh341:
	adrp	x8, l_.str.89@PAGE
Lloh342:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_264
LBB18_263:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh343:
	adrp	x8, l_.str.90@PAGE
Lloh344:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_264:
Ltmp358:
	str	x8, [sp]
Lloh345:
	adrp	x0, l__unnamed_cfstring_.216@PAGE
Lloh346:
	add	x0, x0, l__unnamed_cfstring_.216@PAGEOFF
	bl	_rl_log
Ltmp359:
; %bb.265:
	add	x21, sp, #560
	str	xzr, [sp, #560]
	str	x21, [sp, #568]
Lloh347:
	adrp	x8, lCPI18_10@PAGE
Lloh348:
	ldr	d0, [x8, lCPI18_10@PAGEOFF]
	str	d0, [sp, #576]
	str	wzr, [sp, #584]
	add	x20, sp, #432
	stp	xzr, x20, [sp, #432]
	str	d0, [sp, #448]
	mov	w8, #-1                         ; =0xffffffff
	str	w8, [sp, #456]
	adrp	x25, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGE
	ldr	x19, [x25, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGEOFF]
	add	x8, sp, #320
	adrp	x16, __NSConcreteStackBlock@GOTPAGE
	ldr	x16, [x16, __NSConcreteStackBlock@GOTPAGEOFF]
	mov	x17, x8
	movk	x17, #27361, lsl #48
	pacda	x16, x17
	str	x16, [sp, #320]
Lloh349:
	adrp	x9, lCPI18_11@PAGE
Lloh350:
	ldr	d8, [x9, lCPI18_11@PAGEOFF]
	str	d8, [sp, #328]
	add	x8, x8, #16
	adrp	x16, ___st_run_block_invoke@PAGE
	add	x16, x16, ___st_run_block_invoke@PAGEOFF
	pacia	x16, x8
Lloh351:
	adrp	x23, "___block_descriptor_48_e8_32s40r_e5_v8?0l"@PAGE
Lloh352:
	add	x23, x23, "___block_descriptor_48_e8_32s40r_e5_v8?0l"@PAGEOFF
	stp	x16, x23, [sp, #336]
	mov	x0, x22
	bl	_objc_retain
	stp	x22, x21, [sp, #352]
Lloh353:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.219@PAGE
Lloh354:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.219@PAGEOFF]
Ltmp360:
	add	x2, sp, #320
	mov	x0, x19
	bl	_objc_msgSend
Ltmp361:
; %bb.266:
	ldr	x19, [x25, _OBJC_CLASSLIST_REFERENCES_$_.109@PAGEOFF]
	add	x8, sp, #272
	adrp	x16, __NSConcreteStackBlock@GOTPAGE
	ldr	x16, [x16, __NSConcreteStackBlock@GOTPAGEOFF]
	mov	x17, x8
	movk	x17, #27361, lsl #48
	pacda	x16, x17
	str	x16, [sp, #272]
	str	d8, [sp, #280]
	add	x8, x8, #16
	adrp	x16, ___st_run_block_invoke.220@PAGE
	add	x16, x16, ___st_run_block_invoke.220@PAGEOFF
	pacia	x16, x8
	stp	x16, x23, [sp, #288]
	mov	x0, x22
	bl	_objc_retain
	stp	x22, x21, [sp, #304]
	add	x8, sp, #232
	adrp	x16, __NSConcreteStackBlock@GOTPAGE
	ldr	x16, [x16, __NSConcreteStackBlock@GOTPAGEOFF]
	mov	x17, x8
	movk	x17, #27361, lsl #48
	pacda	x16, x17
	str	x16, [sp, #232]
	str	d8, [sp, #240]
	add	x8, x8, #16
	adrp	x16, ___st_run_block_invoke_2@PAGE
	add	x16, x16, ___st_run_block_invoke_2@PAGEOFF
	pacia	x16, x8
Lloh355:
	adrp	x8, "___block_descriptor_40_e8_32r_e8_v12?0B8l"@PAGE
Lloh356:
	add	x8, x8, "___block_descriptor_40_e8_32r_e8_v12?0B8l"@PAGEOFF
	stp	x16, x8, [sp, #248]
	str	x20, [sp, #264]
Lloh357:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.223@PAGE
Lloh358:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.223@PAGEOFF]
Ltmp362:
	movi.2d	v0, #0000000000000000
	movi.2d	v1, #0000000000000000
	add	x3, sp, #272
	add	x4, sp, #232
	mov	x0, x19
	mov	x2, #0                          ; =0x0
	bl	_objc_msgSend
Ltmp363:
; %bb.267:
	mov	w19, #40                        ; =0x28
LBB18_268:                              ; =>This Inner Loop Header: Depth=1
	ldr	x8, [sp, #440]
	ldr	w8, [x8, #24]
	tbz	w8, #31, LBB18_271
; %bb.269:                              ;   in Loop: Header=BB18_268 Depth=1
Ltmp365:
	mov	w0, #50000                      ; =0xc350
	bl	_usleep
Ltmp366:
; %bb.270:                              ;   in Loop: Header=BB18_268 Depth=1
	subs	w19, w19, #1
	b.ne	LBB18_268
LBB18_271:
	ldr	x8, [sp, #568]
	ldr	w8, [x8, #24]
	cmp	w8, #2
	b.ne	LBB18_276
; %bb.272:
	ldr	x8, [sp, #440]
	ldr	w8, [x8, #24]
Lloh359:
	adrp	x9, _OBJC_SELECTOR_REFERENCES_.225@PAGE
Lloh360:
	ldr	x19, [x9, _OBJC_SELECTOR_REFERENCES_.225@PAGEOFF]
	tbnz	w8, #31, LBB18_277
; %bb.273:
Ltmp368:
	mov	x0, x22
	mov	x1, x19
	bl	_objc_msgSend
Ltmp369:
; %bb.274:
	fmov	d1, #0.25000000
	fcmp	d0, d1
	b.ne	LBB18_277
; %bb.275:
Lloh361:
	adrp	x20, l_.str.89@PAGE
Lloh362:
	add	x20, x20, l_.str.89@PAGEOFF
	b	LBB18_278
LBB18_276:
Lloh363:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.225@PAGE
Lloh364:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.225@PAGEOFF]
LBB18_277:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh365:
	adrp	x20, l_.str.90@PAGE
Lloh366:
	add	x20, x20, l_.str.90@PAGEOFF
LBB18_278:
Ltmp370:
	mov	x0, x22
	mov	x1, x19
	bl	_objc_msgSend
Ltmp371:
; %bb.279:
	ldr	x8, [sp, #440]
	ldr	w8, [x8, #24]
Ltmp372:
	str	x8, [sp, #16]
	str	d0, [sp, #8]
	str	x20, [sp]
Lloh367:
	adrp	x0, l__unnamed_cfstring_.228@PAGE
Lloh368:
	add	x0, x0, l__unnamed_cfstring_.228@PAGEOFF
	bl	_rl_log
Ltmp373:
; %bb.280:
	adrp	x21, _OBJC_CLASSLIST_REFERENCES_$_.229@PAGE
	ldr	x20, [x21, _OBJC_CLASSLIST_REFERENCES_$_.229@PAGEOFF]
Ltmp375:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp376:
; %bb.281:
	mov	x19, x0
Lloh369:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.231@PAGE
Lloh370:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.231@PAGEOFF]
Ltmp377:
	fmov	d0, #1.00000000
	fmov	d1, #12.00000000
	mov	x0, x20
	mov	x2, x19
	mov	w3, #7                          ; =0x7
	mov	x4, #0                          ; =0x0
	mov	x5, #0                          ; =0x0
	mov	x6, #0                          ; =0x0
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp378:
; %bb.282:
	mov	x20, x0
	str	x0, [sp, #424]
Lloh371:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.232@PAGE
Lloh372:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.232@PAGEOFF]
Lloh373:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.234@PAGE
Lloh374:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.234@PAGEOFF]
Ltmp379:
	add	x2, sp, #424
	mov	w3, #1                          ; =0x1
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	str	x0, [sp, #96]                   ; 8-byte Folded Spill
Ltmp380:
; %bb.283:
Ltmp381:
	mov	x0, x20
	bl	_objc_release
Ltmp382:
; %bb.284:
Ltmp383:
	mov	x0, x19
	bl	_objc_release
Ltmp384:
; %bb.285:
	ldr	x0, [x21, _OBJC_CLASSLIST_REFERENCES_$_.229@PAGEOFF]
Lloh375:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.236@PAGE
Lloh376:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.236@PAGEOFF]
Ltmp385:
	ldr	x2, [sp, #96]                   ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp386:
; %bb.286:
Ltmp388:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp389:
; %bb.287:
	mov	x19, x0
Lloh377:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.238@PAGE
Lloh378:
	ldr	x23, [x8, _OBJC_SELECTOR_REFERENCES_.238@PAGEOFF]
Ltmp390:
	mov	x1, x23
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp391:
; %bb.288:
Ltmp392:
	mov	x20, x0
	ldr	x1, [sp, #104]                  ; 8-byte Folded Reload
	bl	_objc_msgSend
Ltmp393:
; %bb.289:
	cmp	x0, #1
	b.ne	LBB18_301
; %bb.290:
Ltmp398:
	mov	x0, x22
	mov	x1, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp399:
; %bb.291:
Ltmp400:
	mov	x21, x0
	mov	x1, x23
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp401:
; %bb.292:
	mov	x23, x0
Lloh379:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.119@PAGE
Lloh380:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.119@PAGEOFF]
Ltmp402:
	mov	x2, #0                          ; =0x0
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp403:
; %bb.293:
	mov	x25, x0
Lloh381:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.240@PAGE
Lloh382:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.240@PAGEOFF]
Ltmp404:
	bl	_objc_msgSend
Ltmp405:
; %bb.294:
	fmov	d1, #12.00000000
	fcmp	d0, d1
	cset	w26, eq
Ltmp406:
	mov	x0, x25
	bl	_objc_release
Ltmp407:
; %bb.295:
Ltmp408:
	mov	x0, x23
	bl	_objc_release
Ltmp409:
; %bb.296:
Ltmp410:
	mov	x0, x21
	bl	_objc_release
Ltmp411:
; %bb.297:
Ltmp412:
	mov	x0, x20
	bl	_objc_release
Ltmp413:
; %bb.298:
Ltmp414:
	mov	x0, x19
	bl	_objc_release
Ltmp415:
; %bb.299:
	tbz	w26, #0, LBB18_303
; %bb.300:
Lloh383:
	adrp	x8, l_.str.89@PAGE
Lloh384:
	add	x8, x8, l_.str.89@PAGEOFF
	b	LBB18_304
LBB18_301:
Ltmp394:
	mov	x0, x20
	bl	_objc_release
Ltmp395:
; %bb.302:
Ltmp396:
	mov	x0, x19
	bl	_objc_release
Ltmp397:
LBB18_303:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh385:
	adrp	x8, l_.str.90@PAGE
Lloh386:
	add	x8, x8, l_.str.90@PAGEOFF
LBB18_304:
Ltmp416:
	str	x8, [sp]
Lloh387:
	adrp	x0, l__unnamed_cfstring_.243@PAGE
Lloh388:
	add	x0, x0, l__unnamed_cfstring_.243@PAGEOFF
	bl	_rl_log
Ltmp417:
; %bb.305:
Lloh389:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.244@PAGE
Lloh390:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.244@PAGEOFF]
Ltmp419:
	bl	_objc_opt_new
Ltmp420:
; %bb.306:
	mov	x20, x0
Lloh391:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.245@PAGE
Lloh392:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.245@PAGEOFF]
Lloh393:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.247@PAGE
Lloh394:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.247@PAGEOFF]
Ltmp422:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp423:
; %bb.307:
	mov	x19, x0
Lloh395:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.248@PAGE
Lloh396:
	ldr	x3, [x8, _OBJC_SELECTOR_REFERENCES_.248@PAGEOFF]
Lloh397:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.253@PAGE
Lloh398:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.253@PAGEOFF]
Ltmp424:
Lloh399:
	adrp	x4, l__unnamed_cfstring_.251@PAGE
Lloh400:
	add	x4, x4, l__unnamed_cfstring_.251@PAGEOFF
	mov	x2, x20
	mov	x5, #0                          ; =0x0
	bl	_objc_msgSend
Ltmp425:
; %bb.308:
Lloh401:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.261@PAGE
Lloh402:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.261@PAGEOFF]
Ltmp426:
Lloh403:
	adrp	x2, l__unnamed_cfstring_.251@PAGE
Lloh404:
	add	x2, x2, l__unnamed_cfstring_.251@PAGEOFF
Lloh405:
	adrp	x4, l__unnamed_nsdictionary_@PAGE
Lloh406:
	add	x4, x4, l__unnamed_nsdictionary_@PAGEOFF
	mov	x0, x19
	mov	x3, #0                          ; =0x0
	bl	_objc_msgSend
Ltmp427:
; %bb.309:
Lloh407:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.263@PAGE
Lloh408:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.263@PAGEOFF]
Ltmp428:
	mov	x0, x19
	mov	x2, x20
	bl	_objc_msgSend
Ltmp429:
; %bb.310:
	str	x19, [sp, #56]                  ; 8-byte Folded Spill
Lloh409:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.264@PAGE
Lloh410:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.264@PAGEOFF]
Ltmp431:
	mov	x0, x20
	mov	x1, x19
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp432:
; %bb.311:
Ltmp433:
	mov	x21, x0
Lloh411:
	adrp	x2, l__unnamed_nsarray_.267@PAGE
Lloh412:
	add	x2, x2, l__unnamed_nsarray_.267@PAGEOFF
	mov	x1, x24
	bl	_objc_msgSend
Ltmp434:
; %bb.312:
Ltmp435:
	mov	x23, x0
	mov	x0, x21
	bl	_objc_release
Ltmp436:
; %bb.313:
Lloh413:
	adrp	x24, l_.str.89@PAGE
Lloh414:
	add	x24, x24, l_.str.89@PAGEOFF
	tbnz	w23, #0, LBB18_315
; %bb.314:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh415:
	adrp	x24, l_.str.90@PAGE
Lloh416:
	add	x24, x24, l_.str.90@PAGEOFF
LBB18_315:
Ltmp437:
	mov	x0, x20
	mov	x1, x19
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp438:
; %bb.316:
	mov	x19, x0
Lloh417:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.275@PAGE
Lloh418:
	ldr	x26, [x8, _OBJC_SELECTOR_REFERENCES_.275@PAGEOFF]
Ltmp439:
Lloh419:
	adrp	x2, l__unnamed_cfstring_.273@PAGE
Lloh420:
	add	x2, x2, l__unnamed_cfstring_.273@PAGEOFF
	mov	x1, x26
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp440:
; %bb.317:
Ltmp441:
	mov	x21, x0
	stp	x24, x0, [sp]
Lloh421:
	adrp	x0, l__unnamed_cfstring_.270@PAGE
Lloh422:
	add	x0, x0, l__unnamed_cfstring_.270@PAGEOFF
	bl	_rl_log
Ltmp442:
; %bb.318:
Ltmp444:
	mov	x0, x21
	bl	_objc_release
Ltmp445:
; %bb.319:
Ltmp446:
	mov	x0, x19
	bl	_objc_release
Ltmp447:
; %bb.320:
Lloh423:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.276@PAGE
Lloh424:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.276@PAGEOFF]
Lloh425:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.278@PAGE
Lloh426:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.278@PAGEOFF]
Ltmp448:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp449:
; %bb.321:
	mov	x19, x0
	str	xzr, [sp, #224]
Lloh427:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.283@PAGE
Lloh428:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.283@PAGEOFF]
Ltmp450:
Lloh429:
	adrp	x2, l__unnamed_cfstring_.281@PAGE
Lloh430:
	add	x2, x2, l__unnamed_cfstring_.281@PAGEOFF
	add	x3, sp, #224
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	str	x0, [sp, #104]                  ; 8-byte Folded Spill
Ltmp451:
; %bb.322:
	ldr	x24, [sp, #224]
	mov	x0, x24
	bl	_objc_retain
Ltmp452:
	mov	x0, x19
	bl	_objc_release
Ltmp453:
; %bb.323:
Lloh431:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.285@PAGE
Lloh432:
	ldr	x21, [x8, _OBJC_SELECTOR_REFERENCES_.285@PAGEOFF]
	ldr	x8, [sp, #104]                  ; 8-byte Folded Reload
	cbnz	x8, LBB18_328
; %bb.324:
	cbz	x24, LBB18_328
; %bb.325:
Ltmp454:
	mov	x0, x24
	mov	x1, x21
	bl	_objc_msgSend
Ltmp455:
; %bb.326:
	cmp	x0, #260
	b.ne	LBB18_328
; %bb.327:
Lloh433:
	adrp	x19, l_.str.89@PAGE
Lloh434:
	add	x19, x19, l_.str.89@PAGEOFF
	b	LBB18_329
LBB18_328:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh435:
	adrp	x19, l_.str.90@PAGE
Lloh436:
	add	x19, x19, l_.str.90@PAGEOFF
LBB18_329:
Ltmp456:
	mov	x0, x24
	mov	x1, x21
	bl	_objc_msgSend
Ltmp457:
; %bb.330:
Ltmp458:
	stp	x19, x0, [sp]
Lloh437:
	adrp	x0, l__unnamed_cfstring_.288@PAGE
Lloh438:
	add	x0, x0, l__unnamed_cfstring_.288@PAGEOFF
	bl	_rl_log
Ltmp459:
; %bb.331:
Lloh439:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.290@PAGE
Lloh440:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.290@PAGEOFF]
Ltmp461:
	mov	x0, x22
	bl	_objc_msgSend
Ltmp462:
; %bb.332:
Lloh441:
	adrp	x8, _g_inj_local@GOTPAGE
Lloh442:
	ldr	x8, [x8, _g_inj_local@GOTPAGEOFF]
Lloh443:
	ldr	w8, [x8]
	cbz	w8, LBB18_393
; %bb.333:
	adrp	x25, _OBJC_CLASSLIST_REFERENCES_$_.291@PAGE
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.291@PAGEOFF]
Lloh444:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.293@PAGE
Lloh445:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.293@PAGEOFF]
Ltmp464:
	mov	x1, x19
	mov	w2, #20                         ; =0x14
	bl	_objc_msgSend
Ltmp465:
; %bb.334:
	mov	x23, x0
	cmp	x0, #41
	b.eq	LBB18_336
; %bb.335:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
LBB18_336:
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.291@PAGEOFF]
Ltmp466:
	mov	x1, x19
	mov	w2, #20                         ; =0x14
	bl	_objc_msgSend
Ltmp467:
; %bb.337:
	cmp	x23, #41
Lloh446:
	adrp	x8, l_.str.90@PAGE
Lloh447:
	add	x8, x8, l_.str.90@PAGEOFF
Lloh448:
	adrp	x9, l_.str.89@PAGE
Lloh449:
	add	x9, x9, l_.str.89@PAGEOFF
	csel	x8, x9, x8, eq
Ltmp468:
	stp	x8, x0, [sp]
Lloh450:
	adrp	x0, l__unnamed_cfstring_.296@PAGE
Lloh451:
	add	x0, x0, l__unnamed_cfstring_.296@PAGEOFF
	bl	_rl_log
Ltmp469:
; %bb.338:
	ldr	x0, [x25, _OBJC_CLASSLIST_REFERENCES_$_.291@PAGEOFF]
Ltmp471:
	bl	_objc_alloc
Ltmp472:
; %bb.339:
Lloh452:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.301@PAGE
Lloh453:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.301@PAGEOFF]
Ltmp473:
Lloh454:
	adrp	x2, l__unnamed_cfstring_.299@PAGE
Lloh455:
	add	x2, x2, l__unnamed_cfstring_.299@PAGEOFF
	bl	_objc_msgSend
Ltmp474:
; %bb.340:
	mov	x28, x0
Lloh456:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.303@PAGE
Lloh457:
	ldr	x25, [x8, _OBJC_SELECTOR_REFERENCES_.303@PAGEOFF]
Ltmp476:
	mov	x1, x25
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp477:
; %bb.341:
	mov	x27, x0
Lloh458:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.108@PAGE
Lloh459:
	ldr	x19, [x8, _OBJC_SELECTOR_REFERENCES_.108@PAGEOFF]
Ltmp478:
Lloh460:
	adrp	x2, l__unnamed_cfstring_.306@PAGE
Lloh461:
	add	x2, x2, l__unnamed_cfstring_.306@PAGEOFF
	mov	x1, x19
	bl	_objc_msgSend
Ltmp479:
; %bb.342:
Ltmp480:
	mov	x23, x0
	mov	x0, x27
	bl	_objc_release
Ltmp481:
; %bb.343:
	tbnz	w23, #0, LBB18_345
; %bb.344:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
LBB18_345:
Ltmp482:
	mov	x0, x28
	mov	x1, x25
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp483:
; %bb.346:
	mov	x25, x0
	cmp	w23, #0
Lloh462:
	adrp	x8, l_.str.90@PAGE
Lloh463:
	add	x8, x8, l_.str.90@PAGEOFF
Lloh464:
	adrp	x9, l_.str.89@PAGE
Lloh465:
	add	x9, x9, l_.str.89@PAGEOFF
	csel	x8, x9, x8, ne
Ltmp484:
	stp	x8, x0, [sp]
Lloh466:
	adrp	x0, l__unnamed_cfstring_.309@PAGE
Lloh467:
	add	x0, x0, l__unnamed_cfstring_.309@PAGEOFF
	bl	_rl_log
Ltmp485:
; %bb.347:
Ltmp487:
	mov	x0, x25
	bl	_objc_release
Ltmp488:
; %bb.348:
Lloh468:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.310@PAGE
Lloh469:
	ldr	x0, [x8, _OBJC_CLASSLIST_REFERENCES_$_.310@PAGEOFF]
Lloh470:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.312@PAGE
Lloh471:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.312@PAGEOFF]
Ltmp489:
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp490:
; %bb.349:
	mov	x25, x0
	add	x8, sp, #184
	adrp	x16, __NSConcreteStackBlock@GOTPAGE
	ldr	x16, [x16, __NSConcreteStackBlock@GOTPAGEOFF]
	mov	x17, x8
	movk	x17, #27361, lsl #48
	pacda	x16, x17
	str	x16, [sp, #184]
	str	d8, [sp, #192]
	add	x8, x8, #16
	adrp	x16, ___st_run_block_invoke.313@PAGE
	add	x16, x16, ___st_run_block_invoke.313@PAGEOFF
	pacia	x16, x8
Lloh472:
	adrp	x8, "___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l"@PAGE
Lloh473:
	add	x8, x8, "___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l"@PAGEOFF
	stp	x16, x8, [sp, #200]
	bl	_objc_retain
	str	x25, [sp, #216]
Lloh474:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.318@PAGE
Lloh475:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.318@PAGEOFF]
Ltmp491:
	add	x2, sp, #184
	mov	x0, x28
	mov	w3, #5                          ; =0x5
	bl	_objc_msgSend
Ltmp492:
; %bb.350:
Ltmp494:
Lloh476:
	adrp	x2, l__unnamed_cfstring_.321@PAGE
Lloh477:
	add	x2, x2, l__unnamed_cfstring_.321@PAGEOFF
	mov	x0, x25
	mov	x1, x26
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp495:
; %bb.351:
Ltmp496:
	mov	x27, x0
Lloh478:
	adrp	x2, l__unnamed_cfstring_.324@PAGE
Lloh479:
	add	x2, x2, l__unnamed_cfstring_.324@PAGEOFF
	mov	x1, x19
	bl	_objc_msgSend
Ltmp497:
; %bb.352:
Ltmp498:
	mov	x23, x0
	mov	x0, x27
	bl	_objc_release
Ltmp499:
; %bb.353:
	tbnz	w23, #0, LBB18_355
; %bb.354:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
LBB18_355:
Ltmp500:
Lloh480:
	adrp	x2, l__unnamed_cfstring_.321@PAGE
Lloh481:
	add	x2, x2, l__unnamed_cfstring_.321@PAGEOFF
	mov	x0, x25
	mov	x1, x26
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp501:
; %bb.356:
	mov	x26, x0
	cmp	w23, #0
Lloh482:
	adrp	x8, l_.str.90@PAGE
Lloh483:
	add	x8, x8, l_.str.90@PAGEOFF
Lloh484:
	adrp	x9, l_.str.89@PAGE
Lloh485:
	add	x9, x9, l_.str.89@PAGEOFF
	csel	x8, x9, x8, ne
Ltmp502:
	stp	x8, x0, [sp]
Lloh486:
	adrp	x0, l__unnamed_cfstring_.327@PAGE
Lloh487:
	add	x0, x0, l__unnamed_cfstring_.327@PAGEOFF
	bl	_rl_log
Ltmp503:
; %bb.357:
Ltmp505:
	mov	x0, x26
	bl	_objc_release
Ltmp506:
; %bb.358:
Lloh488:
	adrp	x8, _CGRectZero@GOTPAGE
Lloh489:
	ldr	x8, [x8, _CGRectZero@GOTPAGEOFF]
	ldp	q0, q1, [x8]
	stp	q0, q1, [sp, #144]
	str	xzr, [sp, #136]
Lloh490:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.329@PAGE
Lloh491:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.329@PAGEOFF]
Ltmp507:
	add	x2, sp, #136
	add	x3, sp, #144
	mov	x0, x28
	bl	_objc_msgSend
Ltmp508:
; %bb.359:
	mov	x23, x0
	ldr	x26, [sp, #136]
	mov	x0, x26
	bl	_objc_retain
	cbz	w23, LBB18_365
; %bb.360:
Ltmp510:
	mov	x0, x26
	mov	x1, x21
	bl	_objc_msgSend
Ltmp511:
; %bb.361:
	cmp	x0, #7
	b.ne	LBB18_365
; %bb.362:
	ldr	d0, [sp, #144]
Lloh492:
	adrp	x8, lCPI18_12@PAGE
Lloh493:
	ldr	d1, [x8, lCPI18_12@PAGEOFF]
	fcmp	d0, d1
	b.ne	LBB18_365
; %bb.363:
	ldr	d0, [sp, #168]
	fmov	d1, #4.00000000
	fcmp	d0, d1
	b.ne	LBB18_365
; %bb.364:
Lloh494:
	adrp	x23, l_.str.89@PAGE
Lloh495:
	add	x23, x23, l_.str.89@PAGEOFF
	b	LBB18_366
LBB18_365:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh496:
	adrp	x23, l_.str.90@PAGE
Lloh497:
	add	x23, x23, l_.str.90@PAGEOFF
LBB18_366:
Ltmp512:
	mov	x0, x26
	mov	x1, x21
	bl	_objc_msgSend
Ltmp513:
; %bb.367:
	ldr	d0, [sp, #144]
Ltmp514:
	str	d0, [sp, #16]
	stp	x23, x0, [sp]
Lloh498:
	adrp	x0, l__unnamed_cfstring_.332@PAGE
Lloh499:
	add	x0, x0, l__unnamed_cfstring_.332@PAGEOFF
	bl	_rl_log
Ltmp515:
; %bb.368:
Lloh500:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.334@PAGE
Lloh501:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.334@PAGEOFF]
Ltmp517:
	mov	x0, x28
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp518:
; %bb.369:
	mov	x21, x0
	mov	x23, x0
	ldr	x8, [x23, #16]!
Ltmp519:
	mov	w1, #5                          ; =0x5
	blraa	x8, x23
Ltmp520:
; %bb.370:
	ldr	x8, [x21, #16]
Ltmp521:
	mov	x0, x21
	mov	w1, #6                          ; =0x6
	blraa	x8, x23
Ltmp522:
; %bb.371:
Lloh502:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.336@PAGE
Lloh503:
	ldr	x23, [x8, _OBJC_SELECTOR_REFERENCES_.336@PAGEOFF]
Ltmp524:
	mov	x0, x28
	mov	x1, x23
	bl	_objc_msgSend
Ltmp525:
; %bb.372:
	mov	x27, x0
	cmp	w0, #11
	b.eq	LBB18_374
; %bb.373:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
LBB18_374:
Ltmp526:
	mov	x0, x28
	mov	x1, x23
	bl	_objc_msgSend
                                        ; kill: def $w0 killed $w0 def $x0
Ltmp527:
; %bb.375:
	cmp	w27, #11
Lloh504:
	adrp	x8, l_.str.90@PAGE
Lloh505:
	add	x8, x8, l_.str.90@PAGEOFF
Lloh506:
	adrp	x9, l_.str.89@PAGE
Lloh507:
	add	x9, x9, l_.str.89@PAGEOFF
	csel	x8, x9, x8, eq
Ltmp528:
	stp	x8, x0, [sp]
Lloh508:
	adrp	x0, l__unnamed_cfstring_.339@PAGE
Lloh509:
	add	x0, x0, l__unnamed_cfstring_.339@PAGEOFF
	bl	_rl_log
Ltmp529:
; %bb.376:
Lloh510:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.344@PAGE
Lloh511:
	ldr	x27, [x8, _OBJC_SELECTOR_REFERENCES_.344@PAGEOFF]
Ltmp531:
Lloh512:
	adrp	x2, l__unnamed_cfstring_.342@PAGE
Lloh513:
	add	x2, x2, l__unnamed_cfstring_.342@PAGEOFF
	mov	x0, x28
	mov	x1, x27
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp532:
; %bb.377:
Ltmp533:
	mov	x23, x0
Lloh514:
	adrp	x2, l__unnamed_cfstring_.347@PAGE
Lloh515:
	add	x2, x2, l__unnamed_cfstring_.347@PAGEOFF
	mov	x1, x19
	bl	_objc_msgSend
Ltmp534:
; %bb.378:
	tbz	w0, #0, LBB18_383
; %bb.379:
Ltmp537:
	mov	x0, x28
	mov	x1, x27
	bl	_objc_opt_respondsToSelector
Ltmp538:
; %bb.380:
Ltmp539:
	mov	x19, x0
	mov	x0, x23
	bl	_objc_release
Ltmp540:
; %bb.381:
	tbz	w19, #0, LBB18_384
; %bb.382:
Lloh516:
	adrp	x23, l_.str.89@PAGE
Lloh517:
	add	x23, x23, l_.str.89@PAGEOFF
	b	LBB18_385
LBB18_383:
Ltmp535:
	mov	x0, x23
	bl	_objc_release
Ltmp536:
LBB18_384:
	adrp	x9, _g_fail@PAGE
	ldr	w8, [x9, _g_fail@PAGEOFF]
	add	w8, w8, #1
	str	w8, [x9, _g_fail@PAGEOFF]
Lloh518:
	adrp	x23, l_.str.90@PAGE
Lloh519:
	add	x23, x23, l_.str.90@PAGEOFF
LBB18_385:
Ltmp541:
Lloh520:
	adrp	x2, l__unnamed_cfstring_.342@PAGE
Lloh521:
	add	x2, x2, l__unnamed_cfstring_.342@PAGEOFF
	mov	x0, x28
	mov	x1, x27
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
Ltmp542:
; %bb.386:
Ltmp543:
	mov	x19, x0
	stp	x23, x0, [sp]
Lloh522:
	adrp	x0, l__unnamed_cfstring_.350@PAGE
Lloh523:
	add	x0, x0, l__unnamed_cfstring_.350@PAGEOFF
	bl	_rl_log
Ltmp544:
; %bb.387:
Ltmp546:
	mov	x0, x19
	bl	_objc_release
Ltmp547:
; %bb.388:
Ltmp548:
	mov	x0, x21
	bl	_objc_release
Ltmp549:
; %bb.389:
Ltmp550:
	mov	x0, x26
	bl	_objc_release
Ltmp551:
; %bb.390:
	ldr	x0, [sp, #216]
Ltmp552:
	bl	_objc_release
Ltmp553:
; %bb.391:
Ltmp554:
	mov	x0, x25
	bl	_objc_release
Ltmp555:
; %bb.392:
Ltmp556:
	mov	x0, x28
	bl	_objc_release
Ltmp557:
LBB18_393:
Ltmp558:
	ldr	x0, [sp, #104]                  ; 8-byte Folded Reload
	bl	_objc_release
Ltmp559:
; %bb.394:
Ltmp560:
	mov	x0, x24
	bl	_objc_release
Ltmp561:
; %bb.395:
Ltmp562:
	ldr	x0, [sp, #56]                   ; 8-byte Folded Reload
	bl	_objc_release
Ltmp563:
; %bb.396:
Ltmp564:
	mov	x0, x20
	bl	_objc_release
Ltmp565:
; %bb.397:
Ltmp566:
	ldr	x0, [sp, #96]                   ; 8-byte Folded Reload
	bl	_objc_release
Ltmp567:
; %bb.398:
	ldr	x0, [sp, #304]
Ltmp568:
	bl	_objc_release
Ltmp569:
; %bb.399:
	ldr	x0, [sp, #352]
Ltmp570:
	bl	_objc_release
Ltmp571:
; %bb.400:
	add	x0, sp, #432
	mov	w1, #8                          ; =0x8
	bl	__Block_object_dispose
	add	x0, sp, #560
	mov	w1, #8                          ; =0x8
	bl	__Block_object_dispose
Ltmp572:
	ldr	x0, [sp, #128]                  ; 8-byte Folded Reload
	bl	_objc_release
Ltmp573:
; %bb.401:
Ltmp574:
	ldr	x0, [sp, #112]                  ; 8-byte Folded Reload
	bl	_objc_release
Ltmp575:
; %bb.402:
Ltmp576:
	ldr	x0, [sp, #80]                   ; 8-byte Folded Reload
	bl	_objc_release
Ltmp577:
; %bb.403:
Ltmp578:
	ldr	x0, [sp, #88]                   ; 8-byte Folded Reload
	bl	_objc_release
Ltmp579:
; %bb.404:
Ltmp580:
	mov	x0, x22
	bl	_objc_release
Ltmp581:
; %bb.405:
Ltmp582:
	ldr	x0, [sp, #120]                  ; 8-byte Folded Reload
	bl	_objc_release
Ltmp583:
; %bb.406:
Ltmp584:
	ldr	x0, [sp, #72]                   ; 8-byte Folded Reload
	bl	_objc_release
Ltmp585:
; %bb.407:
Ltmp586:
	ldr	x0, [sp, #64]                   ; 8-byte Folded Reload
	bl	_objc_autoreleasePoolPop
Ltmp587:
; %bb.408:
Lloh524:
	adrp	x8, _g_fail@PAGE
Lloh525:
	ldr	w8, [x8, _g_fail@PAGEOFF]
Lloh526:
	adrp	x9, l_.str.354@PAGE
Lloh527:
	add	x9, x9, l_.str.354@PAGEOFF
Lloh528:
	adrp	x10, l_.str.355@PAGE
Lloh529:
	add	x10, x10, l_.str.355@PAGEOFF
	cmp	w8, #0
	csel	x8, x10, x9, eq
Ltmp588:
	str	x8, [sp]
Lloh530:
	adrp	x0, l__unnamed_cfstring_.353@PAGE
Lloh531:
	add	x0, x0, l__unnamed_cfstring_.353@PAGEOFF
	bl	_rl_log
Ltmp589:
; %bb.409:
Lloh532:
	adrp	x8, _g_fail@PAGE
Lloh533:
	ldr	w0, [x8, _g_fail@PAGEOFF]
	ldur	x8, [x29, #-136]
Lloh534:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh535:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh536:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB18_413
; %bb.410:
	add	sp, sp, #720
	ldp	x29, x30, [sp, #112]            ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #96]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #80]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #64]             ; 16-byte Folded Reload
	ldp	x26, x25, [sp, #48]             ; 16-byte Folded Reload
	ldp	x28, x27, [sp, #32]             ; 16-byte Folded Reload
	ldp	d9, d8, [sp, #16]               ; 16-byte Folded Reload
	ldp	d11, d10, [sp], #128            ; 16-byte Folded Reload
	retab
LBB18_411:
Lloh537:
	adrp	x8, l_.str.89@PAGE
Lloh538:
	add	x8, x8, l_.str.89@PAGEOFF
	mov	x23, x21
	b	LBB18_204
LBB18_412:
Lloh539:
	adrp	x19, l_.str.89@PAGE
Lloh540:
	add	x19, x19, l_.str.89@PAGEOFF
	b	LBB18_233
LBB18_413:
	bl	___stack_chk_fail
LBB18_414:
Ltmp509:
	b	LBB18_434
LBB18_415:
Ltmp421:
	b	LBB18_434
LBB18_416:
Ltmp493:
	b	LBB18_434
LBB18_417:
Ltmp475:
	b	LBB18_434
LBB18_418:
Ltmp516:
	b	LBB18_434
LBB18_419:
Ltmp530:
	b	LBB18_434
LBB18_420:
Ltmp523:
	b	LBB18_434
LBB18_421:
Ltmp470:
	b	LBB18_434
LBB18_422:
Ltmp364:
	b	LBB18_434
LBB18_423:
Ltmp374:
	b	LBB18_434
LBB18_424:
Ltmp504:
	b	LBB18_434
LBB18_425:
Ltmp486:
	b	LBB18_434
LBB18_426:
Ltmp460:
	b	LBB18_434
LBB18_427:
Ltmp545:
	b	LBB18_434
LBB18_428:
Ltmp463:
	b	LBB18_434
LBB18_429:
Ltmp430:
	b	LBB18_434
LBB18_430:
Ltmp387:
	b	LBB18_434
LBB18_431:
Ltmp443:
	b	LBB18_434
LBB18_432:
Ltmp418:
	b	LBB18_434
LBB18_433:
Ltmp367:
LBB18_434:
	mov	x19, x0
	add	x0, sp, #432
	mov	w1, #8                          ; =0x8
	bl	__Block_object_dispose
	add	x0, sp, #560
	mov	w1, #8                          ; =0x8
	bl	__Block_object_dispose
	b	LBB18_436
LBB18_435:
Ltmp590:
	mov	x19, x0
LBB18_436:
	mov	x0, x19
	bl	__Unwind_Resume
	.loh AdrpLdr	Lloh87, Lloh88
	.loh AdrpLdr	Lloh85, Lloh86
	.loh AdrpAdrp	Lloh83, Lloh85
	.loh AdrpLdr	Lloh83, Lloh84
	.loh AdrpLdr	Lloh81, Lloh82
	.loh AdrpLdr	Lloh79, Lloh80
	.loh AdrpAdrp	Lloh77, Lloh79
	.loh AdrpLdr	Lloh77, Lloh78
	.loh AdrpLdrGotLdr	Lloh74, Lloh75, Lloh76
	.loh AdrpAdd	Lloh89, Lloh90
	.loh AdrpAdd	Lloh91, Lloh92
	.loh AdrpAdd	Lloh93, Lloh94
	.loh AdrpLdr	Lloh97, Lloh98
	.loh AdrpAdrp	Lloh95, Lloh97
	.loh AdrpLdr	Lloh95, Lloh96
	.loh AdrpLdr	Lloh99, Lloh100
	.loh AdrpLdr	Lloh101, Lloh102
	.loh AdrpAdd	Lloh103, Lloh104
	.loh AdrpAdd	Lloh105, Lloh106
	.loh AdrpAdd	Lloh107, Lloh108
	.loh AdrpAdd	Lloh109, Lloh110
	.loh AdrpAdd	Lloh111, Lloh112
	.loh AdrpAdd	Lloh115, Lloh116
	.loh AdrpLdr	Lloh113, Lloh114
	.loh AdrpLdr	Lloh117, Lloh118
	.loh AdrpAdd	Lloh119, Lloh120
	.loh AdrpAdd	Lloh121, Lloh122
	.loh AdrpAdd	Lloh123, Lloh124
	.loh AdrpLdr	Lloh125, Lloh126
	.loh AdrpLdr	Lloh129, Lloh130
	.loh AdrpAdrp	Lloh127, Lloh129
	.loh AdrpLdr	Lloh127, Lloh128
	.loh AdrpLdr	Lloh131, Lloh132
	.loh AdrpLdr	Lloh133, Lloh134
	.loh AdrpLdr	Lloh135, Lloh136
	.loh AdrpLdr	Lloh137, Lloh138
	.loh AdrpAdd	Lloh139, Lloh140
	.loh AdrpLdr	Lloh141, Lloh142
	.loh AdrpAdd	Lloh143, Lloh144
	.loh AdrpLdr	Lloh145, Lloh146
	.loh AdrpAdd	Lloh147, Lloh148
	.loh AdrpLdr	Lloh149, Lloh150
	.loh AdrpLdr	Lloh151, Lloh152
	.loh AdrpLdr	Lloh153, Lloh154
	.loh AdrpLdr	Lloh155, Lloh156
	.loh AdrpAdd	Lloh157, Lloh158
	.loh AdrpAdd	Lloh159, Lloh160
	.loh AdrpAdd	Lloh161, Lloh162
	.loh AdrpLdr	Lloh163, Lloh164
	.loh AdrpLdr	Lloh165, Lloh166
	.loh AdrpLdr	Lloh167, Lloh168
	.loh AdrpLdr	Lloh169, Lloh170
	.loh AdrpAdd	Lloh171, Lloh172
	.loh AdrpAdd	Lloh173, Lloh174
	.loh AdrpAdd	Lloh175, Lloh176
	.loh AdrpLdr	Lloh177, Lloh178
	.loh AdrpAdd	Lloh179, Lloh180
	.loh AdrpAdd	Lloh181, Lloh182
	.loh AdrpAdd	Lloh183, Lloh184
	.loh AdrpLdr	Lloh185, Lloh186
	.loh AdrpLdr	Lloh189, Lloh190
	.loh AdrpAdrp	Lloh187, Lloh189
	.loh AdrpLdr	Lloh187, Lloh188
	.loh AdrpLdr	Lloh191, Lloh192
	.loh AdrpLdr	Lloh193, Lloh194
	.loh AdrpLdr	Lloh197, Lloh198
	.loh AdrpAdrp	Lloh195, Lloh197
	.loh AdrpLdr	Lloh195, Lloh196
	.loh AdrpAdd	Lloh201, Lloh202
	.loh AdrpLdr	Lloh199, Lloh200
	.loh AdrpLdr	Lloh207, Lloh208
	.loh AdrpAdrp	Lloh205, Lloh207
	.loh AdrpLdr	Lloh205, Lloh206
	.loh AdrpAdrp	Lloh203, Lloh205
	.loh AdrpLdr	Lloh203, Lloh204
	.loh AdrpAdd	Lloh209, Lloh210
	.loh AdrpAdd	Lloh211, Lloh212
	.loh AdrpAdd	Lloh213, Lloh214
	.loh AdrpAdd	Lloh215, Lloh216
	.loh AdrpAdd	Lloh217, Lloh218
	.loh AdrpAdd	Lloh219, Lloh220
	.loh AdrpAdd	Lloh221, Lloh222
	.loh AdrpAdd	Lloh223, Lloh224
	.loh AdrpAdd	Lloh225, Lloh226
	.loh AdrpAdd	Lloh227, Lloh228
	.loh AdrpAdd	Lloh229, Lloh230
	.loh AdrpAdd	Lloh231, Lloh232
	.loh AdrpAdd	Lloh233, Lloh234
	.loh AdrpAdd	Lloh235, Lloh236
	.loh AdrpAdd	Lloh237, Lloh238
	.loh AdrpAdd	Lloh239, Lloh240
	.loh AdrpAdd	Lloh241, Lloh242
	.loh AdrpAdd	Lloh243, Lloh244
	.loh AdrpAdd	Lloh245, Lloh246
	.loh AdrpAdd	Lloh247, Lloh248
	.loh AdrpAdd	Lloh249, Lloh250
	.loh AdrpAdd	Lloh251, Lloh252
	.loh AdrpAdd	Lloh253, Lloh254
	.loh AdrpAdd	Lloh255, Lloh256
	.loh AdrpAdd	Lloh257, Lloh258
	.loh AdrpAdd	Lloh259, Lloh260
	.loh AdrpLdr	Lloh261, Lloh262
	.loh AdrpAdd	Lloh263, Lloh264
	.loh AdrpAdd	Lloh265, Lloh266
	.loh AdrpLdr	Lloh267, Lloh268
	.loh AdrpAdd	Lloh269, Lloh270
	.loh AdrpAdd	Lloh271, Lloh272
	.loh AdrpAdd	Lloh273, Lloh274
	.loh AdrpLdr	Lloh289, Lloh290
	.loh AdrpAdrp	Lloh287, Lloh289
	.loh AdrpLdr	Lloh287, Lloh288
	.loh AdrpAdrp	Lloh285, Lloh287
	.loh AdrpLdr	Lloh285, Lloh286
	.loh AdrpAdrp	Lloh283, Lloh285
	.loh AdrpLdr	Lloh283, Lloh284
	.loh AdrpAdrp	Lloh281, Lloh283
	.loh AdrpLdr	Lloh281, Lloh282
	.loh AdrpAdrp	Lloh279, Lloh281
	.loh AdrpLdr	Lloh279, Lloh280
	.loh AdrpAdrp	Lloh277, Lloh279
	.loh AdrpLdr	Lloh277, Lloh278
	.loh AdrpAdrp	Lloh275, Lloh277
	.loh AdrpLdr	Lloh275, Lloh276
	.loh AdrpAdd	Lloh293, Lloh294
	.loh AdrpLdr	Lloh291, Lloh292
	.loh AdrpAdd	Lloh295, Lloh296
	.loh AdrpAdd	Lloh297, Lloh298
	.loh AdrpAdd	Lloh299, Lloh300
	.loh AdrpAdd	Lloh301, Lloh302
	.loh AdrpAdd	Lloh303, Lloh304
	.loh AdrpLdr	Lloh305, Lloh306
	.loh AdrpLdr	Lloh307, Lloh308
	.loh AdrpAdd	Lloh309, Lloh310
	.loh AdrpAdd	Lloh315, Lloh316
	.loh AdrpAdd	Lloh313, Lloh314
	.loh AdrpAdd	Lloh311, Lloh312
	.loh AdrpAdd	Lloh321, Lloh322
	.loh AdrpLdr	Lloh319, Lloh320
	.loh AdrpAdrp	Lloh317, Lloh319
	.loh AdrpLdr	Lloh317, Lloh318
	.loh AdrpLdr	Lloh323, Lloh324
	.loh AdrpAdd	Lloh325, Lloh326
	.loh AdrpAdd	Lloh327, Lloh328
	.loh AdrpAdd	Lloh329, Lloh330
	.loh AdrpAdd	Lloh333, Lloh334
	.loh AdrpAdd	Lloh331, Lloh332
	.loh AdrpAdd	Lloh335, Lloh336
	.loh AdrpAdd	Lloh339, Lloh340
	.loh AdrpLdr	Lloh337, Lloh338
	.loh AdrpAdd	Lloh341, Lloh342
	.loh AdrpAdd	Lloh343, Lloh344
	.loh AdrpAdd	Lloh345, Lloh346
	.loh AdrpLdr	Lloh353, Lloh354
	.loh AdrpAdd	Lloh351, Lloh352
	.loh AdrpLdr	Lloh349, Lloh350
	.loh AdrpLdr	Lloh347, Lloh348
	.loh AdrpLdr	Lloh357, Lloh358
	.loh AdrpAdd	Lloh355, Lloh356
	.loh AdrpLdr	Lloh359, Lloh360
	.loh AdrpAdd	Lloh361, Lloh362
	.loh AdrpLdr	Lloh363, Lloh364
	.loh AdrpAdd	Lloh365, Lloh366
	.loh AdrpAdd	Lloh367, Lloh368
	.loh AdrpLdr	Lloh369, Lloh370
	.loh AdrpLdr	Lloh373, Lloh374
	.loh AdrpAdrp	Lloh371, Lloh373
	.loh AdrpLdr	Lloh371, Lloh372
	.loh AdrpLdr	Lloh375, Lloh376
	.loh AdrpLdr	Lloh377, Lloh378
	.loh AdrpLdr	Lloh379, Lloh380
	.loh AdrpLdr	Lloh381, Lloh382
	.loh AdrpAdd	Lloh383, Lloh384
	.loh AdrpAdd	Lloh385, Lloh386
	.loh AdrpAdd	Lloh387, Lloh388
	.loh AdrpLdr	Lloh389, Lloh390
	.loh AdrpLdr	Lloh393, Lloh394
	.loh AdrpAdrp	Lloh391, Lloh393
	.loh AdrpLdr	Lloh391, Lloh392
	.loh AdrpAdd	Lloh399, Lloh400
	.loh AdrpLdr	Lloh397, Lloh398
	.loh AdrpAdrp	Lloh395, Lloh397
	.loh AdrpLdr	Lloh395, Lloh396
	.loh AdrpAdd	Lloh405, Lloh406
	.loh AdrpAdd	Lloh403, Lloh404
	.loh AdrpLdr	Lloh401, Lloh402
	.loh AdrpLdr	Lloh407, Lloh408
	.loh AdrpLdr	Lloh409, Lloh410
	.loh AdrpAdd	Lloh411, Lloh412
	.loh AdrpAdd	Lloh413, Lloh414
	.loh AdrpAdd	Lloh415, Lloh416
	.loh AdrpAdd	Lloh419, Lloh420
	.loh AdrpLdr	Lloh417, Lloh418
	.loh AdrpAdd	Lloh421, Lloh422
	.loh AdrpLdr	Lloh425, Lloh426
	.loh AdrpAdrp	Lloh423, Lloh425
	.loh AdrpLdr	Lloh423, Lloh424
	.loh AdrpAdd	Lloh429, Lloh430
	.loh AdrpLdr	Lloh427, Lloh428
	.loh AdrpLdr	Lloh431, Lloh432
	.loh AdrpAdd	Lloh433, Lloh434
	.loh AdrpAdd	Lloh435, Lloh436
	.loh AdrpAdd	Lloh437, Lloh438
	.loh AdrpLdr	Lloh439, Lloh440
	.loh AdrpLdrGotLdr	Lloh441, Lloh442, Lloh443
	.loh AdrpLdr	Lloh444, Lloh445
	.loh AdrpAdd	Lloh450, Lloh451
	.loh AdrpAdd	Lloh448, Lloh449
	.loh AdrpAdd	Lloh446, Lloh447
	.loh AdrpAdd	Lloh454, Lloh455
	.loh AdrpLdr	Lloh452, Lloh453
	.loh AdrpLdr	Lloh456, Lloh457
	.loh AdrpAdd	Lloh460, Lloh461
	.loh AdrpLdr	Lloh458, Lloh459
	.loh AdrpAdd	Lloh466, Lloh467
	.loh AdrpAdd	Lloh464, Lloh465
	.loh AdrpAdd	Lloh462, Lloh463
	.loh AdrpLdr	Lloh470, Lloh471
	.loh AdrpAdrp	Lloh468, Lloh470
	.loh AdrpLdr	Lloh468, Lloh469
	.loh AdrpLdr	Lloh474, Lloh475
	.loh AdrpAdd	Lloh472, Lloh473
	.loh AdrpAdd	Lloh476, Lloh477
	.loh AdrpAdd	Lloh478, Lloh479
	.loh AdrpAdd	Lloh480, Lloh481
	.loh AdrpAdd	Lloh486, Lloh487
	.loh AdrpAdd	Lloh484, Lloh485
	.loh AdrpAdd	Lloh482, Lloh483
	.loh AdrpLdr	Lloh490, Lloh491
	.loh AdrpLdrGot	Lloh488, Lloh489
	.loh AdrpLdr	Lloh492, Lloh493
	.loh AdrpAdd	Lloh494, Lloh495
	.loh AdrpAdd	Lloh496, Lloh497
	.loh AdrpAdd	Lloh498, Lloh499
	.loh AdrpLdr	Lloh500, Lloh501
	.loh AdrpLdr	Lloh502, Lloh503
	.loh AdrpAdd	Lloh508, Lloh509
	.loh AdrpAdd	Lloh506, Lloh507
	.loh AdrpAdd	Lloh504, Lloh505
	.loh AdrpAdd	Lloh512, Lloh513
	.loh AdrpLdr	Lloh510, Lloh511
	.loh AdrpAdd	Lloh514, Lloh515
	.loh AdrpAdd	Lloh516, Lloh517
	.loh AdrpAdd	Lloh518, Lloh519
	.loh AdrpAdd	Lloh520, Lloh521
	.loh AdrpAdd	Lloh522, Lloh523
	.loh AdrpAdd	Lloh530, Lloh531
	.loh AdrpAdd	Lloh528, Lloh529
	.loh AdrpAdd	Lloh526, Lloh527
	.loh AdrpLdr	Lloh524, Lloh525
	.loh AdrpLdrGotLdr	Lloh534, Lloh535, Lloh536
	.loh AdrpLdr	Lloh532, Lloh533
	.loh AdrpAdd	Lloh537, Lloh538
	.loh AdrpAdd	Lloh539, Lloh540
Lfunc_end0:
	.cfi_endproc
	.section	__TEXT,__gcc_except_tab
	.p2align	2, 0x0
GCC_except_table18:
Lexception0:
	.byte	255                             ; @LPStart Encoding = omit
	.byte	255                             ; @TType Encoding = omit
	.byte	1                               ; Call site Encoding = uleb128
	.uleb128 Lcst_end0-Lcst_begin0
Lcst_begin0:
	.uleb128 Lfunc_begin0-Lfunc_begin0      ; >> Call Site 1 <<
	.uleb128 Ltmp0-Lfunc_begin0             ;   Call between Lfunc_begin0 and Ltmp0
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp0-Lfunc_begin0             ; >> Call Site 2 <<
	.uleb128 Ltmp165-Ltmp0                  ;   Call between Ltmp0 and Ltmp165
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp165-Lfunc_begin0           ; >> Call Site 3 <<
	.uleb128 Ltmp166-Ltmp165                ;   Call between Ltmp165 and Ltmp166
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp166-Lfunc_begin0           ; >> Call Site 4 <<
	.uleb128 Ltmp359-Ltmp166                ;   Call between Ltmp166 and Ltmp359
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp359-Lfunc_begin0           ; >> Call Site 5 <<
	.uleb128 Ltmp360-Ltmp359                ;   Call between Ltmp359 and Ltmp360
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp360-Lfunc_begin0           ; >> Call Site 6 <<
	.uleb128 Ltmp361-Ltmp360                ;   Call between Ltmp360 and Ltmp361
	.uleb128 Ltmp364-Lfunc_begin0           ;     jumps to Ltmp364
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp361-Lfunc_begin0           ; >> Call Site 7 <<
	.uleb128 Ltmp362-Ltmp361                ;   Call between Ltmp361 and Ltmp362
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp362-Lfunc_begin0           ; >> Call Site 8 <<
	.uleb128 Ltmp363-Ltmp362                ;   Call between Ltmp362 and Ltmp363
	.uleb128 Ltmp364-Lfunc_begin0           ;     jumps to Ltmp364
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp365-Lfunc_begin0           ; >> Call Site 9 <<
	.uleb128 Ltmp366-Ltmp365                ;   Call between Ltmp365 and Ltmp366
	.uleb128 Ltmp367-Lfunc_begin0           ;     jumps to Ltmp367
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp368-Lfunc_begin0           ; >> Call Site 10 <<
	.uleb128 Ltmp373-Ltmp368                ;   Call between Ltmp368 and Ltmp373
	.uleb128 Ltmp374-Lfunc_begin0           ;     jumps to Ltmp374
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp375-Lfunc_begin0           ; >> Call Site 11 <<
	.uleb128 Ltmp380-Ltmp375                ;   Call between Ltmp375 and Ltmp380
	.uleb128 Ltmp387-Lfunc_begin0           ;     jumps to Ltmp387
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp381-Lfunc_begin0           ; >> Call Site 12 <<
	.uleb128 Ltmp384-Ltmp381                ;   Call between Ltmp381 and Ltmp384
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp385-Lfunc_begin0           ; >> Call Site 13 <<
	.uleb128 Ltmp386-Ltmp385                ;   Call between Ltmp385 and Ltmp386
	.uleb128 Ltmp387-Lfunc_begin0           ;     jumps to Ltmp387
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp388-Lfunc_begin0           ; >> Call Site 14 <<
	.uleb128 Ltmp405-Ltmp388                ;   Call between Ltmp388 and Ltmp405
	.uleb128 Ltmp418-Lfunc_begin0           ;     jumps to Ltmp418
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp406-Lfunc_begin0           ; >> Call Site 15 <<
	.uleb128 Ltmp397-Ltmp406                ;   Call between Ltmp406 and Ltmp397
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp416-Lfunc_begin0           ; >> Call Site 16 <<
	.uleb128 Ltmp417-Ltmp416                ;   Call between Ltmp416 and Ltmp417
	.uleb128 Ltmp418-Lfunc_begin0           ;     jumps to Ltmp418
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp419-Lfunc_begin0           ; >> Call Site 17 <<
	.uleb128 Ltmp420-Ltmp419                ;   Call between Ltmp419 and Ltmp420
	.uleb128 Ltmp421-Lfunc_begin0           ;     jumps to Ltmp421
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp422-Lfunc_begin0           ; >> Call Site 18 <<
	.uleb128 Ltmp429-Ltmp422                ;   Call between Ltmp422 and Ltmp429
	.uleb128 Ltmp430-Lfunc_begin0           ;     jumps to Ltmp430
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp431-Lfunc_begin0           ; >> Call Site 19 <<
	.uleb128 Ltmp434-Ltmp431                ;   Call between Ltmp431 and Ltmp434
	.uleb128 Ltmp443-Lfunc_begin0           ;     jumps to Ltmp443
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp435-Lfunc_begin0           ; >> Call Site 20 <<
	.uleb128 Ltmp436-Ltmp435                ;   Call between Ltmp435 and Ltmp436
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp437-Lfunc_begin0           ; >> Call Site 21 <<
	.uleb128 Ltmp442-Ltmp437                ;   Call between Ltmp437 and Ltmp442
	.uleb128 Ltmp443-Lfunc_begin0           ;     jumps to Ltmp443
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp444-Lfunc_begin0           ; >> Call Site 22 <<
	.uleb128 Ltmp447-Ltmp444                ;   Call between Ltmp444 and Ltmp447
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp448-Lfunc_begin0           ; >> Call Site 23 <<
	.uleb128 Ltmp451-Ltmp448                ;   Call between Ltmp448 and Ltmp451
	.uleb128 Ltmp463-Lfunc_begin0           ;     jumps to Ltmp463
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp451-Lfunc_begin0           ; >> Call Site 24 <<
	.uleb128 Ltmp452-Ltmp451                ;   Call between Ltmp451 and Ltmp452
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp452-Lfunc_begin0           ; >> Call Site 25 <<
	.uleb128 Ltmp453-Ltmp452                ;   Call between Ltmp452 and Ltmp453
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp454-Lfunc_begin0           ; >> Call Site 26 <<
	.uleb128 Ltmp459-Ltmp454                ;   Call between Ltmp454 and Ltmp459
	.uleb128 Ltmp460-Lfunc_begin0           ;     jumps to Ltmp460
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp461-Lfunc_begin0           ; >> Call Site 27 <<
	.uleb128 Ltmp462-Ltmp461                ;   Call between Ltmp461 and Ltmp462
	.uleb128 Ltmp463-Lfunc_begin0           ;     jumps to Ltmp463
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp464-Lfunc_begin0           ; >> Call Site 28 <<
	.uleb128 Ltmp469-Ltmp464                ;   Call between Ltmp464 and Ltmp469
	.uleb128 Ltmp470-Lfunc_begin0           ;     jumps to Ltmp470
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp471-Lfunc_begin0           ; >> Call Site 29 <<
	.uleb128 Ltmp474-Ltmp471                ;   Call between Ltmp471 and Ltmp474
	.uleb128 Ltmp475-Lfunc_begin0           ;     jumps to Ltmp475
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp476-Lfunc_begin0           ; >> Call Site 30 <<
	.uleb128 Ltmp479-Ltmp476                ;   Call between Ltmp476 and Ltmp479
	.uleb128 Ltmp486-Lfunc_begin0           ;     jumps to Ltmp486
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp480-Lfunc_begin0           ; >> Call Site 31 <<
	.uleb128 Ltmp481-Ltmp480                ;   Call between Ltmp480 and Ltmp481
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp482-Lfunc_begin0           ; >> Call Site 32 <<
	.uleb128 Ltmp485-Ltmp482                ;   Call between Ltmp482 and Ltmp485
	.uleb128 Ltmp486-Lfunc_begin0           ;     jumps to Ltmp486
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp487-Lfunc_begin0           ; >> Call Site 33 <<
	.uleb128 Ltmp488-Ltmp487                ;   Call between Ltmp487 and Ltmp488
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp489-Lfunc_begin0           ; >> Call Site 34 <<
	.uleb128 Ltmp490-Ltmp489                ;   Call between Ltmp489 and Ltmp490
	.uleb128 Ltmp493-Lfunc_begin0           ;     jumps to Ltmp493
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp490-Lfunc_begin0           ; >> Call Site 35 <<
	.uleb128 Ltmp491-Ltmp490                ;   Call between Ltmp490 and Ltmp491
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp491-Lfunc_begin0           ; >> Call Site 36 <<
	.uleb128 Ltmp492-Ltmp491                ;   Call between Ltmp491 and Ltmp492
	.uleb128 Ltmp493-Lfunc_begin0           ;     jumps to Ltmp493
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp494-Lfunc_begin0           ; >> Call Site 37 <<
	.uleb128 Ltmp497-Ltmp494                ;   Call between Ltmp494 and Ltmp497
	.uleb128 Ltmp504-Lfunc_begin0           ;     jumps to Ltmp504
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp498-Lfunc_begin0           ; >> Call Site 38 <<
	.uleb128 Ltmp499-Ltmp498                ;   Call between Ltmp498 and Ltmp499
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp500-Lfunc_begin0           ; >> Call Site 39 <<
	.uleb128 Ltmp503-Ltmp500                ;   Call between Ltmp500 and Ltmp503
	.uleb128 Ltmp504-Lfunc_begin0           ;     jumps to Ltmp504
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp505-Lfunc_begin0           ; >> Call Site 40 <<
	.uleb128 Ltmp506-Ltmp505                ;   Call between Ltmp505 and Ltmp506
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp507-Lfunc_begin0           ; >> Call Site 41 <<
	.uleb128 Ltmp508-Ltmp507                ;   Call between Ltmp507 and Ltmp508
	.uleb128 Ltmp509-Lfunc_begin0           ;     jumps to Ltmp509
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp508-Lfunc_begin0           ; >> Call Site 42 <<
	.uleb128 Ltmp510-Ltmp508                ;   Call between Ltmp508 and Ltmp510
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp510-Lfunc_begin0           ; >> Call Site 43 <<
	.uleb128 Ltmp515-Ltmp510                ;   Call between Ltmp510 and Ltmp515
	.uleb128 Ltmp516-Lfunc_begin0           ;     jumps to Ltmp516
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp517-Lfunc_begin0           ; >> Call Site 44 <<
	.uleb128 Ltmp522-Ltmp517                ;   Call between Ltmp517 and Ltmp522
	.uleb128 Ltmp523-Lfunc_begin0           ;     jumps to Ltmp523
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp524-Lfunc_begin0           ; >> Call Site 45 <<
	.uleb128 Ltmp529-Ltmp524                ;   Call between Ltmp524 and Ltmp529
	.uleb128 Ltmp530-Lfunc_begin0           ;     jumps to Ltmp530
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp531-Lfunc_begin0           ; >> Call Site 46 <<
	.uleb128 Ltmp538-Ltmp531                ;   Call between Ltmp531 and Ltmp538
	.uleb128 Ltmp545-Lfunc_begin0           ;     jumps to Ltmp545
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp539-Lfunc_begin0           ; >> Call Site 47 <<
	.uleb128 Ltmp536-Ltmp539                ;   Call between Ltmp539 and Ltmp536
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp541-Lfunc_begin0           ; >> Call Site 48 <<
	.uleb128 Ltmp544-Ltmp541                ;   Call between Ltmp541 and Ltmp544
	.uleb128 Ltmp545-Lfunc_begin0           ;     jumps to Ltmp545
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp546-Lfunc_begin0           ; >> Call Site 49 <<
	.uleb128 Ltmp571-Ltmp546                ;   Call between Ltmp546 and Ltmp571
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp571-Lfunc_begin0           ; >> Call Site 50 <<
	.uleb128 Ltmp572-Ltmp571                ;   Call between Ltmp571 and Ltmp572
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp572-Lfunc_begin0           ; >> Call Site 51 <<
	.uleb128 Ltmp589-Ltmp572                ;   Call between Ltmp572 and Ltmp589
	.uleb128 Ltmp590-Lfunc_begin0           ;     jumps to Ltmp590
	.byte	0                               ;   On action: cleanup
	.uleb128 Ltmp589-Lfunc_begin0           ; >> Call Site 52 <<
	.uleb128 Lfunc_end0-Ltmp589             ;   Call between Ltmp589 and Lfunc_end0
	.byte	0                               ;     has no landing pad
	.byte	0                               ;   On action: cleanup
Lcst_end0:
	.p2align	2, 0x0
                                        ; -- End function
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	2                               ; -- Begin function __st_run_block_invoke
___st_run_block_invoke:                 ; @__st_run_block_invoke
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x0
	ldr	x0, [x0, #32]
Lloh541:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.153@PAGE
Lloh542:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.153@PAGEOFF]
	fmov	d0, #0.50000000
	bl	_objc_msgSend
	ldr	x8, [x19, #40]
	ldr	x8, [x8, #8]
	ldr	w9, [x8, #24]
	add	w9, w9, #1
	str	w9, [x8, #24]
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	retab
	.loh AdrpLdr	Lloh541, Lloh542
	.cfi_endproc
                                        ; -- End function
	.private_extern	___copy_helper_block_e8_32s40r ; -- Begin function __copy_helper_block_e8_32s40r
	.globl	___copy_helper_block_e8_32s40r
	.weak_def_can_be_hidden	___copy_helper_block_e8_32s40r
	.p2align	2
___copy_helper_block_e8_32s40r:         ; @__copy_helper_block_e8_32s40r
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x1
	mov	x20, x0
	ldr	x0, [x1, #32]
	bl	_objc_retain
	ldr	x1, [x19, #40]
	add	x0, x20, #40
	mov	w2, #8                          ; =0x8
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp596
	brk	#0xc471
Ltmp596:
	b	__Block_object_assign
	.cfi_endproc
                                        ; -- End function
	.private_extern	___destroy_helper_block_e8_32s40r ; -- Begin function __destroy_helper_block_e8_32s40r
	.globl	___destroy_helper_block_e8_32s40r
	.weak_def_can_be_hidden	___destroy_helper_block_e8_32s40r
	.p2align	2
___destroy_helper_block_e8_32s40r:      ; @__destroy_helper_block_e8_32s40r
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x0
	ldr	x0, [x0, #40]
	mov	w1, #8                          ; =0x8
	bl	__Block_object_dispose
	ldr	x0, [x19, #32]
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp597
	brk	#0xc471
Ltmp597:
	b	_objc_release
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function __st_run_block_invoke.220
___st_run_block_invoke.220:             ; @__st_run_block_invoke.220
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x0
	ldr	x0, [x0, #32]
Lloh543:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.153@PAGE
Lloh544:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.153@PAGEOFF]
	fmov	d0, #0.25000000
	bl	_objc_msgSend
	ldr	x8, [x19, #40]
	ldr	x8, [x8, #8]
	ldr	w9, [x8, #24]
	add	w9, w9, #1
	str	w9, [x8, #24]
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	retab
	.loh AdrpLdr	Lloh543, Lloh544
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function __st_run_block_invoke_2
___st_run_block_invoke_2:               ; @__st_run_block_invoke_2
	.cfi_startproc
; %bb.0:
	ldr	x8, [x0, #32]
	ldr	x8, [x8, #8]
	str	w1, [x8, #24]
	ret
	.cfi_endproc
                                        ; -- End function
	.private_extern	___copy_helper_block_e8_32r ; -- Begin function __copy_helper_block_e8_32r
	.globl	___copy_helper_block_e8_32r
	.weak_def_can_be_hidden	___copy_helper_block_e8_32r
	.p2align	2
___copy_helper_block_e8_32r:            ; @__copy_helper_block_e8_32r
	.cfi_startproc
; %bb.0:
	ldr	x1, [x1, #32]
	add	x0, x0, #32
	mov	w2, #8                          ; =0x8
	b	__Block_object_assign
	.cfi_endproc
                                        ; -- End function
	.private_extern	___destroy_helper_block_e8_32r ; -- Begin function __destroy_helper_block_e8_32r
	.globl	___destroy_helper_block_e8_32r
	.weak_def_can_be_hidden	___destroy_helper_block_e8_32r
	.p2align	2
___destroy_helper_block_e8_32r:         ; @__destroy_helper_block_e8_32r
	.cfi_startproc
; %bb.0:
	ldr	x0, [x0, #32]
	mov	w1, #8                          ; =0x8
	b	__Block_object_dispose
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function __st_run_block_invoke.313
___st_run_block_invoke.313:             ; @__st_run_block_invoke.313
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x2
	mov	x2, x1
	mov	x20, x0
	ldr	x0, [x0, #32]
Lloh545:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.315@PAGE
Lloh546:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.315@PAGEOFF]
	bl	_objc_msgSend
	ldr	x0, [x20, #32]
Lloh547:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.117@PAGE
Lloh548:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.117@PAGEOFF]
	bl	_objc_msgSend
	cmp	x0, #3
	b.ne	LBB26_2
; %bb.1:
	mov	w8, #1                          ; =0x1
	strb	w8, [x19]
LBB26_2:
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	retab
	.loh AdrpLdr	Lloh547, Lloh548
	.loh AdrpLdr	Lloh545, Lloh546
	.cfi_endproc
                                        ; -- End function
	.private_extern	___copy_helper_block_e8_32s ; -- Begin function __copy_helper_block_e8_32s
	.globl	___copy_helper_block_e8_32s
	.weak_def_can_be_hidden	___copy_helper_block_e8_32s
	.p2align	2
___copy_helper_block_e8_32s:            ; @__copy_helper_block_e8_32s
	.cfi_startproc
; %bb.0:
	ldr	x0, [x1, #32]
	b	_objc_retain
	.cfi_endproc
                                        ; -- End function
	.private_extern	___destroy_helper_block_e8_32s ; -- Begin function __destroy_helper_block_e8_32s
	.globl	___destroy_helper_block_e8_32s
	.weak_def_can_be_hidden	___destroy_helper_block_e8_32s
	.p2align	2
___destroy_helper_block_e8_32s:         ; @__destroy_helper_block_e8_32s
	.cfi_startproc
; %bb.0:
	ldr	x0, [x0, #32]
	b	_objc_release
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ; -- Begin function _logosLocalCtor_5ada25e7
lCPI29_0:
	.byte	64                              ; 0x40
	.byte	64                              ; 0x40
	.byte	58                              ; 0x3a
	.byte	64                              ; 0x40
	.space	1
	.space	1
	.space	1
	.space	1
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	2
__logosLocalCtor_5ada25e7:              ; @_logosLocalCtor_5ada25e7
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	sub	sp, sp, #1040
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
Lloh549:
	adrp	x8, ___stack_chk_guard@GOTPAGE
Lloh550:
	ldr	x8, [x8, ___stack_chk_guard@GOTPAGEOFF]
Lloh551:
	ldr	x8, [x8]
	stur	x8, [x29, #-24]
Lloh552:
	adrp	x8, _g_inj_local@GOTPAGE
Lloh553:
	ldr	x8, [x8, _g_inj_local@GOTPAGEOFF]
Lloh554:
	ldr	w8, [x8]
	cbz	w8, LBB29_2
; %bb.1:
Lloh555:
	adrp	x0, l_.str.356@PAGE
Lloh556:
	add	x0, x0, l_.str.356@PAGEOFF
	bl	_rl_getClass
	mov	x19, x0
	bl	_rl_object_getClass
Lloh557:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.293@PAGE
Lloh558:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.293@PAGEOFF]
Lloh559:
	adrp	x3, __logos_meta_orig$_ungrouped$RLTestTarget$twice$@PAGE
Lloh560:
	add	x3, x3, __logos_meta_orig$_ungrouped$RLTestTarget$twice$@PAGEOFF
	adrp	x16, __logos_meta_method$_ungrouped$RLTestTarget$twice$@PAGE
	add	x16, x16, __logos_meta_method$_ungrouped$RLTestTarget$twice$@PAGEOFF
	paciza	x16
	mov	x2, x16
	bl	_MSHookMessageEx
Lloh561:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.301@PAGE
Lloh562:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.301@PAGEOFF]
Lloh563:
	adrp	x3, __logos_orig$_ungrouped$RLTestTarget$initWithName$@PAGE
Lloh564:
	add	x3, x3, __logos_orig$_ungrouped$RLTestTarget$initWithName$@PAGEOFF
	adrp	x16, __logos_method$_ungrouped$RLTestTarget$initWithName$@PAGE
	add	x16, x16, __logos_method$_ungrouped$RLTestTarget$initWithName$@PAGEOFF
	paciza	x16
	mov	x2, x16
	mov	x0, x19
	bl	_MSHookMessageEx
Lloh565:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.318@PAGE
Lloh566:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.318@PAGEOFF]
Lloh567:
	adrp	x3, __logos_orig$_ungrouped$RLTestTarget$run$count$@PAGE
Lloh568:
	add	x3, x3, __logos_orig$_ungrouped$RLTestTarget$run$count$@PAGEOFF
	adrp	x16, __logos_method$_ungrouped$RLTestTarget$run$count$@PAGE
	add	x16, x16, __logos_method$_ungrouped$RLTestTarget$run$count$@PAGEOFF
	paciza	x16
	mov	x2, x16
	mov	x0, x19
	bl	_MSHookMessageEx
Lloh569:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.329@PAGE
Lloh570:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.329@PAGEOFF]
Lloh571:
	adrp	x3, __logos_orig$_ungrouped$RLTestTarget$fill$rect$@PAGE
Lloh572:
	add	x3, x3, __logos_orig$_ungrouped$RLTestTarget$fill$rect$@PAGEOFF
	adrp	x16, __logos_method$_ungrouped$RLTestTarget$fill$rect$@PAGE
	add	x16, x16, __logos_method$_ungrouped$RLTestTarget$fill$rect$@PAGEOFF
	paciza	x16
	mov	x2, x16
	mov	x0, x19
	bl	_MSHookMessageEx
Lloh573:
	adrp	x8, lCPI29_0@PAGE
Lloh574:
	ldr	d0, [x8, lCPI29_0@PAGEOFF]
	str	s0, [sp, #8]
	strb	wzr, [sp, #12]
Lloh575:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.344@PAGE
Lloh576:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.344@PAGEOFF]
	adrp	x16, __logos_method$_ungrouped$RLTestTarget$st_added$@PAGE
	add	x16, x16, __logos_method$_ungrouped$RLTestTarget$st_added$@PAGEOFF
	paciza	x16
	mov	x2, x16
	add	x3, sp, #8
	mov	x0, x19
	bl	_rl_class_addMethod
LBB29_2:
	ldur	x8, [x29, #-24]
Lloh577:
	adrp	x9, ___stack_chk_guard@GOTPAGE
Lloh578:
	ldr	x9, [x9, ___stack_chk_guard@GOTPAGEOFF]
Lloh579:
	ldr	x9, [x9]
	cmp	x9, x8
	b.ne	LBB29_4
; %bb.3:
	add	sp, sp, #1040
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	retab
LBB29_4:
	bl	___stack_chk_fail
	.loh AdrpLdrGotLdr	Lloh552, Lloh553, Lloh554
	.loh AdrpLdrGotLdr	Lloh549, Lloh550, Lloh551
	.loh AdrpLdr	Lloh575, Lloh576
	.loh AdrpAdrp	Lloh573, Lloh575
	.loh AdrpLdr	Lloh573, Lloh574
	.loh AdrpAdd	Lloh571, Lloh572
	.loh AdrpLdr	Lloh569, Lloh570
	.loh AdrpAdd	Lloh567, Lloh568
	.loh AdrpLdr	Lloh565, Lloh566
	.loh AdrpAdd	Lloh563, Lloh564
	.loh AdrpLdr	Lloh561, Lloh562
	.loh AdrpAdd	Lloh559, Lloh560
	.loh AdrpLdr	Lloh557, Lloh558
	.loh AdrpAdd	Lloh555, Lloh556
	.loh AdrpLdrGotLdr	Lloh577, Lloh578, Lloh579
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function _logos_meta_method$_ungrouped$RLTestTarget$twice$
__logos_meta_method$_ungrouped$RLTestTarget$twice$: ; @"_logos_meta_method$_ungrouped$RLTestTarget$twice$"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x29, x30, [sp, #-16]!           ; 16-byte Folded Spill
	mov	x29, sp
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
Lloh580:
	adrp	x8, __logos_meta_orig$_ungrouped$RLTestTarget$twice$@PAGE
Lloh581:
	ldr	x8, [x8, __logos_meta_orig$_ungrouped$RLTestTarget$twice$@PAGEOFF]
	blraaz	x8
	add	x0, x0, #1
	ldp	x29, x30, [sp], #16             ; 16-byte Folded Reload
	retab
	.loh AdrpLdr	Lloh580, Lloh581
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function _logos_method$_ungrouped$RLTestTarget$initWithName$
__logos_method$_ungrouped$RLTestTarget$initWithName$: ; @"_logos_method$_ungrouped$RLTestTarget$initWithName$"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x24, x23, [sp, #-64]!           ; 16-byte Folded Spill
	stp	x22, x21, [sp, #16]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	mov	x19, x2
	mov	x20, x1
	mov	x21, x0
Lloh582:
	adrp	x8, __logos_orig$_ungrouped$RLTestTarget$initWithName$@PAGE
Lloh583:
	ldr	x23, [x8, __logos_orig$_ungrouped$RLTestTarget$initWithName$@PAGEOFF]
Lloh584:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.362@PAGE
Lloh585:
	ldr	x22, [x8, _OBJC_SELECTOR_REFERENCES_.362@PAGEOFF]
	bl	_objc_retain
Lloh586:
	adrp	x2, l__unnamed_cfstring_.360@PAGE
Lloh587:
	add	x2, x2, l__unnamed_cfstring_.360@PAGEOFF
	mov	x0, x19
	mov	x1, x22
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x19, x0
	mov	x0, x21
	mov	x1, x20
	mov	x2, x19
	blraaz	x23
	mov	x20, x0
	mov	x0, x21
	bl	_objc_release
	mov	x0, x19
	bl	_objc_release
	mov	x0, x20
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #16]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp], #64             ; 16-byte Folded Reload
	retab
	.loh AdrpAdd	Lloh586, Lloh587
	.loh AdrpLdr	Lloh584, Lloh585
	.loh AdrpAdrp	Lloh582, Lloh584
	.loh AdrpLdr	Lloh582, Lloh583
	.cfi_endproc
                                        ; -- End function
	.section	__TEXT,__literal8,8byte_literals
	.p2align	3, 0x0                          ; -- Begin function _logos_method$_ungrouped$RLTestTarget$run$count$
lCPI32_0:
	.long	3254779904                      ; 0xc2000000
	.long	0                               ; 0x0
	.section	__TEXT,__text,regular,pure_instructions
	.p2align	2
__logos_method$_ungrouped$RLTestTarget$run$count$: ; @"_logos_method$_ungrouped$RLTestTarget$run$count$"
	.cfi_startproc
; %bb.0:
	pacibsp
	sub	sp, sp, #112
	stp	x24, x23, [sp, #48]             ; 16-byte Folded Spill
	stp	x22, x21, [sp, #64]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #80]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #96]             ; 16-byte Folded Spill
	add	x29, sp, #96
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	.cfi_offset w23, -56
	.cfi_offset w24, -64
	mov	x19, x3
	mov	x20, x2
	mov	x21, x1
	mov	x22, x0
	mov	x0, x2
	bl	_objc_retain
Lloh588:
	adrp	x8, __logos_orig$_ungrouped$RLTestTarget$run$count$@PAGE
Lloh589:
	ldr	x23, [x8, __logos_orig$_ungrouped$RLTestTarget$run$count$@PAGEOFF]
	add	x8, sp, #8
	adrp	x16, __NSConcreteStackBlock@GOTPAGE
	ldr	x16, [x16, __NSConcreteStackBlock@GOTPAGEOFF]
	mov	x17, x8
	movk	x17, #27361, lsl #48
	pacda	x16, x17
	str	x16, [sp, #8]
Lloh590:
	adrp	x9, lCPI32_0@PAGE
Lloh591:
	ldr	d0, [x9, lCPI32_0@PAGEOFF]
	str	d0, [sp, #16]
	add	x8, x8, #16
	adrp	x16, ____logos_method$_ungrouped$RLTestTarget$run$count$_block_invoke@PAGE
	add	x16, x16, ____logos_method$_ungrouped$RLTestTarget$run$count$_block_invoke@PAGEOFF
	pacia	x16, x8
Lloh592:
	adrp	x8, "___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l"@PAGE
Lloh593:
	add	x8, x8, "___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l"@PAGEOFF
	stp	x16, x8, [sp, #24]
	str	x20, [sp, #40]
	mov	x0, x20
	bl	_objc_retain
	add	x2, sp, #8
	add	w3, w19, #1
	mov	x0, x22
	mov	x1, x21
	blraaz	x23
	ldr	x0, [sp, #40]
	bl	_objc_release
	mov	x0, x20
	bl	_objc_release
	ldp	x29, x30, [sp, #96]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #80]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #64]             ; 16-byte Folded Reload
	ldp	x24, x23, [sp, #48]             ; 16-byte Folded Reload
	add	sp, sp, #112
	retab
	.loh AdrpAdd	Lloh592, Lloh593
	.loh AdrpLdr	Lloh590, Lloh591
	.loh AdrpLdr	Lloh588, Lloh589
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function _logos_method$_ungrouped$RLTestTarget$fill$rect$
__logos_method$_ungrouped$RLTestTarget$fill$rect$: ; @"_logos_method$_ungrouped$RLTestTarget$fill$rect$"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x20, x19, [sp, #-32]!           ; 16-byte Folded Spill
	stp	x29, x30, [sp, #16]             ; 16-byte Folded Spill
	add	x29, sp, #16
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	mov	x19, x3
Lloh594:
	adrp	x8, __logos_orig$_ungrouped$RLTestTarget$fill$rect$@PAGE
Lloh595:
	ldr	x8, [x8, __logos_orig$_ungrouped$RLTestTarget$fill$rect$@PAGEOFF]
	blraaz	x8
	cbz	x19, LBB33_2
; %bb.1:
	ldr	d0, [x19]
	mov	x8, #4636737291354636288        ; =0x4059000000000000
	fmov	d1, x8
	fadd	d0, d0, d1
	str	d0, [x19]
LBB33_2:
	ldp	x29, x30, [sp, #16]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp], #32             ; 16-byte Folded Reload
	retab
	.loh AdrpLdr	Lloh594, Lloh595
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function _logos_method$_ungrouped$RLTestTarget$st_added$
__logos_method$_ungrouped$RLTestTarget$st_added$: ; @"_logos_method$_ungrouped$RLTestTarget$st_added$"
	.cfi_startproc
; %bb.0:
	pacibsp
	sub	sp, sp, #64
	stp	x22, x21, [sp, #16]             ; 16-byte Folded Spill
	stp	x20, x19, [sp, #32]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #48]             ; 16-byte Folded Spill
	add	x29, sp, #48
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	mov	x19, x2
	mov	x20, x0
Lloh596:
	adrp	x8, _OBJC_CLASSLIST_REFERENCES_$_.366@PAGE
Lloh597:
	ldr	x21, [x8, _OBJC_CLASSLIST_REFERENCES_$_.366@PAGEOFF]
Lloh598:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.303@PAGE
Lloh599:
	ldr	x22, [x8, _OBJC_SELECTOR_REFERENCES_.303@PAGEOFF]
	mov	x0, x2
	bl	_objc_retain
	mov	x0, x20
	mov	x1, x22
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x20, x0
Lloh600:
	adrp	x8, _OBJC_SELECTOR_REFERENCES_.371@PAGE
Lloh601:
	ldr	x1, [x8, _OBJC_SELECTOR_REFERENCES_.371@PAGEOFF]
	stp	x0, x19, [sp]
Lloh602:
	adrp	x2, l__unnamed_cfstring_.369@PAGE
Lloh603:
	add	x2, x2, l__unnamed_cfstring_.369@PAGEOFF
	mov	x0, x21
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x21, x0
	mov	x0, x19
	bl	_objc_release
	mov	x0, x20
	bl	_objc_release
	mov	x0, x21
	ldp	x29, x30, [sp, #48]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #32]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp, #16]             ; 16-byte Folded Reload
	add	sp, sp, #64
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp598
	brk	#0xc471
Ltmp598:
	b	_objc_autoreleaseReturnValue
	.loh AdrpAdd	Lloh602, Lloh603
	.loh AdrpLdr	Lloh600, Lloh601
	.loh AdrpLdr	Lloh598, Lloh599
	.loh AdrpAdrp	Lloh596, Lloh598
	.loh AdrpLdr	Lloh596, Lloh597
	.cfi_endproc
                                        ; -- End function
	.p2align	2                               ; -- Begin function ___logos_method$_ungrouped$RLTestTarget$run$count$_block_invoke
____logos_method$_ungrouped$RLTestTarget$run$count$_block_invoke: ; @"___logos_method$_ungrouped$RLTestTarget$run$count$_block_invoke"
	.cfi_startproc
; %bb.0:
	pacibsp
	stp	x22, x21, [sp, #-48]!           ; 16-byte Folded Spill
	stp	x20, x19, [sp, #16]             ; 16-byte Folded Spill
	stp	x29, x30, [sp, #32]             ; 16-byte Folded Spill
	add	x29, sp, #32
	.cfi_def_cfa w29, 16
	.cfi_offset w30, -8
	.cfi_offset w29, -16
	.cfi_offset w19, -24
	.cfi_offset w20, -32
	.cfi_offset w21, -40
	.cfi_offset w22, -48
	mov	x19, x2
	mov	x8, x1
	ldr	x20, [x0, #32]
Lloh604:
	adrp	x9, _OBJC_SELECTOR_REFERENCES_.364@PAGE
Lloh605:
	ldr	x1, [x9, _OBJC_SELECTOR_REFERENCES_.364@PAGEOFF]
	mov	x0, x8
	bl	_objc_msgSend
	mov	x29, x29
	bl	_objc_retainAutoreleasedReturnValue
	mov	x21, x0
	mov	x8, x20
	ldr	x9, [x8, #16]!
	mov	x0, x20
	mov	x1, x21
	mov	x2, x19
	blraa	x9, x8
	mov	x0, x21
	ldp	x29, x30, [sp, #32]             ; 16-byte Folded Reload
	ldp	x20, x19, [sp, #16]             ; 16-byte Folded Reload
	ldp	x22, x21, [sp], #48             ; 16-byte Folded Reload
	autibsp
	eor	x16, x30, x30, lsl #1
	tbz	x16, #62, Ltmp599
	brk	#0xc471
Ltmp599:
	b	_objc_release
	.loh AdrpLdr	Lloh604, Lloh605
	.cfi_endproc
                                        ; -- End function
	.private_extern	___copy_helper_block_e8_32b ; -- Begin function __copy_helper_block_e8_32b
	.globl	___copy_helper_block_e8_32b
	.weak_def_can_be_hidden	___copy_helper_block_e8_32b
	.p2align	2
___copy_helper_block_e8_32b:            ; @__copy_helper_block_e8_32b
	.cfi_startproc
; %bb.0:
	ldr	x1, [x1, #32]
	add	x0, x0, #32
	mov	w2, #7                          ; =0x7
	b	__Block_object_assign
	.cfi_endproc
                                        ; -- End function
	.section	__DATA,__objc_data
	.globl	_OBJC_CLASS_$_STView            ; @"OBJC_CLASS_$_STView"
	.p2align	3, 0x0
_OBJC_CLASS_$_STView:
	.quad	_OBJC_METACLASS_$_STView@AUTH(da,27361,addr)
	.quad	_OBJC_CLASS_$_RLProxy@AUTH(da,46507,addr)
	.quad	__objc_empty_cache
	.quad	0
	.quad	__OBJC_CLASS_RO_$_STView@AUTH(da,25080,addr)

	.section	__DATA,__objc_superrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_SUP_REFS_$_"
l_OBJC_CLASSLIST_SUP_REFS_$_:
	.quad	_OBJC_CLASS_$_STView

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_:                  ; @OBJC_METH_VAR_NAME_
	.asciz	"initWithFrame:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_
_OBJC_SELECTOR_REFERENCES_:
	.quad	l_OBJC_METH_VAR_NAME_

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_"
_OBJC_CLASSLIST_REFERENCES_$_:
	.quad	_OBJC_CLASS_$_UILabel

	.private_extern	_OBJC_IVAR_$_STView._label ; @"OBJC_IVAR_$_STView._label"
	.section	__DATA,__objc_ivar
	.globl	_OBJC_IVAR_$_STView._label
	.p2align	2, 0x0
_OBJC_IVAR_$_STView._label:
	.long	16                              ; 0x10

	.section	__TEXT,__cstring,cstring_literals
l_.str:                                 ; @.str
	.asciz	"st"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_
l__unnamed_cfstring_:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str
	.quad	2                               ; 0x2

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.1:                ; @OBJC_METH_VAR_NAME_.1
	.asciz	"setText:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.2
_OBJC_SELECTOR_REFERENCES_.2:
	.quad	l_OBJC_METH_VAR_NAME_.1

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.3:                ; @OBJC_METH_VAR_NAME_.3
	.asciz	"setUserInteractionEnabled:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.4
_OBJC_SELECTOR_REFERENCES_.4:
	.quad	l_OBJC_METH_VAR_NAME_.3

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.5:                ; @OBJC_METH_VAR_NAME_.5
	.asciz	"addSubview:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.6
_OBJC_SELECTOR_REFERENCES_.6:
	.quad	l_OBJC_METH_VAR_NAME_.5

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.7"
_OBJC_CLASSLIST_REFERENCES_$_.7:
	.quad	_OBJC_CLASS_$_UIColor

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.8:                ; @OBJC_METH_VAR_NAME_.8
	.asciz	"redColor"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.9
_OBJC_SELECTOR_REFERENCES_.9:
	.quad	l_OBJC_METH_VAR_NAME_.8

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.10:               ; @OBJC_METH_VAR_NAME_.10
	.asciz	"setBackgroundColor:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.11
_OBJC_SELECTOR_REFERENCES_.11:
	.quad	l_OBJC_METH_VAR_NAME_.10

	.private_extern	_OBJC_IVAR_$_STView._saved ; @"OBJC_IVAR_$_STView._saved"
	.section	__DATA,__objc_ivar
	.globl	_OBJC_IVAR_$_STView._saved
	.p2align	2, 0x0
_OBJC_IVAR_$_STView._saved:
	.long	24                              ; 0x18

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.12:               ; @OBJC_METH_VAR_NAME_.12
	.asciz	"layoutSubviews"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.13
_OBJC_SELECTOR_REFERENCES_.13:
	.quad	l_OBJC_METH_VAR_NAME_.12

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.14:               ; @OBJC_METH_VAR_NAME_.14
	.asciz	"layouts"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.15
_OBJC_SELECTOR_REFERENCES_.15:
	.quad	l_OBJC_METH_VAR_NAME_.14

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.16:               ; @OBJC_METH_VAR_NAME_.16
	.asciz	"setLayouts:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.17
_OBJC_SELECTOR_REFERENCES_.17:
	.quad	l_OBJC_METH_VAR_NAME_.16

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.18:               ; @OBJC_METH_VAR_NAME_.18
	.asciz	"bounds"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.19
_OBJC_SELECTOR_REFERENCES_.19:
	.quad	l_OBJC_METH_VAR_NAME_.18

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.20:               ; @OBJC_METH_VAR_NAME_.20
	.asciz	"label"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.21
_OBJC_SELECTOR_REFERENCES_.21:
	.quad	l_OBJC_METH_VAR_NAME_.20

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.22:               ; @OBJC_METH_VAR_NAME_.22
	.asciz	"setFrame:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.23
_OBJC_SELECTOR_REFERENCES_.23:
	.quad	l_OBJC_METH_VAR_NAME_.22

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.24:               ; @OBJC_METH_VAR_NAME_.24
	.asciz	"hitTest:withEvent:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.25
_OBJC_SELECTOR_REFERENCES_.25:
	.quad	l_OBJC_METH_VAR_NAME_.24

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.26:               ; @OBJC_METH_VAR_NAME_.26
	.asciz	"taps"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.27
_OBJC_SELECTOR_REFERENCES_.27:
	.quad	l_OBJC_METH_VAR_NAME_.26

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.28:               ; @OBJC_METH_VAR_NAME_.28
	.asciz	"setTaps:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.29
_OBJC_SELECTOR_REFERENCES_.29:
	.quad	l_OBJC_METH_VAR_NAME_.28

	.section	__TEXT,__cstring,cstring_literals
l_.str.31:                              ; @.str.31
	.asciz	"st-view"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.32
l__unnamed_cfstring_.32:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.31
	.quad	7                               ; 0x7

	.private_extern	_OBJC_IVAR_$_STView._layouts ; @"OBJC_IVAR_$_STView._layouts"
	.section	__DATA,__objc_ivar
	.globl	_OBJC_IVAR_$_STView._layouts
	.p2align	2, 0x0
_OBJC_IVAR_$_STView._layouts:
	.long	8                               ; 0x8

	.private_extern	_OBJC_IVAR_$_STView._taps ; @"OBJC_IVAR_$_STView._taps"
	.globl	_OBJC_IVAR_$_STView._taps
	.p2align	2, 0x0
_OBJC_IVAR_$_STView._taps:
	.long	12                              ; 0xc

	.section	__TEXT,__objc_classname,cstring_literals
l_OBJC_CLASS_NAME_:                     ; @OBJC_CLASS_NAME_
	.asciz	"STView"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.33:               ; @OBJC_METH_VAR_NAME_.33
	.asciz	"kind"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_:                  ; @OBJC_METH_VAR_TYPE_
	.asciz	"@16@0:8"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_CLASS_METHODS_STView"
__OBJC_$_CLASS_METHODS_STView:
	.long	24                              ; 0x18
	.long	1                               ; 0x1
	.quad	l_OBJC_METH_VAR_NAME_.33
	.quad	l_OBJC_METH_VAR_TYPE_
	.quad	"+[STView kind]"@AUTH(ia,0,addr)

	.p2align	3, 0x0                          ; @"_OBJC_METACLASS_RO_$_STView"
__OBJC_METACLASS_RO_$_STView:
	.long	389                             ; 0x185
	.long	40                              ; 0x28
	.long	40                              ; 0x28
	.space	4
	.quad	0
	.quad	l_OBJC_CLASS_NAME_
	.quad	__OBJC_$_CLASS_METHODS_STView@AUTH(da,49936,addr)
	.quad	0
	.quad	0
	.quad	0
	.quad	0

	.section	__DATA,__objc_data
	.globl	_OBJC_METACLASS_$_STView        ; @"OBJC_METACLASS_$_STView"
	.p2align	3, 0x0
_OBJC_METACLASS_$_STView:
	.quad	_OBJC_METACLASS_$_NSProxy@AUTH(da,27361,addr)
	.quad	_OBJC_METACLASS_$_RLProxy@AUTH(da,46507,addr)
	.quad	__objc_empty_cache
	.quad	0
	.quad	__OBJC_METACLASS_RO_$_STView@AUTH(da,25080,addr)

	.section	__TEXT,__objc_classname,cstring_literals
l_OBJC_CLASS_NAME_.34:                  ; @OBJC_CLASS_NAME_.34
	.asciz	"\021"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.35:               ; @OBJC_METH_VAR_TYPE_.35
	.asciz	"@48@0:8{CGRect={CGPoint=dd}{CGSize=dd}}16"

l_OBJC_METH_VAR_TYPE_.36:               ; @OBJC_METH_VAR_TYPE_.36
	.asciz	"v16@0:8"

l_OBJC_METH_VAR_TYPE_.37:               ; @OBJC_METH_VAR_TYPE_.37
	.asciz	"@40@0:8{CGPoint=dd}16@32"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.38:               ; @OBJC_METH_VAR_NAME_.38
	.asciz	"tapped:"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.39:               ; @OBJC_METH_VAR_TYPE_.39
	.asciz	"v24@0:8@16"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.40:               ; @OBJC_METH_VAR_NAME_.40
	.asciz	"setLabel:"

l_OBJC_METH_VAR_NAME_.41:               ; @OBJC_METH_VAR_NAME_.41
	.asciz	"saved"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.42:               ; @OBJC_METH_VAR_TYPE_.42
	.asciz	"{CGRect={CGPoint=dd}{CGSize=dd}}16@0:8"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.43:               ; @OBJC_METH_VAR_NAME_.43
	.asciz	"setSaved:"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.44:               ; @OBJC_METH_VAR_TYPE_.44
	.asciz	"v48@0:8{CGRect={CGPoint=dd}{CGSize=dd}}16"

l_OBJC_METH_VAR_TYPE_.45:               ; @OBJC_METH_VAR_TYPE_.45
	.asciz	"i16@0:8"

l_OBJC_METH_VAR_TYPE_.46:               ; @OBJC_METH_VAR_TYPE_.46
	.asciz	"v20@0:8i16"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.47:               ; @OBJC_METH_VAR_NAME_.47
	.asciz	".cxx_destruct"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_INSTANCE_METHODS_STView"
__OBJC_$_INSTANCE_METHODS_STView:
	.long	24                              ; 0x18
	.long	13                              ; 0xd
	.quad	l_OBJC_METH_VAR_NAME_
	.quad	l_OBJC_METH_VAR_TYPE_.35
	.quad	"-[STView initWithFrame:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.12
	.quad	l_OBJC_METH_VAR_TYPE_.36
	.quad	"-[STView layoutSubviews]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.24
	.quad	l_OBJC_METH_VAR_TYPE_.37
	.quad	"-[STView hitTest:withEvent:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.38
	.quad	l_OBJC_METH_VAR_TYPE_.39
	.quad	"-[STView tapped:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.20
	.quad	l_OBJC_METH_VAR_TYPE_
	.quad	"-[STView label]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.40
	.quad	l_OBJC_METH_VAR_TYPE_.39
	.quad	"-[STView setLabel:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.41
	.quad	l_OBJC_METH_VAR_TYPE_.42
	.quad	"-[STView saved]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.43
	.quad	l_OBJC_METH_VAR_TYPE_.44
	.quad	"-[STView setSaved:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.14
	.quad	l_OBJC_METH_VAR_TYPE_.45
	.quad	"-[STView layouts]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.16
	.quad	l_OBJC_METH_VAR_TYPE_.46
	.quad	"-[STView setLayouts:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.26
	.quad	l_OBJC_METH_VAR_TYPE_.45
	.quad	"-[STView taps]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.28
	.quad	l_OBJC_METH_VAR_TYPE_.46
	.quad	"-[STView setTaps:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.47
	.quad	l_OBJC_METH_VAR_TYPE_.36
	.quad	"-[STView .cxx_destruct]"@AUTH(ia,0,addr)

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.48:               ; @OBJC_METH_VAR_NAME_.48
	.asciz	"_layouts"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.49:               ; @OBJC_METH_VAR_TYPE_.49
	.asciz	"i"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.50:               ; @OBJC_METH_VAR_NAME_.50
	.asciz	"_taps"

l_OBJC_METH_VAR_NAME_.51:               ; @OBJC_METH_VAR_NAME_.51
	.asciz	"_label"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.52:               ; @OBJC_METH_VAR_TYPE_.52
	.asciz	"@\"UILabel\""

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.53:               ; @OBJC_METH_VAR_NAME_.53
	.asciz	"_saved"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.54:               ; @OBJC_METH_VAR_TYPE_.54
	.asciz	"{CGRect=\"origin\"{CGPoint=\"x\"d\"y\"d}\"size\"{CGSize=\"width\"d\"height\"d}}"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_INSTANCE_VARIABLES_STView"
__OBJC_$_INSTANCE_VARIABLES_STView:
	.long	32                              ; 0x20
	.long	4                               ; 0x4
	.quad	_OBJC_IVAR_$_STView._layouts
	.quad	l_OBJC_METH_VAR_NAME_.48
	.quad	l_OBJC_METH_VAR_TYPE_.49
	.long	2                               ; 0x2
	.long	4                               ; 0x4
	.quad	_OBJC_IVAR_$_STView._taps
	.quad	l_OBJC_METH_VAR_NAME_.50
	.quad	l_OBJC_METH_VAR_TYPE_.49
	.long	2                               ; 0x2
	.long	4                               ; 0x4
	.quad	_OBJC_IVAR_$_STView._label
	.quad	l_OBJC_METH_VAR_NAME_.51
	.quad	l_OBJC_METH_VAR_TYPE_.52
	.long	3                               ; 0x3
	.long	8                               ; 0x8
	.quad	_OBJC_IVAR_$_STView._saved
	.quad	l_OBJC_METH_VAR_NAME_.53
	.quad	l_OBJC_METH_VAR_TYPE_.54
	.long	3                               ; 0x3
	.long	32                              ; 0x20

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_PROP_NAME_ATTR_:                 ; @OBJC_PROP_NAME_ATTR_
	.asciz	"label"

l_OBJC_PROP_NAME_ATTR_.55:              ; @OBJC_PROP_NAME_ATTR_.55
	.asciz	"T@\"UILabel\",&,N,V_label"

l_OBJC_PROP_NAME_ATTR_.56:              ; @OBJC_PROP_NAME_ATTR_.56
	.asciz	"saved"

l_OBJC_PROP_NAME_ATTR_.57:              ; @OBJC_PROP_NAME_ATTR_.57
	.asciz	"T{CGRect={CGPoint=dd}{CGSize=dd}},N,V_saved"

l_OBJC_PROP_NAME_ATTR_.58:              ; @OBJC_PROP_NAME_ATTR_.58
	.asciz	"layouts"

l_OBJC_PROP_NAME_ATTR_.59:              ; @OBJC_PROP_NAME_ATTR_.59
	.asciz	"Ti,N,V_layouts"

l_OBJC_PROP_NAME_ATTR_.60:              ; @OBJC_PROP_NAME_ATTR_.60
	.asciz	"taps"

l_OBJC_PROP_NAME_ATTR_.61:              ; @OBJC_PROP_NAME_ATTR_.61
	.asciz	"Ti,N,V_taps"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_PROP_LIST_STView"
__OBJC_$_PROP_LIST_STView:
	.long	16                              ; 0x10
	.long	4                               ; 0x4
	.quad	l_OBJC_PROP_NAME_ATTR_
	.quad	l_OBJC_PROP_NAME_ATTR_.55
	.quad	l_OBJC_PROP_NAME_ATTR_.56
	.quad	l_OBJC_PROP_NAME_ATTR_.57
	.quad	l_OBJC_PROP_NAME_ATTR_.58
	.quad	l_OBJC_PROP_NAME_ATTR_.59
	.quad	l_OBJC_PROP_NAME_ATTR_.60
	.quad	l_OBJC_PROP_NAME_ATTR_.61

	.p2align	3, 0x0                          ; @"_OBJC_CLASS_RO_$_STView"
__OBJC_CLASS_RO_$_STView:
	.long	388                             ; 0x184
	.long	8                               ; 0x8
	.long	56                              ; 0x38
	.space	4
	.quad	l_OBJC_CLASS_NAME_.34
	.quad	l_OBJC_CLASS_NAME_
	.quad	__OBJC_$_INSTANCE_METHODS_STView@AUTH(da,49936,addr)
	.quad	0
	.quad	__OBJC_$_INSTANCE_VARIABLES_STView
	.quad	0
	.quad	__OBJC_$_PROP_LIST_STView

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.62:               ; @OBJC_METH_VAR_NAME_.62
	.asciz	"userInfo"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.63
_OBJC_SELECTOR_REFERENCES_.63:
	.quad	l_OBJC_METH_VAR_NAME_.62

	.section	__TEXT,__cstring,cstring_literals
l_.str.65:                              ; @.str.65
	.asciz	"k"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.66
l__unnamed_cfstring_.66:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.65
	.quad	1                               ; 0x1

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.67:               ; @OBJC_METH_VAR_NAME_.67
	.asciz	"objectForKeyedSubscript:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.68
_OBJC_SELECTOR_REFERENCES_.68:
	.quad	l_OBJC_METH_VAR_NAME_.67

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.69:               ; @OBJC_METH_VAR_NAME_.69
	.asciz	"setGot:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.70
_OBJC_SELECTOR_REFERENCES_.70:
	.quad	l_OBJC_METH_VAR_NAME_.69

	.section	__TEXT,__objc_classname,cstring_literals
l_OBJC_CLASS_NAME_.71:                  ; @OBJC_CLASS_NAME_.71
	.asciz	"STObserver"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_METACLASS_RO_$_STObserver"
__OBJC_METACLASS_RO_$_STObserver:
	.long	389                             ; 0x185
	.long	40                              ; 0x28
	.long	40                              ; 0x28
	.space	4
	.quad	0
	.quad	l_OBJC_CLASS_NAME_.71
	.quad	0
	.quad	0
	.quad	0
	.quad	0
	.quad	0

	.section	__DATA,__objc_data
	.globl	_OBJC_METACLASS_$_STObserver    ; @"OBJC_METACLASS_$_STObserver"
	.p2align	3, 0x0
_OBJC_METACLASS_$_STObserver:
	.quad	_OBJC_METACLASS_$_NSObject@AUTH(da,27361,addr)
	.quad	_OBJC_METACLASS_$_NSObject@AUTH(da,46507,addr)
	.quad	__objc_empty_cache
	.quad	0
	.quad	__OBJC_METACLASS_RO_$_STObserver@AUTH(da,25080,addr)

	.section	__TEXT,__objc_classname,cstring_literals
l_OBJC_CLASS_NAME_.74:                  ; @OBJC_CLASS_NAME_.74
	.asciz	"\001"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.75:               ; @OBJC_METH_VAR_NAME_.75
	.asciz	"note:"

l_OBJC_METH_VAR_NAME_.76:               ; @OBJC_METH_VAR_NAME_.76
	.asciz	"got"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_INSTANCE_METHODS_STObserver"
__OBJC_$_INSTANCE_METHODS_STObserver:
	.long	24                              ; 0x18
	.long	4                               ; 0x4
	.quad	l_OBJC_METH_VAR_NAME_.75
	.quad	l_OBJC_METH_VAR_TYPE_.39
	.quad	"-[STObserver note:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.76
	.quad	l_OBJC_METH_VAR_TYPE_
	.quad	"-[STObserver got]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.69
	.quad	l_OBJC_METH_VAR_TYPE_.39
	.quad	"-[STObserver setGot:]"@AUTH(ia,0,addr)
	.quad	l_OBJC_METH_VAR_NAME_.47
	.quad	l_OBJC_METH_VAR_TYPE_.36
	.quad	"-[STObserver .cxx_destruct]"@AUTH(ia,0,addr)

	.private_extern	_OBJC_IVAR_$_STObserver._got ; @"OBJC_IVAR_$_STObserver._got"
	.section	__DATA,__objc_ivar
	.globl	_OBJC_IVAR_$_STObserver._got
	.p2align	2, 0x0
_OBJC_IVAR_$_STObserver._got:
	.long	8                               ; 0x8

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.77:               ; @OBJC_METH_VAR_NAME_.77
	.asciz	"_got"

	.section	__TEXT,__objc_methtype,cstring_literals
l_OBJC_METH_VAR_TYPE_.78:               ; @OBJC_METH_VAR_TYPE_.78
	.asciz	"@"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_INSTANCE_VARIABLES_STObserver"
__OBJC_$_INSTANCE_VARIABLES_STObserver:
	.long	32                              ; 0x20
	.long	1                               ; 0x1
	.quad	_OBJC_IVAR_$_STObserver._got
	.quad	l_OBJC_METH_VAR_NAME_.77
	.quad	l_OBJC_METH_VAR_TYPE_.78
	.long	3                               ; 0x3
	.long	8                               ; 0x8

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_PROP_NAME_ATTR_.79:              ; @OBJC_PROP_NAME_ATTR_.79
	.asciz	"got"

l_OBJC_PROP_NAME_ATTR_.80:              ; @OBJC_PROP_NAME_ATTR_.80
	.asciz	"T@,&,N,V_got"

	.section	__DATA,__objc_const
	.p2align	3, 0x0                          ; @"_OBJC_$_PROP_LIST_STObserver"
__OBJC_$_PROP_LIST_STObserver:
	.long	16                              ; 0x10
	.long	1                               ; 0x1
	.quad	l_OBJC_PROP_NAME_ATTR_.79
	.quad	l_OBJC_PROP_NAME_ATTR_.80

	.p2align	3, 0x0                          ; @"_OBJC_CLASS_RO_$_STObserver"
__OBJC_CLASS_RO_$_STObserver:
	.long	388                             ; 0x184
	.long	8                               ; 0x8
	.long	16                              ; 0x10
	.space	4
	.quad	l_OBJC_CLASS_NAME_.74
	.quad	l_OBJC_CLASS_NAME_.71
	.quad	__OBJC_$_INSTANCE_METHODS_STObserver@AUTH(da,49936,addr)
	.quad	0
	.quad	__OBJC_$_INSTANCE_VARIABLES_STObserver
	.quad	0
	.quad	__OBJC_$_PROP_LIST_STObserver

	.section	__DATA,__objc_data
	.globl	_OBJC_CLASS_$_STObserver        ; @"OBJC_CLASS_$_STObserver"
	.p2align	3, 0x0
_OBJC_CLASS_$_STObserver:
	.quad	_OBJC_METACLASS_$_STObserver@AUTH(da,27361,addr)
	.quad	_OBJC_CLASS_$_NSObject@AUTH(da,46507,addr)
	.quad	__objc_empty_cache
	.quad	0
	.quad	__OBJC_CLASS_RO_$_STObserver@AUTH(da,25080,addr)

.zerofill __DATA,__bss,_g_fail,4,2      ; @g_fail
	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.81"
_OBJC_CLASSLIST_REFERENCES_$_.81:
	.quad	_OBJC_CLASS_$_UIScreen

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.82:               ; @OBJC_METH_VAR_NAME_.82
	.asciz	"mainScreen"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.83
_OBJC_SELECTOR_REFERENCES_.83:
	.quad	l_OBJC_METH_VAR_NAME_.82

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.84:               ; @OBJC_METH_VAR_NAME_.84
	.asciz	"getRed:green:blue:alpha:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.85
_OBJC_SELECTOR_REFERENCES_.85:
	.quad	l_OBJC_METH_VAR_NAME_.84

	.section	__TEXT,__cstring,cstring_literals
l_.str.87:                              ; @.str.87
	.asciz	"[TEST] %s classes: screen %.0fx%.0f, red = %.0f %.0f %.0f %.0f (through pointer arguments)"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.88
l__unnamed_cfstring_.88:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.87
	.quad	90                              ; 0x5a

	.section	__TEXT,__cstring,cstring_literals
l_.str.89:                              ; @.str.89
	.asciz	"ok  "

l_.str.90:                              ; @.str.90
	.asciz	"FAIL"

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.91"
_OBJC_CLASSLIST_REFERENCES_$_.91:
	.quad	_OBJC_CLASS_$_NSBundle

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.92:               ; @OBJC_METH_VAR_NAME_.92
	.asciz	"mainBundle"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.93
_OBJC_SELECTOR_REFERENCES_.93:
	.quad	l_OBJC_METH_VAR_NAME_.92

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.94:               ; @OBJC_METH_VAR_NAME_.94
	.asciz	"bundleIdentifier"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.95
_OBJC_SELECTOR_REFERENCES_.95:
	.quad	l_OBJC_METH_VAR_NAME_.94

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.96:               ; @OBJC_METH_VAR_NAME_.96
	.asciz	"length"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.97
_OBJC_SELECTOR_REFERENCES_.97:
	.quad	l_OBJC_METH_VAR_NAME_.96

	.section	__TEXT,__cstring,cstring_literals
l_.str.99:                              ; @.str.99
	.asciz	"[TEST] %s main bundle of the target: %@"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.100
l__unnamed_cfstring_.100:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.99
	.quad	39                              ; 0x27

	.section	__TEXT,__cstring,cstring_literals
l_.str.102:                             ; @.str.102
	.asciz	"RLNoSuchClassAnywhere"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.103
l__unnamed_cfstring_.103:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.102
	.quad	21                              ; 0x15

	.section	__TEXT,__cstring,cstring_literals
l_.str.105:                             ; @.str.105
	.asciz	"UIView"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.106
l__unnamed_cfstring_.106:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.105
	.quad	6                               ; 0x6

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.107:              ; @OBJC_METH_VAR_NAME_.107
	.asciz	"isEqualToString:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.108
_OBJC_SELECTOR_REFERENCES_.108:
	.quad	l_OBJC_METH_VAR_NAME_.107

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.109"
_OBJC_CLASSLIST_REFERENCES_$_.109:
	.quad	_OBJC_CLASS_$_UIView

	.section	__TEXT,__cstring,cstring_literals
l_.str.111:                             ; @.str.111
	.asciz	"[TEST] %s NSClassFromString: missing class nil, UIView is one object (%@)"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.112
l__unnamed_cfstring_.112:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.111
	.quad	73                              ; 0x49

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.113"
_OBJC_CLASSLIST_REFERENCES_$_.113:
	.quad	_OBJC_CLASS_$_STView

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.114:              ; @OBJC_METH_VAR_NAME_.114
	.asciz	"subviews"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.115
_OBJC_SELECTOR_REFERENCES_.115:
	.quad	l_OBJC_METH_VAR_NAME_.114

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.116:              ; @OBJC_METH_VAR_NAME_.116
	.asciz	"count"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.117
_OBJC_SELECTOR_REFERENCES_.117:
	.quad	l_OBJC_METH_VAR_NAME_.116

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.118:              ; @OBJC_METH_VAR_NAME_.118
	.asciz	"objectAtIndexedSubscript:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.119
_OBJC_SELECTOR_REFERENCES_.119:
	.quad	l_OBJC_METH_VAR_NAME_.118

	.section	__TEXT,__cstring,cstring_literals
l_.str.121:                             ; @.str.121
	.asciz	"[TEST] %s tweak view: made in the target, subviews %lu, label \"%@\""

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.122
l__unnamed_cfstring_.122:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.121
	.quad	66                              ; 0x42

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.123:              ; @OBJC_METH_VAR_NAME_.123
	.asciz	"text"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.124
_OBJC_SELECTOR_REFERENCES_.124:
	.quad	l_OBJC_METH_VAR_NAME_.123

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.125:              ; @OBJC_METH_VAR_NAME_.125
	.asciz	"frame"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.126
_OBJC_SELECTOR_REFERENCES_.126:
	.quad	l_OBJC_METH_VAR_NAME_.125

	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.127
_OBJC_SELECTOR_REFERENCES_.127:
	.quad	l_OBJC_METH_VAR_NAME_.41

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.128:              ; @OBJC_METH_VAR_NAME_.128
	.asciz	"backgroundColor"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.129
_OBJC_SELECTOR_REFERENCES_.129:
	.quad	l_OBJC_METH_VAR_NAME_.128

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.130:              ; @OBJC_METH_VAR_NAME_.130
	.asciz	"isEqual:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.131
_OBJC_SELECTOR_REFERENCES_.131:
	.quad	l_OBJC_METH_VAR_NAME_.130

	.section	__TEXT,__cstring,cstring_literals
l_.str.133:                             ; @.str.133
	.asciz	"[TEST] %s tweak view: frame through super, ivars here, colour equal"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.134
l__unnamed_cfstring_.134:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.133
	.quad	67                              ; 0x43

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.135:              ; @OBJC_METH_VAR_NAME_.135
	.asciz	"setNeedsLayout"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.136
_OBJC_SELECTOR_REFERENCES_.136:
	.quad	l_OBJC_METH_VAR_NAME_.135

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.137:              ; @OBJC_METH_VAR_NAME_.137
	.asciz	"layoutIfNeeded"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.138
_OBJC_SELECTOR_REFERENCES_.138:
	.quad	l_OBJC_METH_VAR_NAME_.137

	.section	__TEXT,__cstring,cstring_literals
l_.str.140:                             ; @.str.140
	.asciz	"[TEST] %s tweak view: the target called layoutSubviews %d time(s), label width %.0f"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.141
l__unnamed_cfstring_.141:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.140
	.quad	83                              ; 0x53

	.section	__TEXT,__cstring,cstring_literals
l_.str.143:                             ; @.str.143
	.asciz	"[TEST] %s tweak view: hitTest override (label hit, own area passes through)"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.144
l__unnamed_cfstring_.144:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.143
	.quad	75                              ; 0x4b

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.145"
_OBJC_CLASSLIST_REFERENCES_$_.145:
	.quad	_OBJC_CLASS_$_UIButton

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.146
_OBJC_SELECTOR_REFERENCES_.146:
	.quad	l_OBJC_METH_VAR_NAME_.38

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.147:              ; @OBJC_METH_VAR_NAME_.147
	.asciz	"addTarget:action:forControlEvents:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.148
_OBJC_SELECTOR_REFERENCES_.148:
	.quad	l_OBJC_METH_VAR_NAME_.147

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.149:              ; @OBJC_METH_VAR_NAME_.149
	.asciz	"sendActionsForControlEvents:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.150
_OBJC_SELECTOR_REFERENCES_.150:
	.quad	l_OBJC_METH_VAR_NAME_.149

	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.151
_OBJC_SELECTOR_REFERENCES_.151:
	.quad	l_OBJC_METH_VAR_NAME_.33

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.152:              ; @OBJC_METH_VAR_NAME_.152
	.asciz	"setAlpha:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.153
_OBJC_SELECTOR_REFERENCES_.153:
	.quad	l_OBJC_METH_VAR_NAME_.152

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.154:              ; @OBJC_METH_VAR_NAME_.154
	.asciz	"instancesRespondToSelector:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.155
_OBJC_SELECTOR_REFERENCES_.155:
	.quad	l_OBJC_METH_VAR_NAME_.154

	.section	__TEXT,__cstring,cstring_literals
l_.str.157:                             ; @.str.157
	.asciz	"[TEST] %s tweak view: target-action reached the tweak's method, class methods work"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.158
l__unnamed_cfstring_.158:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.157
	.quad	82                              ; 0x52

	.section	__TEXT,__cstring,cstring_literals
l_.str.159:                             ; @.str.159
	.asciz	"_layer"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.160:              ; @OBJC_METH_VAR_NAME_.160
	.asciz	"layer"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.161
_OBJC_SELECTOR_REFERENCES_.161:
	.quad	l_OBJC_METH_VAR_NAME_.160

	.section	__TEXT,__cstring,cstring_literals
l_.str.162:                             ; @.str.162
	.asciz	"UILabel"

l_.str.164:                             ; @.str.164
	.asciz	"[TEST] %s ivar read by offset: _layer of the label is its layer (%s)"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.165
l__unnamed_cfstring_.165:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.164
	.quad	68                              ; 0x44

	.section	__TEXT,__cstring,cstring_literals
l_.str.166:                             ; @.str.166
	.asciz	"_noSuchIvar"

l_.str.168:                             ; @.str.168
	.asciz	"[TEST] %s ivar bytes: read, written back and read again (the label still has its layer); a missing ivar is refused"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.169
l__unnamed_cfstring_.169:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.168
	.quad	114                             ; 0x72

	.section	__TEXT,__cstring,cstring_literals
l_.str.170:                             ; @.str.170
	.asciz	"UIView"

l_.str.171:                             ; @.str.171
	.asciz	"RLSelfTestSubview"

l_.str.173:                             ; @.str.173
	.asciz	"[TEST] %s class made at run time in the target: %s, an object of it is a UIView; asked again, the same class"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.174
l__unnamed_cfstring_.174:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.173
	.quad	108                             ; 0x6c

	.section	__TEXT,__cstring,cstring_literals
l_.str.175:                             ; @.str.175
	.asciz	"nil"

l_.str.176:                             ; @.str.176
	.asciz	"{CGRect="

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.177:              ; @OBJC_METH_VAR_NAME_.177
	.asciz	"rl_noSuchMethod"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.178
_OBJC_SELECTOR_REFERENCES_.178:
	.quad	l_OBJC_METH_VAR_NAME_.177

	.section	__TEXT,__cstring,cstring_literals
l_.str.180:                             ; @.str.180
	.asciz	"[TEST] %s method of a target class: setFrame: takes %s"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.181
l__unnamed_cfstring_.181:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.180
	.quad	54                              ; 0x36

	.section	__TEXT,__cstring,cstring_literals
l_.str.182:                             ; @.str.182
	.asciz	"?"

l_.str.183:                             ; @.str.183
	.asciz	"st_bool"

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.184"
_OBJC_CLASSLIST_REFERENCES_$_.184:
	.quad	_OBJC_CLASS_$_NSValue

	.section	__TEXT,__cstring,cstring_literals
l_.str.185:                             ; @.str.185
	.asciz	"B"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.186:              ; @OBJC_METH_VAR_NAME_.186
	.asciz	"valueWithBytes:objCType:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.187
_OBJC_SELECTOR_REFERENCES_.187:
	.quad	l_OBJC_METH_VAR_NAME_.186

	.section	__TEXT,__cstring,cstring_literals
l_.str.188:                             ; @.str.188
	.asciz	"st_m16"

l_.str.189:                             ; @.str.189
	.asciz	"[16d]"

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.190:              ; @OBJC_METH_VAR_NAME_.190
	.asciz	"getValue:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.191
_OBJC_SELECTOR_REFERENCES_.191:
	.quad	l_OBJC_METH_VAR_NAME_.190

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.192:              ; @OBJC_METH_VAR_NAME_.192
	.asciz	"objCType"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.193
_OBJC_SELECTOR_REFERENCES_.193:
	.quad	l_OBJC_METH_VAR_NAME_.192

	.section	__TEXT,__cstring,cstring_literals
l_.str.195:                             ; @.str.195
	.asciz	"[TEST] %s value objects through the target and back: BOOL %d, 16 doubles %s"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.196
l__unnamed_cfstring_.196:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.195
	.quad	75                              ; 0x4b

	.section	__TEXT,__cstring,cstring_literals
l_.str.197:                             ; @.str.197
	.asciz	"differ"

l_.str.198:                             ; @.str.198
	.asciz	"equal"

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.199"
_OBJC_CLASSLIST_REFERENCES_$_.199:
	.quad	_OBJC_CLASS_$_UIImage

	.section	__TEXT,__cstring,cstring_literals
l_.str.201:                             ; @.str.201
	.asciz	"gear"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.202
l__unnamed_cfstring_.202:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.201
	.quad	4                               ; 0x4

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.203:              ; @OBJC_METH_VAR_NAME_.203
	.asciz	"systemImageNamed:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.204
_OBJC_SELECTOR_REFERENCES_.204:
	.quad	l_OBJC_METH_VAR_NAME_.203

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.205:              ; @OBJC_METH_VAR_NAME_.205
	.asciz	"bytes"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.206
_OBJC_SELECTOR_REFERENCES_.206:
	.quad	l_OBJC_METH_VAR_NAME_.205

	.section	__TEXT,__cstring,cstring_literals
l_.str.208:                             ; @.str.208
	.asciz	"[TEST] %s PNG data of a target image: %lu bytes"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.209
l__unnamed_cfstring_.209:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.208
	.quad	47                              ; 0x2f

	.section	__TEXT,__cstring,cstring_literals
l_.str.210:                             ; @.str.210
	.asciz	"st_key"

l_.str.212:                             ; @.str.212
	.asciz	"assoc"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.213
l__unnamed_cfstring_.213:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.212
	.quad	5                               ; 0x5

	.section	__TEXT,__cstring,cstring_literals
l_.str.215:                             ; @.str.215
	.asciz	"[TEST] %s associated object on a target object"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.216
l__unnamed_cfstring_.216:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.215
	.quad	46                              ; 0x2e

	.section	__TEXT,__cstring,cstring_literals
l_.str.217:                             ; @.str.217
	.asciz	"v8@?0"

	.private_extern	"___block_descriptor_48_e8_32s40r_e5_v8?0l" ; @"__block_descriptor_48_e8_32s40r_e5_v8\01?0l"
	.section	__DATA,__const
	.globl	"___block_descriptor_48_e8_32s40r_e5_v8?0l"
	.weak_def_can_be_hidden	"___block_descriptor_48_e8_32s40r_e5_v8?0l"
	.p2align	3, 0x0
"___block_descriptor_48_e8_32s40r_e5_v8?0l":
	.quad	0                               ; 0x0
	.quad	48                              ; 0x30
	.quad	___copy_helper_block_e8_32s40r@AUTH(ia,0,addr)
	.quad	___destroy_helper_block_e8_32s40r@AUTH(ia,0,addr)
	.quad	l_.str.217
	.quad	272                             ; 0x110

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.218:              ; @OBJC_METH_VAR_NAME_.218
	.asciz	"performWithoutAnimation:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.219
_OBJC_SELECTOR_REFERENCES_.219:
	.quad	l_OBJC_METH_VAR_NAME_.218

	.section	__TEXT,__cstring,cstring_literals
l_.str.221:                             ; @.str.221
	.asciz	"v12@?0B8"

	.private_extern	"___block_descriptor_40_e8_32r_e8_v12?0B8l" ; @"__block_descriptor_40_e8_32r_e8_v12\01?0B8l"
	.section	__DATA,__const
	.globl	"___block_descriptor_40_e8_32r_e8_v12?0B8l"
	.weak_def_can_be_hidden	"___block_descriptor_40_e8_32r_e8_v12?0B8l"
	.p2align	3, 0x0
"___block_descriptor_40_e8_32r_e8_v12?0B8l":
	.quad	0                               ; 0x0
	.quad	40                              ; 0x28
	.quad	___copy_helper_block_e8_32r@AUTH(ia,0,addr)
	.quad	___destroy_helper_block_e8_32r@AUTH(ia,0,addr)
	.quad	l_.str.221
	.quad	16                              ; 0x10

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.222:              ; @OBJC_METH_VAR_NAME_.222
	.asciz	"animateWithDuration:delay:options:animations:completion:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.223
_OBJC_SELECTOR_REFERENCES_.223:
	.quad	l_OBJC_METH_VAR_NAME_.222

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.224:              ; @OBJC_METH_VAR_NAME_.224
	.asciz	"alpha"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.225
_OBJC_SELECTOR_REFERENCES_.225:
	.quad	l_OBJC_METH_VAR_NAME_.224

	.section	__TEXT,__cstring,cstring_literals
l_.str.227:                             ; @.str.227
	.asciz	"[TEST] %s blocks: both animation blocks ran in the target (alpha %.2f), completion called with %d"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.228
l__unnamed_cfstring_.228:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.227
	.quad	97                              ; 0x61

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.229"
_OBJC_CLASSLIST_REFERENCES_$_.229:
	.quad	_OBJC_CLASS_$_NSLayoutConstraint

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.230:              ; @OBJC_METH_VAR_NAME_.230
	.asciz	"constraintWithItem:attribute:relatedBy:toItem:attribute:multiplier:constant:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.231
_OBJC_SELECTOR_REFERENCES_.231:
	.quad	l_OBJC_METH_VAR_NAME_.230

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.232"
_OBJC_CLASSLIST_REFERENCES_$_.232:
	.quad	_OBJC_CLASS_$_NSArray

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.233:              ; @OBJC_METH_VAR_NAME_.233
	.asciz	"arrayWithObjects:count:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.234
_OBJC_SELECTOR_REFERENCES_.234:
	.quad	l_OBJC_METH_VAR_NAME_.233

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.235:              ; @OBJC_METH_VAR_NAME_.235
	.asciz	"activateConstraints:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.236
_OBJC_SELECTOR_REFERENCES_.236:
	.quad	l_OBJC_METH_VAR_NAME_.235

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.237:              ; @OBJC_METH_VAR_NAME_.237
	.asciz	"constraints"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.238
_OBJC_SELECTOR_REFERENCES_.238:
	.quad	l_OBJC_METH_VAR_NAME_.237

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.239:              ; @OBJC_METH_VAR_NAME_.239
	.asciz	"constant"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.240
_OBJC_SELECTOR_REFERENCES_.240:
	.quad	l_OBJC_METH_VAR_NAME_.239

	.section	__TEXT,__cstring,cstring_literals
l_.str.242:                             ; @.str.242
	.asciz	"[TEST] %s array of target objects passed and read back"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.243
l__unnamed_cfstring_.243:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.242
	.quad	54                              ; 0x36

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.244"
_OBJC_CLASSLIST_REFERENCES_$_.244:
	.quad	_OBJC_CLASS_$_STObserver

	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.245"
_OBJC_CLASSLIST_REFERENCES_$_.245:
	.quad	_OBJC_CLASS_$_NSNotificationCenter

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.246:              ; @OBJC_METH_VAR_NAME_.246
	.asciz	"defaultCenter"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.247
_OBJC_SELECTOR_REFERENCES_.247:
	.quad	l_OBJC_METH_VAR_NAME_.246

	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.248
_OBJC_SELECTOR_REFERENCES_.248:
	.quad	l_OBJC_METH_VAR_NAME_.75

	.section	__TEXT,__cstring,cstring_literals
l_.str.250:                             ; @.str.250
	.asciz	"st.note"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.251
l__unnamed_cfstring_.251:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.250
	.quad	7                               ; 0x7

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.252:              ; @OBJC_METH_VAR_NAME_.252
	.asciz	"addObserver:selector:name:object:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.253
_OBJC_SELECTOR_REFERENCES_.253:
	.quad	l_OBJC_METH_VAR_NAME_.252

	.section	__TEXT,__cstring,cstring_literals
l_.str.254:                             ; @.str.254
	.asciz	"i"

	.section	__DATA,__objc_intobj,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_nsconstantintegernumber_
l__unnamed_nsconstantintegernumber_:
	.quad	_OBJC_CLASS_$_NSConstantIntegerNumber@AUTH(da,27361,addr)
	.quad	l_.str.254
	.quad	5                               ; 0x5

	.section	__TEXT,__cstring,cstring_literals
l_.str.256:                             ; @.str.256
	.asciz	"five"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.257
l__unnamed_cfstring_.257:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.256
	.quad	4                               ; 0x4

	.section	__DATA,__objc_doubleobj,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_nsconstantdoublenumber_
l__unnamed_nsconstantdoublenumber_:
	.quad	_OBJC_CLASS_$_NSConstantDoubleNumber@AUTH(da,27361,addr)
	.quad	0x4004000000000000              ; double 2.5

	.section	__DATA,__objc_arraydata,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_array_storage
__unnamed_array_storage:
	.quad	l__unnamed_nsconstantintegernumber_
	.quad	l__unnamed_cfstring_.257
	.quad	l__unnamed_nsconstantdoublenumber_

	.section	__DATA,__objc_arrayobj,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_nsarray_
l__unnamed_nsarray_:
	.quad	_OBJC_CLASS_$_NSConstantArray@AUTH(da,27361,addr)
	.quad	3                               ; 0x3
	.quad	__unnamed_array_storage

	.section	__DATA,__objc_arraydata,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_array_storage.258
__unnamed_array_storage.258:
	.quad	l__unnamed_cfstring_.66

	.p2align	3, 0x0                          ; @_unnamed_array_storage.259
__unnamed_array_storage.259:
	.quad	l__unnamed_nsarray_

	.section	__DATA,__objc_dictobj,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_nsdictionary_
l__unnamed_nsdictionary_:
	.quad	_OBJC_CLASS_$_NSConstantDictionary@AUTH(da,27361,addr)
	.quad	1                               ; 0x1
	.quad	1                               ; 0x1
	.quad	__unnamed_array_storage.258
	.quad	__unnamed_array_storage.259

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.260:              ; @OBJC_METH_VAR_NAME_.260
	.asciz	"postNotificationName:object:userInfo:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.261
_OBJC_SELECTOR_REFERENCES_.261:
	.quad	l_OBJC_METH_VAR_NAME_.260

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.262:              ; @OBJC_METH_VAR_NAME_.262
	.asciz	"removeObserver:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.263
_OBJC_SELECTOR_REFERENCES_.263:
	.quad	l_OBJC_METH_VAR_NAME_.262

	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.264
_OBJC_SELECTOR_REFERENCES_.264:
	.quad	l_OBJC_METH_VAR_NAME_.76

	.section	__DATA,__objc_arraydata,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_array_storage.266
__unnamed_array_storage.266:
	.quad	l__unnamed_nsconstantintegernumber_
	.quad	l__unnamed_cfstring_.257
	.quad	l__unnamed_nsconstantdoublenumber_

	.section	__DATA,__objc_arrayobj,regular,no_dead_strip
	.p2align	3, 0x0                          ; @_unnamed_nsarray_.267
l__unnamed_nsarray_.267:
	.quad	_OBJC_CLASS_$_NSConstantArray@AUTH(da,27361,addr)
	.quad	3                               ; 0x3
	.quad	__unnamed_array_storage.266

	.section	__TEXT,__cstring,cstring_literals
l_.str.269:                             ; @.str.269
	.asciz	"[TEST] %s tweak object as observer: the target called it with %@"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.270
l__unnamed_cfstring_.270:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.269
	.quad	64                              ; 0x40

	.section	__TEXT,__cstring,cstring_literals
l_.str.272:                             ; @.str.272
	.asciz	","

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.273
l__unnamed_cfstring_.273:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.272
	.quad	1                               ; 0x1

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.274:              ; @OBJC_METH_VAR_NAME_.274
	.asciz	"componentsJoinedByString:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.275
_OBJC_SELECTOR_REFERENCES_.275:
	.quad	l_OBJC_METH_VAR_NAME_.274

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.276"
_OBJC_CLASSLIST_REFERENCES_$_.276:
	.quad	_OBJC_CLASS_$_NSFileManager

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.277:              ; @OBJC_METH_VAR_NAME_.277
	.asciz	"defaultManager"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.278
_OBJC_SELECTOR_REFERENCES_.278:
	.quad	l_OBJC_METH_VAR_NAME_.277

	.section	__TEXT,__cstring,cstring_literals
l_.str.280:                             ; @.str.280
	.asciz	"/rl/no/such/dir"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.281
l__unnamed_cfstring_.281:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.280
	.quad	15                              ; 0xf

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.282:              ; @OBJC_METH_VAR_NAME_.282
	.asciz	"contentsOfDirectoryAtPath:error:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.283
_OBJC_SELECTOR_REFERENCES_.283:
	.quad	l_OBJC_METH_VAR_NAME_.282

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.284:              ; @OBJC_METH_VAR_NAME_.284
	.asciz	"code"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.285
_OBJC_SELECTOR_REFERENCES_.285:
	.quad	l_OBJC_METH_VAR_NAME_.284

	.section	__TEXT,__cstring,cstring_literals
l_.str.287:                             ; @.str.287
	.asciz	"[TEST] %s NSError out-parameter: code %ld"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.288
l__unnamed_cfstring_.288:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.287
	.quad	41                              ; 0x29

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.289:              ; @OBJC_METH_VAR_NAME_.289
	.asciz	"removeFromSuperview"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.290
_OBJC_SELECTOR_REFERENCES_.290:
	.quad	l_OBJC_METH_VAR_NAME_.289

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.291"
_OBJC_CLASSLIST_REFERENCES_$_.291:
	.quad	_OBJC_CLASS_$_RLTestTarget

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.292:              ; @OBJC_METH_VAR_NAME_.292
	.asciz	"twice:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.293
_OBJC_SELECTOR_REFERENCES_.293:
	.quad	l_OBJC_METH_VAR_NAME_.292

	.section	__TEXT,__cstring,cstring_literals
l_.str.295:                             ; @.str.295
	.asciz	"[TEST] %s class method hook: twice:20 = %ld"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.296
l__unnamed_cfstring_.296:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.295
	.quad	43                              ; 0x2b

	.section	__TEXT,__cstring,cstring_literals
l_.str.298:                             ; @.str.298
	.asciz	"abc"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.299
l__unnamed_cfstring_.299:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.298
	.quad	3                               ; 0x3

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.300:              ; @OBJC_METH_VAR_NAME_.300
	.asciz	"initWithName:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.301
_OBJC_SELECTOR_REFERENCES_.301:
	.quad	l_OBJC_METH_VAR_NAME_.300

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.302:              ; @OBJC_METH_VAR_NAME_.302
	.asciz	"name"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.303
_OBJC_SELECTOR_REFERENCES_.303:
	.quad	l_OBJC_METH_VAR_NAME_.302

	.section	__TEXT,__cstring,cstring_literals
l_.str.305:                             ; @.str.305
	.asciz	"abc!"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.306
l__unnamed_cfstring_.306:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.305
	.quad	4                               ; 0x4

	.section	__TEXT,__cstring,cstring_literals
l_.str.308:                             ; @.str.308
	.asciz	"[TEST] %s init hook with %%orig: name \"%@\""

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.309
l__unnamed_cfstring_.309:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.308
	.quad	42                              ; 0x2a

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.310"
_OBJC_CLASSLIST_REFERENCES_$_.310:
	.quad	_OBJC_CLASS_$_NSMutableArray

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.311:              ; @OBJC_METH_VAR_NAME_.311
	.asciz	"array"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.312
_OBJC_SELECTOR_REFERENCES_.312:
	.quad	l_OBJC_METH_VAR_NAME_.311

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.314:              ; @OBJC_METH_VAR_NAME_.314
	.asciz	"addObject:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.315
_OBJC_SELECTOR_REFERENCES_.315:
	.quad	l_OBJC_METH_VAR_NAME_.314

	.section	__TEXT,__cstring,cstring_literals
l_.str.316:                             ; @.str.316
	.asciz	"v24@?0@\"NSString\"8^B16"

	.private_extern	"___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l" ; @"__block_descriptor_40_e8_32s_e22_v24\01?0\01\22NSString\228^B16l"
	.section	__DATA,__const
	.globl	"___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l"
	.weak_def_can_be_hidden	"___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l"
	.p2align	3, 0x0
"___block_descriptor_40_e8_32s_e22_v24?0\"NSString\"8^B16l":
	.quad	0                               ; 0x0
	.quad	40                              ; 0x28
	.quad	___copy_helper_block_e8_32s@AUTH(ia,0,addr)
	.quad	___destroy_helper_block_e8_32s@AUTH(ia,0,addr)
	.quad	l_.str.316
	.quad	256                             ; 0x100

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.317:              ; @OBJC_METH_VAR_NAME_.317
	.asciz	"run:count:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.318
_OBJC_SELECTOR_REFERENCES_.318:
	.quad	l_OBJC_METH_VAR_NAME_.317

	.section	__TEXT,__cstring,cstring_literals
l_.str.320:                             ; @.str.320
	.asciz	" "

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.321
l__unnamed_cfstring_.321:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.320
	.quad	1                               ; 0x1

	.section	__TEXT,__cstring,cstring_literals
l_.str.323:                             ; @.str.323
	.asciz	"W0 W1 W2"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.324
l__unnamed_cfstring_.324:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.323
	.quad	8                               ; 0x8

	.section	__TEXT,__cstring,cstring_literals
l_.str.326:                             ; @.str.326
	.asciz	"[TEST] %s blocks through a hook, both ways, with BOOL *stop: %@"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.327
l__unnamed_cfstring_.327:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.326
	.quad	63                              ; 0x3f

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.328:              ; @OBJC_METH_VAR_NAME_.328
	.asciz	"fill:rect:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.329
_OBJC_SELECTOR_REFERENCES_.329:
	.quad	l_OBJC_METH_VAR_NAME_.328

	.section	__TEXT,__cstring,cstring_literals
l_.str.331:                             ; @.str.331
	.asciz	"[TEST] %s pointer arguments through a hook: error %ld, rect x %.0f"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.332
l__unnamed_cfstring_.332:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.331
	.quad	66                              ; 0x42

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.333:              ; @OBJC_METH_VAR_NAME_.333
	.asciz	"adder"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.334
_OBJC_SELECTOR_REFERENCES_.334:
	.quad	l_OBJC_METH_VAR_NAME_.333

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.335:              ; @OBJC_METH_VAR_NAME_.335
	.asciz	"total"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.336
_OBJC_SELECTOR_REFERENCES_.336:
	.quad	l_OBJC_METH_VAR_NAME_.335

	.section	__TEXT,__cstring,cstring_literals
l_.str.338:                             ; @.str.338
	.asciz	"[TEST] %s a block returned by the target, called here: total %d"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.339
l__unnamed_cfstring_.339:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.338
	.quad	63                              ; 0x3f

	.section	__TEXT,__cstring,cstring_literals
l_.str.341:                             ; @.str.341
	.asciz	"x"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.342
l__unnamed_cfstring_.342:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.341
	.quad	1                               ; 0x1

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.343:              ; @OBJC_METH_VAR_NAME_.343
	.asciz	"st_added:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.344
_OBJC_SELECTOR_REFERENCES_.344:
	.quad	l_OBJC_METH_VAR_NAME_.343

	.section	__TEXT,__cstring,cstring_literals
l_.str.346:                             ; @.str.346
	.asciz	"abc!+x"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.347
l__unnamed_cfstring_.347:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.346
	.quad	6                               ; 0x6

	.section	__TEXT,__cstring,cstring_literals
l_.str.349:                             ; @.str.349
	.asciz	"[TEST] %s %%new method: %@"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.350
l__unnamed_cfstring_.350:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.349
	.quad	26                              ; 0x1a

	.section	__TEXT,__cstring,cstring_literals
l_.str.352:                             ; @.str.352
	.asciz	"[TEST] tweak runtime: %s"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.353
l__unnamed_cfstring_.353:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.352
	.quad	24                              ; 0x18

	.section	__TEXT,__cstring,cstring_literals
l_.str.354:                             ; @.str.354
	.asciz	"FAILED"

l_.str.355:                             ; @.str.355
	.asciz	"all checks passed"

l_.str.356:                             ; @.str.356
	.asciz	"RLTestTarget"

.zerofill __DATA,__bss,__logos_meta_orig$_ungrouped$RLTestTarget$twice$,8,3 ; @"_logos_meta_orig$_ungrouped$RLTestTarget$twice$"
.zerofill __DATA,__bss,__logos_orig$_ungrouped$RLTestTarget$initWithName$,8,3 ; @"_logos_orig$_ungrouped$RLTestTarget$initWithName$"
.zerofill __DATA,__bss,__logos_orig$_ungrouped$RLTestTarget$run$count$,8,3 ; @"_logos_orig$_ungrouped$RLTestTarget$run$count$"
.zerofill __DATA,__bss,__logos_orig$_ungrouped$RLTestTarget$fill$rect$,8,3 ; @"_logos_orig$_ungrouped$RLTestTarget$fill$rect$"
l_.str.359:                             ; @.str.359
	.asciz	"!"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.360
l__unnamed_cfstring_.360:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.359
	.quad	1                               ; 0x1

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.361:              ; @OBJC_METH_VAR_NAME_.361
	.asciz	"stringByAppendingString:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.362
_OBJC_SELECTOR_REFERENCES_.362:
	.quad	l_OBJC_METH_VAR_NAME_.361

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.363:              ; @OBJC_METH_VAR_NAME_.363
	.asciz	"uppercaseString"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.364
_OBJC_SELECTOR_REFERENCES_.364:
	.quad	l_OBJC_METH_VAR_NAME_.363

	.private_extern	"___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l" ; @"__block_descriptor_40_e8_32bs_e22_v24\01?0\01\22NSString\228^B16l"
	.section	__DATA,__const
	.globl	"___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l"
	.weak_def_can_be_hidden	"___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l"
	.p2align	3, 0x0
"___block_descriptor_40_e8_32bs_e22_v24?0\"NSString\"8^B16l":
	.quad	0                               ; 0x0
	.quad	40                              ; 0x28
	.quad	___copy_helper_block_e8_32b@AUTH(ia,0,addr)
	.quad	___destroy_helper_block_e8_32s@AUTH(ia,0,addr)
	.quad	l_.str.316
	.quad	256                             ; 0x100

	.section	__DATA,__rl_clsrefs,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_CLASSLIST_REFERENCES_$_.366"
_OBJC_CLASSLIST_REFERENCES_$_.366:
	.quad	_OBJC_CLASS_$_NSString

	.section	__TEXT,__cstring,cstring_literals
l_.str.368:                             ; @.str.368
	.asciz	"%@+%@"

	.section	__DATA,__cfstring
	.p2align	3, 0x0                          ; @_unnamed_cfstring_.369
l__unnamed_cfstring_.369:
	.quad	___CFConstantStringClassReference@AUTH(da,27361,addr)
	.long	1992                            ; 0x7c8
	.space	4
	.quad	l_.str.368
	.quad	5                               ; 0x5

	.section	__TEXT,__objc_methname,cstring_literals
l_OBJC_METH_VAR_NAME_.370:              ; @OBJC_METH_VAR_NAME_.370
	.asciz	"stringWithFormat:"

	.section	__DATA,__objc_selrefs,literal_pointers,no_dead_strip
	.p2align	3, 0x0                          ; @OBJC_SELECTOR_REFERENCES_.371
_OBJC_SELECTOR_REFERENCES_.371:
	.quad	l_OBJC_METH_VAR_NAME_.370

	.section	__DATA,__objc_classlist,regular,no_dead_strip
	.p2align	3, 0x0                          ; @"OBJC_LABEL_CLASS_$"
l_OBJC_LABEL_CLASS_$:
	.quad	_OBJC_CLASS_$_STView
	.quad	_OBJC_CLASS_$_STObserver

	.section	__DATA,__rl_ctors,regular,no_dead_strip
	.p2align	3, 0x0
	.quad	l_rl_tweak_name
	.quad	__logosLocalCtor_5ada25e7
	.linker_option "-framework", "UIKit"
	.linker_option "-framework", "FileProvider"
	.linker_option "-framework", "UserNotifications"
	.linker_option "-framework", "Symbols"
	.linker_option "-framework", "CoreText"
	.linker_option "-framework", "CoreImage"
	.linker_option "-framework", "ImageIO"
	.linker_option "-framework", "QuartzCore"
	.linker_option "-framework", "CoreVideo"
	.linker_option "-framework", "OpenGLES"
	.linker_option "-framework", "Metal"
	.linker_option "-framework", "IOSurface"
	.linker_option "-framework", "Foundation"
	.linker_option "-framework", "CFNetwork"
	.linker_option "-framework", "Security"
	.linker_option "-framework", "CoreGraphics"
	.linker_option "-framework", "CoreFoundation"
	.linker_option "-framework", "UIUtilities"
	.section	__DATA,__objc_imageinfo,regular,no_dead_strip
L_OBJC_IMAGE_INFO:
	.long	0
	.long	80

	.section	__TEXT,__cstring,cstring_literals
l_rl_tweak_name:
	.asciz	"selftest"
	.section	__TEXT,__cstring,cstring_literals
l_rl_cn_0:
	.asciz	"STView"
l_rl_sn_0:
	.asciz	"UIView"
l_rl_cn_1:
	.asciz	"STObserver"
l_rl_sn_1:
	.asciz	"NSObject"
	.section	__DATA,__rl_classes,regular,no_dead_strip
	.p2align	3, 0x0
	.quad	l_rl_cn_0
	.quad	l_rl_sn_0
	.quad	_OBJC_CLASS_$_STView
	.quad	l_rl_cn_1
	.quad	l_rl_sn_1
	.quad	_OBJC_CLASS_$_STObserver
.subsections_via_symbols
