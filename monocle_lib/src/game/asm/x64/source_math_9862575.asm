INCLUDE math_interface.inc

.code

; see the comment in the 5135 about converting x86 to x64

; void __cdecl MatrixInverseTR(const VMatrix* src, VMatrix* dst)
MonAsm_MatrixInverseTR_9862575 PROC PUBLIC FRAME
    ; PUSH EBP
    ; MOV EBP, ESP
    ; MOV ECX, [EBP + 0Ch]
    ; MOV EAX, [EBP + 8]

    SUB RSP, 28h
    .ALLOCSTACK 28h
    MOVDQA xmmword ptr [RSP], XMM6
    MOVDQA xmmword ptr [RSP + 10h], XMM7
    .ENDPROLOG

    MOV RAX, RCX
    MOV RCX, RDX

    MOVSS XMM0, dword ptr [SIGNMASK_16F]
    FLD dword ptr [RAX]
    FSTP dword ptr [RCX]
    FLD dword ptr [RAX + 10h]
    FSTP dword ptr [RCX + 4]
    FLD dword ptr [RAX + 20h]
    FSTP dword ptr [RCX + 8]
    FLD dword ptr [RAX + 4]
    FSTP dword ptr [RCX + 10h]
    FLD dword ptr [RAX + 14h]
    MOVSS XMM5, dword ptr [RCX]
    FSTP dword ptr [RCX + 14h]
    FLD dword ptr [RAX + 24h]
    FSTP dword ptr [RCX + 18h]
    FLD dword ptr [RAX + 8]
    FSTP dword ptr [RCX + 20h]
    FLD dword ptr [RAX + 18h]
    MOVSS XMM2, dword ptr [RCX + 14h]
    FSTP dword ptr [RCX + 24h]
    MOVSS XMM7, dword ptr [RAX + 28h]
    MOVSS dword ptr [RCX + 28h], XMM7
    MOVSS XMM3, dword ptr [RAX + 1Ch]
    MOVSS XMM6, dword ptr [RAX + 0Ch]
    XORPS XMM3, XMM0
    MOVSS XMM4, dword ptr [RAX + 2Ch]
    XORPS XMM6, XMM0
    XORPS XMM4, XMM0
    MOVSS XMM1, dword ptr [RCX + 24h]
    MOVAPS XMM0, XMM3
    MULSS XMM5, XMM6
    MOV dword ptr [RCX + 38h], 0
    MULSS XMM0, dword ptr [RCX + 4]
    MOV dword ptr [RCX + 34h], 0
    MULSS XMM2, XMM3
    MOV dword ptr [RCX + 30h], 0
    ADDSS XMM5, XMM0
    MULSS XMM1, XMM3
    MOV dword ptr [RCX + 3Ch], 3F800000h
    MOVSS XMM0, dword ptr [RCX + 8]
    MULSS XMM0, XMM4
    MULSS XMM7, XMM4
    ADDSS XMM5, XMM0
    MOVSS XMM0, dword ptr [RCX + 10h]
    MULSS XMM0, XMM6
    ADDSS XMM2, XMM0
    MOVSS dword ptr [RCX + 0Ch], XMM5
    MOVAPS XMM0, XMM4
    MULSS XMM0, dword ptr [RCX + 18h]
    ADDSS XMM2, XMM0
    MOVSS XMM0, dword ptr [RCX + 20h]
    MULSS XMM0, XMM6
    ADDSS XMM1, XMM0
    MOVSS dword ptr [RCX + 1Ch], XMM2
    ADDSS XMM1, XMM7
    MOVSS dword ptr [RCX + 2Ch], XMM1
    ; POP EBP
    
    MOVDQA XMM6, xmmword ptr [RSP]
    MOVDQA XMM7, xmmword ptr [RSP + 10h]
    ADD RSP, 28h
    RET
MonAsm_MatrixInverseTR_9862575 ENDP

; void __thiscall VMatrix::MatrixMul(VMatrix *this, VMatrix *vm, VMatrix *out)
MonAsm_MatrixMul_9862575 PROC PUBLIC FRAME
    ; PUSH EBP
    ; MOV EBP, ESP
    ; SUB ESP, 38h

    ; x86:
    ; [ESP + 00-34h] : 56 bytes of stack space
    ; [ESP + 38h]    : EBP (EBP points here)
    ; [ESP + 3Ch]    : return address (EBP + 4)
    ; [ESP + 40h]    : vm (EBP + 8)
    ; [ESP + 44h]    : out (EBP + Ch)
    ; ECX            : this

    ; we reserve one extra float since the x86 code reuses [EBP + 8] float storage, but we gotta 8 byte align it
    ; BUT then we also have to 16-byte align the stack to save the XMM registers skull emoji
    SUB RSP, 68h
    .ALLOCSTACK 68h
    MOVDQA xmmword ptr [RSP], XMM6
    MOVDQA xmmword ptr [RSP + 10h], XMM7
    .ENDPROLOG

    LEA R10, [RSP + 5Ch] ; R10 is like EBP

    ; MOV EAX, [EBP + 8]
    MOV RAX, R8
    LEA R11, [RSP + 5Ch] ; R11 points to our extra float slot

    MOVSS XMM6, dword ptr [RCX + 4]
    MOVSS XMM2, dword ptr [RCX]
    MOVAPS XMM0, XMM6
    MOVSS XMM4, dword ptr [RCX + 8]
    MOVAPS XMM1, XMM2
    MULSS XMM0, dword ptr [RAX + 14h]
    MULSS XMM1, dword ptr [RAX + 4]
    MOVSS XMM3, dword ptr [RCX + 0Ch]
    MOVSS dword ptr [R10 - 0Ch], XMM4
    ADDSS XMM1, XMM0
    MOVSS dword ptr [R10 - 10h], XMM3
    MOVAPS XMM0, XMM4
    MOVSS dword ptr [R10 - 8], XMM6
    MULSS XMM0, dword ptr [RAX + 24h]
    ADDSS XMM1, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 34h]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 18h]
    MULSS XMM0, XMM6
    MOVSS dword ptr [R10 - 14h], XMM1
    MOVSS XMM1, dword ptr [RAX + 8]
    MULSS XMM1, XMM2
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 28h]
    MULSS XMM0, XMM4
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 38h]
    MULSS XMM0, XMM3
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 1Ch]
    MULSS XMM0, XMM6
    MOVSS dword ptr [R10 - 18h], XMM1
    MOVSS XMM1, dword ptr [RAX + 0Ch]
    MULSS XMM1, XMM2
    MOVSS XMM2, dword ptr [RCX + 18h]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 2Ch]
    MULSS XMM0, XMM4
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 3Ch]
    MULSS XMM0, XMM3
    MOVSS XMM3, dword ptr [RCX + 14h]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RCX + 10h]
    ; MOVSS dword ptr [EBP + 8], XMM0
    MOVSS dword ptr [R11], XMM0

    MOVSS XMM0, dword ptr [RAX]
    MOVAPS XMM4, XMM0
    MOVSS dword ptr [R10 - 4], XMM0
    ; MULSS XMM4, dword ptr [EBP + 8]
    MULSS XMM4, dword ptr [R11]

    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 10h]
    MOVSS dword ptr [R10 - 1Ch], XMM1
    MOVSS XMM1, dword ptr [RCX + 1Ch]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 20h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 30h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 14h]
    MOVSS dword ptr [R10 - 20h], XMM4
    ; MOVSS XMM4, dword ptr [EBP + 8]
    MOVSS XMM4, dword ptr [R11]

    MULSS XMM4, dword ptr [RAX + 4]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 24h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 34h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 18h]
    MOVSS dword ptr [R10 - 24h], XMM4
    ; MOVSS XMM4, dword ptr [EBP + 8]
    MOVSS XMM4, dword ptr [R11]

    MULSS XMM4, dword ptr [RAX + 8]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 28h]
    MULSS XMM3, dword ptr [RAX + 1Ch]
    ADDSS XMM4, XMM0
    MULSS XMM2, dword ptr [RAX + 2Ch]
    MOVAPS XMM0, XMM1
    MOVSS XMM5, dword ptr [RCX + 20h]
    MULSS XMM0, dword ptr [RAX + 38h]
    MULSS XMM1, dword ptr [RAX + 3Ch]
    ADDSS XMM4, XMM0
    MOVSS XMM7, dword ptr [RCX + 30h]
    ; MOVSS XMM0, dword ptr [EBP + 8]
    MOVSS XMM0, dword ptr [R11]

    MOVAPS XMM6, XMM7
    MULSS XMM0, dword ptr [RAX + 0Ch]
    MULSS XMM6, dword ptr [R10 - 4]
    ADDSS XMM0, XMM3
    MOVSS dword ptr [R10 - 28h], XMM4
    MOVSS XMM3, dword ptr [RCX + 2Ch]
    MOVAPS XMM4, XMM5
    MULSS XMM4, dword ptr [R10 - 4]
    ADDSS XMM0, XMM2
    MOVSS XMM2, dword ptr [RCX + 24h]
    ADDSS XMM0, XMM1
    MOVSS XMM1, dword ptr [RCX + 28h]
    ; MOVSS dword ptr [EBP + 8], XMM0
    MOVSS dword ptr [R11], XMM0

    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 10h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 20h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 30h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 14h]
    MOVSS dword ptr [R10 - 2Ch], XMM4
    MOVAPS XMM4, XMM5
    MULSS XMM4, dword ptr [RAX + 4]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 24h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 34h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 18h]
    MULSS XMM2, dword ptr [RAX + 1Ch]
    MOVSS dword ptr [R10 - 30h], XMM4
    MOVAPS XMM4, XMM5
    MULSS XMM4, dword ptr [RAX + 8]
    MULSS XMM5, dword ptr [RAX + 0Ch]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 28h]
    MULSS XMM1, dword ptr [RAX + 2Ch]
    ADDSS XMM5, XMM2
    MOVSS XMM2, dword ptr [RCX + 34h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM3, dword ptr [RAX + 3Ch]
    MULSS XMM0, dword ptr [RAX + 38h]
    ADDSS XMM5, XMM1
    MOVSS XMM1, dword ptr [RCX + 38h]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 10h]
    ADDSS XMM5, XMM3
    MOVSS XMM3, dword ptr [RCX + 3Ch]
    ADDSS XMM6, XMM0
    MOVSS dword ptr [R10 - 34h], XMM4
    MOVAPS XMM0, XMM1
    MOVSS dword ptr [R10 - 38h], XMM5
    MULSS XMM0, dword ptr [RAX + 20h]
    MOVAPS XMM5, XMM7
    MULSS XMM5, dword ptr [RAX + 4]
    ADDSS XMM6, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 30h]
    ADDSS XMM6, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 14h]
    MOVAPS XMM4, XMM7
    MULSS XMM4, dword ptr [RAX + 8]
    ADDSS XMM5, XMM0
    MULSS XMM7, dword ptr [RAX + 0Ch]
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 24h]
    ADDSS XMM5, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 34h]
    ADDSS XMM5, XMM0
    MOVAPS XMM0, XMM2
    MULSS XMM0, dword ptr [RAX + 18h]
    MULSS XMM2, dword ptr [RAX + 1Ch]
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, dword ptr [RAX + 28h]
    MULSS XMM1, dword ptr [RAX + 2Ch]
    ADDSS XMM7, XMM2
    ADDSS XMM4, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [RAX + 38h]
    MULSS XMM3, dword ptr [RAX + 3Ch]
    ADDSS XMM7, XMM1
    MOVSS XMM1, dword ptr [R10 - 4]
    ADDSS XMM4, XMM0
    MOVSS XMM0, dword ptr [RAX + 10h]
    MULSS XMM1, dword ptr [RCX]
    MULSS XMM0, dword ptr [R10 - 8]
    ADDSS XMM7, XMM3
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 20h]
    MULSS XMM0, dword ptr [R10 - 0Ch]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RAX + 30h]
    ; MOV EAX, [EBP + 0Ch]
    MOV RAX, R9

    MULSS XMM0, dword ptr [R10 - 10h]
    MOVSS dword ptr [RAX + 30h], XMM6
    ADDSS XMM1, XMM0
    MOVSS dword ptr [RAX + 34h], XMM5
    MOVSS XMM0, dword ptr [R10 - 14h]
    MOVSS dword ptr [RAX + 4], XMM0
    MOVSS XMM0, dword ptr [R10 - 18h]
    MOVSS dword ptr [RAX + 8], XMM0
    MOVSS XMM0, dword ptr [R10 - 1Ch]
    MOVSS dword ptr [RAX + 0Ch], XMM0
    MOVSS XMM0, dword ptr [R10 - 20h]
    MOVSS dword ptr [RAX + 10h], XMM0
    MOVSS XMM0, dword ptr [R10 - 24h]
    MOVSS dword ptr [RAX + 14h], XMM0
    MOVSS XMM0, dword ptr [R10 - 28h]
    MOVSS dword ptr [RAX + 18h], XMM0
    ; MOVSS XMM0, dword ptr [EBP + 8]
    MOVSS XMM0, dword ptr [R11]

    MOVSS dword ptr [RAX + 1Ch], XMM0
    MOVSS XMM0, dword ptr [R10 - 2Ch]
    MOVSS dword ptr [RAX + 20h], XMM0
    MOVSS XMM0, dword ptr [R10 - 30h]
    MOVSS dword ptr [RAX + 24h], XMM0
    MOVSS XMM0, dword ptr [R10 - 34h]
    MOVSS dword ptr [RAX + 28h], XMM0
    MOVSS XMM0, dword ptr [R10 - 38h]
    MOVSS dword ptr [RAX], XMM1
    MOVSS dword ptr [RAX + 2Ch], XMM0
    MOVSS dword ptr [RAX + 38h], XMM4
    MOVSS dword ptr [RAX + 3Ch], XMM7
    ; MOV ESP, EBP
    ; POP EBP
    ; RET 8

    MOVDQA XMM6, xmmword ptr [RSP]
    MOVDQA XMM7, xmmword ptr [RSP + 10h]
    ADD RSP, 68h
    RET
MonAsm_MatrixMul_9862575 ENDP

; void __cdecl AngleMatrix(const QAngle* angles, matrix3x4_t* matrix)
MonAsm_AngleMatrix_9862575 PROC PUBLIC FRAME
    ; PUSH EBP
    ; MOV EBP, ESP
    ; SUB ESP, 20h

    ; x86:
    ; [ESP + 00-18h] : stack space
    ; [ESP + 20h]    : EBP
    ; [ESP + 24h]    : return address
    ; [ESP + 28h]    : angles (EBP + 8)
    ; [ESP + 2Ch]    : matrix (EBP + Ch)

    LEA R10, [RSP + 28h] ; similar to EBP (2Ch = 8+32+4)

    SUB RSP, 28h
    .ALLOCSTACK 28h
    MOVDQA xmmword ptr [RSP], XMM6
    MOVDQA xmmword ptr [RSP + 10h], XMM7
    .ENDPROLOG

    ; MOV ECX, [EBP + 8]    ; ECX would have angles (RCX already does)

    LEA RAX, [R10 - 14h]
    MOVSS XMM1, dword ptr [DEG2RAD_MUL_F]
    ; MOV [EBP - 0Ch], EAX ; [EBP-0Ch] would point to [EBP-14h]
    ; LEA EAX, [EBP - 18h] ; EAX would point to [EBP-18h]
    ; MOV [EBP - 10h], EAX ; [EBP-10h] would point to [EBP-18h]
    MOVSS XMM0, dword ptr [RCX + 4]
    MULSS XMM0, XMM1
    MOVSS dword ptr [R10 - 8], XMM0
    FLD dword ptr [R10 - 8]
    FSINCOS
    ; MOV EDX, [EBP - 0Ch] ; EDX would point to [EBP-14h]
    ; MOV EAX, [EBP - 10h] ; EAX would point to [EBP-18h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10-14h]
    FSTP dword ptr [R10-18h]

    MOVSS XMM0, dword ptr [RCX]
    ; LEA EAX, [EBP + 8] ; EAX would point to the slot which had angles
    MULSS XMM0, XMM1
    ; MOV [EBP - 0Ch], EAX ; [EBP-0Ch] would point to [EBP+8]
    ; LEA EAX, [EBP - 1Ch] ; EAX would point to [EBP-1Ch]
    ; MOV [EBP - 8], EAX   ; [EBP-8] would point to [EBP-1Ch]
    MOVSS dword ptr [R10 - 10h], XMM0
    FLD dword ptr [R10 - 10h]
    FSINCOS
    ; MOV EDX, [EBP - 0Ch] ; EDX would point to [EBP+8]
    ; MOV EAX, [EBP - 8]   ; EAX would point to [EBP-1Ch]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 - 0Ch] ; pointer spill, we use [R10-0Ch] instead of [EBP+8]
    FSTP dword ptr [R10 - 1Ch]

    MOVSS XMM0, dword ptr [RCX + 8]
    ; LEA EAX, [EBP - 4] ; EAX would point to [EBP-4]
    MULSS XMM0, XMM1
    ; MOV [EBP - 0Ch], EAX ; [EBP-0Ch] would point to [EBP-4]
    ; LEA EAX, [EBP - 20h] ; EAX would point to [EBP-20h]
    ; MOV [EBP - 8], EAX   ; [EBP-8] would point to [EBP-20h]
    MOVSS dword ptr [R10 - 10h], XMM0
    FLD dword ptr [R10 - 10h]
    FSINCOS
    ; MOV EDX, [EBP - 0Ch] ; EDX would point to [EBP-4]
    ; MOV EAX, [EBP - 8]   ; EAX would point to [EBP-20h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 - 4]
    FSTP dword ptr [R10 - 20h]

    ; MOV EAX, [EBP + 0Ch] ; EAX would point to matrix
    MOV RAX, RDX

    MOVSS XMM1, dword ptr [R10 - 14h]
    ; MOVSS XMM0, dword ptr [EBP + 8]
    MOVSS XMM0, dword ptr [R10 - 0Ch]

    MOVSS XMM3, dword ptr [R10 - 18h]
    MOVSS XMM7, dword ptr [R10 - 1Ch]
    MOVSS XMM2, dword ptr [R10 - 20h]
    MULSS XMM0, XMM1
    MOVAPS XMM4, XMM2
    MOV dword ptr [RAX + 0Ch], 0

    MOVSS XMM6, dword ptr [R10 - 4]
    MOVSS XMM5, dword ptr [R10 - 4]
    MOVSS dword ptr [RAX], XMM0
    ; MOVSS XMM0, dword ptr [EBP + 8]
    MOVSS XMM0, dword ptr [R10 - 0Ch]

    MULSS XMM0, XMM3
    MOV dword ptr [RAX + 1Ch], 0
    MULSS XMM4, XMM1
    MOV dword ptr [RAX + 2Ch], 0
    MOVSS dword ptr [RAX + 10h], XMM0
    MOVAPS XMM0, XMM7
    XORPS XMM0, xmmword ptr [SIGNMASK_16F]
    MOVSS dword ptr [RAX + 20h], XMM0
    MOVAPS XMM0, XMM4
    MULSS XMM0, XMM7
    MULSS XMM6, XMM3
    MULSS XMM5, XMM1
    MOVAPS XMM1, XMM2
    ; MULSS XMM2, dword ptr [EBP + 8]
    MULSS XMM2, dword ptr [R10 - 0Ch]

    SUBSS XMM0, XMM6
    MULSS XMM1, XMM3
    MULSS XMM6, XMM7
    MOVSS dword ptr [RAX + 4], XMM0
    MOVAPS XMM0, XMM1
    MULSS XMM0, XMM7
    SUBSS XMM6, XMM4
    MOVSS dword ptr [RAX + 24h], XMM2
    ADDSS XMM0, XMM5
    MULSS XMM5, XMM7
    MOVSS dword ptr [RAX + 18h], XMM6
    ADDSS XMM5, XMM1
    MOVSS dword ptr [RAX + 14h], XMM0
    MOVSS XMM0, dword ptr [R10 - 4]
    ; MULSS XMM0, dword ptr [EBP + 8]
    MULSS XMM0, dword ptr [R10 - 0Ch]

    MOVSS dword ptr [RAX + 8], XMM5
    MOVSS dword ptr [RAX + 28h], XMM0
    ; MOV ESP, EBP
    ; POP EBP

    MOVDQA XMM6, xmmword ptr [RSP]
    MOVDQA XMM7, xmmword ptr [RSP + 10h]
    ADD RSP, 28h
    RET
MonAsm_AngleMatrix_9862575 ENDP

; void __cdecl AngleVectors(const QAngle* angles, Vector* f, Vector* r, Vector* u)
MonAsm_AngleVectors_9862575 PROC PUBLIC FRAME
    ; PUSH EBP
    ; MOV EBP, ESP
    ; SUB ESP, 20h

    ; x86:
    ; [ESP + 00-1Ch] : 32 bytes of stack space
    ; [ESP + 0x1Ch]  : EBP (and EBP points here)  ; TODO I need to fix this (i thought it pointed to stack space)
    ; [ESP + 0x20h]  : return address (EBP + 4)
    ; [ESP + 0x24h]  : angles ptr     (EBP + 8)
    ; [ESP + 0x28h]  : f ptr          (EBP + Ch)
    ; [ESP + 0x2Ch]  : r ptr          (EBP + 10h)
    ; [ESP + 0x30h]  : u ptr          (EBP + 14h)

    LEA R10, [RSP + 28h] ; top!! of the shadow space (same as EBP)
    ; RCX : angles
    ; RDX : f
    ; R8  : r
    ; R9  : u

    SUB RSP, 28h
    .ALLOCSTACK 28h
    MOVDQA xmmword ptr [RSP], XMM6
    MOVDQA xmmword ptr [RSP + 10h], XMM7
    .ENDPROLOG

    MOV R11, RDX ; save f ptr

    ; MOV ECX, [EBP + 8] ; ECX would have angles (we already do)
    ; LEA EAX, [EBP - 10h] ; EAX would point to [EBP - 10h]
    MOVSS XMM1, dword ptr [DEG2RAD_MUL_F]
    ; MOV [EBP - 8], EAX ; [EBP-8] would point to [EBP-10h]
    ; LEA EAX, [EBP - 14h] ; EAX would point to [EBP-14h]
    ; MOV [EBP - 0Ch], EAX  ; [EBP-0Ch] would point to [EBP-14h]
    MOVSS XMM0, dword ptr [RCX + 4]
    MULSS XMM0, XMM1
    MOVSS dword ptr [R10 - 4], XMM0
    FLD dword ptr [R10 - 4]
    FSINCOS
    ; MOV EDX, [EBP - 8] ; EDX would point to [EBP-10h]
    ; MOV EAX, [EBP - 0Ch] ; EAX would point to [EBP-14h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 - 10h]
    FSTP dword ptr [R10 - 14h]

    MOVSS XMM0, dword ptr [RCX]
    ; LEA EAX, [EBP - 18h] ; EAX would point to [EBP-18h]
    MULSS XMM0, XMM1
    ; MOV [EBP - 8], EAX ; [EBP-8] would point to [EBP-18h]
    ; LEA EAX, [EBP + 8] ; EAX would point to the angles ptr slot
    ; MOV [EBP - 4], EAX ; [EBP - 4] would point to the angles ptr slot
    MOVSS dword ptr [R10 - 0Ch], XMM0
    FLD dword ptr [R10 - 0Ch]
    FSINCOS
    ; MOV EDX, [EBP - 8] ; EDX would point to [EBP-18h]
    ; MOV EAX, [EBP - 4] ; EAX would point to the angles ptr slot
    ; FSTP dword ptr [EDX]
    FSTP dword ptr [R10 - 18h]
    FSTP dword ptr [R10 - 8] ; pointer spill, we use [R10-8] instead of [EBP+8]

    MOVSS XMM0, dword ptr [RCX + 8]
    ; LEA EAX, [EBP - 1Ch] ; EAX would point to [EBP-1Ch]
    MULSS XMM0, XMM1
    ; MOV [EBP - 8], EAX   ; [EBP-8] would point to [EBP-1Ch]
    ; LEA EAX, [EBP - 20h] ; EAX would point to [EBP-20h]
    ; MOV [EBP - 4], EAX   ; [EBP-4] would point to [EBP-20h]
    MOVSS dword ptr [R10 - 0Ch], XMM0
    FLD dword ptr [R10 - 0Ch]
    FSINCOS
    ; MOV EDX, [EBP - 8] ; EDX would point to [EBP-1Ch]
    ; MOV EAX, [EBP - 4] ; EAX would point to [EBP-20h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 - 1Ch]
    FSTP dword ptr [R10 - 20h]

    ; MOV EAX, [EBP + 0Ch] ; f ptr
    MOV RAX, RDX

    MOVSS XMM6, dword ptr [R10 - 10h]
    MOVSS XMM7, dword ptr [R10 - 14h]
    MOVSS XMM5, dword ptr [R10 - 18h]
    ; MOVSS XMM1, dword ptr [EBP + 8]
    MOVSS XMM1, dword ptr [R10 - 8]


    TEST RAX, RAX
    JE short no_f
    MOVAPS XMM0, XMM5
    MULSS XMM0, XMM6
    MOVSS dword ptr [RAX], XMM0
    MOVAPS XMM0, XMM5
    MULSS XMM0, XMM7
    MOVSS dword ptr [RAX + 4], XMM0
    MOVAPS XMM0, XMM1
    XORPS XMM0, xmmword ptr [SIGNMASK_16F]
    MOVSS dword ptr [RAX + 8], XMM0
no_f:
    ; MOV EAX, [EBP + 10h] ; r ptr
    MOV RAX, R8

    MOVSS XMM3, dword ptr [R10 - 1Ch]
    MOVSS XMM4, dword ptr [R10 - 20h]
    TEST RAX, RAX
    JE short no_r
    MOVAPS XMM2, XMM4
    MULSS XMM2, XMM1
    MOVAPS XMM1, XMM3
    MULSS XMM1, XMM7
    MOVAPS XMM0, XMM2
    MULSS XMM2, XMM7
    MULSS XMM0, XMM6
    SUBSS XMM1, XMM0
    MOVAPS XMM0, XMM3
    MULSS XMM0, dword ptr [NEG1_F]
    MULSS XMM0, XMM6
    MOVSS dword ptr [RAX], XMM1
    ; MOVSS XMM1, dword ptr [EBP + 8]
    MOVSS XMM1, dword ptr [R10 - 8]

    SUBSS XMM0, XMM2
    MOVSS dword ptr [RAX + 4], XMM0
    MOVAPS XMM0, XMM4
    MULSS XMM0, dword ptr [NEG1_F]
    MULSS XMM0, XMM5
    MOVSS dword ptr [RAX + 8], XMM0
no_r:
    ; MOV EAX, [EBP + 14h] ; u ptr
    MOV RAX, R9

    TEST RAX, RAX
    JE short no_u
    MOVAPS XMM2, XMM3
    MOVAPS XMM0, XMM4
    MULSS XMM2, XMM1
    MULSS XMM0, XMM7
    MOVAPS XMM1, XMM2
    MULSS XMM4, XMM6
    MULSS XMM1, XMM6
    MULSS XMM2, XMM7
    ADDSS XMM1, XMM0
    MULSS XMM3, XMM5
    SUBSS XMM2, XMM4
    MOVSS dword ptr [RAX + 8], XMM3
    MOVSS dword ptr [RAX], XMM1
    MOVSS dword ptr [RAX + 4], XMM2
no_u:
    ; MOV ESP, EBP
    ; POP EBP
    MOVDQA XMM6, xmmword ptr [RSP]
    MOVDQA XMM7, xmmword ptr [RSP + 10h]
    ADD RSP, 28h
    RET
MonAsm_AngleVectors_9862575 ENDP

; Vector* __thiscall VMatrix::operator*(VMatrix *this,Vector *__return_storage_ptr__,Vector *vVec)
MonAsm_MatrixMulVector_9862575 PROC PUBLIC FRAME
    ; MOV EDX, [ESP + 8] ; in vec
    ; MOV EAX, [ESP + 4] ; out vec

    SUB RSP, 18h
    .ALLOCSTACK 18h
    MOVDQA xmmword ptr [RSP], XMM6
    .ENDPROLOG

    MOV RDX, R9
    MOV RAX, R8

    MOVSS XMM4, dword ptr [RDX + Vector.x]
    MOVSS XMM5, dword ptr [RDX + Vector.y]
    MOVAPS XMM0, XMM4
    MOVSS XMM6, dword ptr [RDX + Vector.z]
    MULSS XMM0, dword ptr [RCX]
    MOVSS XMM3, dword ptr [RCX + 4]
    MOVSS XMM2, dword ptr [RCX + 14h]
    MULSS XMM3, XMM5
    MOVSS XMM1, dword ptr [RCX + 24h]
    MULSS XMM2, XMM5
    ADDSS XMM3, XMM0
    MULSS XMM1, XMM5
    MOVSS XMM0, dword ptr [RCX + 8]
    MULSS XMM0, XMM6
    ADDSS XMM3, XMM0
    MOVSS XMM0, dword ptr [RCX + 10h]
    MULSS XMM0, XMM4
    ADDSS XMM2, XMM0
    MOVSS XMM0, dword ptr [RCX + 18h]
    ADDSS XMM3, dword ptr [RCX + 0Ch]
    MULSS XMM0, XMM6
    ADDSS XMM2, XMM0
    MOVSS dword ptr [RAX + Vector.x], XMM3
    MOVSS XMM0, dword ptr [RCX + 20h]
    MULSS XMM0, XMM4
    ADDSS XMM2, dword ptr [RCX + 1Ch]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RCX + 28h]
    MULSS XMM0, XMM6
    MOVSS dword ptr [RAX + Vector.y], XMM2
    ADDSS XMM1, XMM0
    ADDSS XMM1, dword ptr [RCX + 2Ch]
    MOVSS dword ptr [RAX + Vector.z], XMM1
    ; RET 8
    MOVDQA XMM6, xmmword ptr [RSP]
    ADD RSP, 18h
    RET
MonAsm_MatrixMulVector_9862575 ENDP

; void __cdecl MonAsm_PosAndNormToPlane(const mon::Vector& pos, const mon::Vector& dir, mon::VPlane& out)
MonAsm_PosAndNormToPlane_9862575 PROC PUBLIC
    ; MOV ECX, [ESP + 12] ; plane
    ; MOV EDX, [ESP + 8]  ; normal
    ; MOV EAX, [ESP + 4]  ; pos

    MOV RAX, RCX
    MOV RCX, R8

    FLD  dword ptr [RDX + Vector.x]
    FSTP dword ptr [RCX + VPlane.n.x]
    FLD  dword ptr [RDX + Vector.y]
    FSTP dword ptr [RCX + VPlane.n.y]
    FLD  dword ptr [RDX + Vector.z]
    FSTP dword ptr [RCX + VPlane.n.z]
    MOVSS XMM0, dword ptr [RDX + VPlane.n.x]
    MOVSS XMM1, dword ptr [RDX + VPlane.n.y]
    MULSS XMM0, dword ptr [RAX + Vector.x]
    MULSS XMM1, dword ptr [RAX + Vector.y]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RDX + VPlane.n.z]
    MULSS XMM0, dword ptr [RAX + Vector.z]
    ADDSS XMM1, XMM0
    MOVSS dword ptr [RCX + VPlane.d], XMM1
    RET
MonAsm_PosAndNormToPlane_9862575 ENDP

; bool __cdecl MonAsm_PointBehindPlane(const mon::VPlane& plane, const mon::Vector& pt)
MonAsm_PointBehindPlane_9862575 PROC PUBLIC
    ; MOV ECX, [ESP + 4] ; ecx : plane
    ; MOV EDX, [ESP + 8] ; edx : point

    ; RCX & RDX already have plane & pt
    MOVSS XMM0, dword ptr [RCX + VPlane.n.x]
    MULSS XMM0, dword ptr [RDX + Vector.x]
    MOVSS XMM1, dword ptr [RCX + VPlane.n.y]
    MULSS XMM1, dword ptr [RDX + Vector.y]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RCX + VPlane.n.z]
    MULSS XMM0, dword ptr [RDX + Vector.z]
    ADDSS XMM1, XMM0
    MOVSS XMM0, dword ptr [RCX + VPlane.d]
    COMISS XMM0, XMM1
    SETA AL
    RET
MonAsm_PointBehindPlane_9862575 ENDP

END
