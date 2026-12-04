INCLUDE math_interface.inc

.code

; To make the assembly compatible with 64 bit instructions we must make a few changes:
; - changes to non-volatile registers need additional unwind data
; * see https://learn.microsoft.com/en-us/cpp/build/x64-calling-convention?view=msvc-170
; * non-volatile: RBX, RBP, RDI, RSI, RSP, R12-R15, XMM6-XMM15
; - calling conventions are always the same (behaving kind of like __fastcall in x86)
; - stack is always cleaned up by the callee
; - function names are not mangled (yay)
;
; Note: when saving XMM6/XMM7 registers, the place where they are stored to must be 16-byte aligned.
;
; All functions here are copied from the x86 version and modified to work for x64; I keep the
; original calling conventions as comments to use as a reference for translation. Some of these
; functions use up to 32 bytes of stack space in the x86 version, so naturally we can use the
; shadow space for that instead.


; void __cdecl AngleMatrix(const QAngle* angles, matrix3x4_t* matrix)
MonAsm_AngleMatrix_5135 PROC PUBLIC

    ; SUB ESP, 20h
    ; x86:
    ; [ESP + 00-1Ch] 32 bytes of stack storage (ESP + ...)
    ; [ESP + 20h]    return address
    ; [ESP + 24h]    angles ptr
    ; [ESP + 28h]    matrix ptr

    ; x64:
    ; [RSP + 00]      return address
    ; [RSP + 08h-20h] 32 bytes of shadow space (we point to this with R10)
    ; RCX             angles ptr
    ; R9              matrix ptr (since EDX is used for other crap)
    MOV R9, RDX
    LEA R10, [RSP + 8]

    ; pointer spill - float pointer would take up multiple slots on the stack
    ; LEA ECX, [ESP + 8]   ; ECX would point to [ESP+8]
    ; MOV [ESP + 14h], ECX ; [ESP+14h] would point to [ESP+8]
    ; MOV ECX, [ESP + 24h] ; ECX would be angles ptr (RCX already is)

    FLD dword ptr [RCX + 4]
    FMUL dword ptr [DEG2RAD_MUL_F]

    ; another pointer spill
    ; LEA EAX, [ESP + 4]
    ; MOV [ESP + 18h], EAX ; [ESP+18h] would point to [ESP+4]

    FSTP dword ptr [R10 + 1Ch]
    FLD dword ptr [R10 + 1Ch]
    FSINCOS

    ; fix pointer spills
    ; MOV EDX, [ESP + 18h] ; EDX would point to [ESP+4]
    ; MOV EAX, [ESP + 14h] ; EAX would point to [ESP+8]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 + 4]
    FSTP dword ptr [R10 + 8]

    FLD dword ptr [RCX]
    LEA RDX, [R10] ; EDX would point to [ESP]
    FMUL dword ptr [DEG2RAD_MUL_F]
    ; LEA EAX, [ESP + 0Ch] ; EAX would point to [ESP+0Ch]
    ; MOV [ESP + 18h], EDX ; [ESP+18h] would point to [ESP]
    ; MOV [ESP + 1Ch], EAX ; [ESP+1Ch] would point to [ESP+0Ch]
    FSTP dword ptr [R10 + 14h]
    FLD dword ptr [R10 + 14h]
    FSINCOS
    ; MOV EDX, [ESP + 18h] ; EDX would point to [ESP]
    ; MOV EAX, [ESP + 1Ch] ; EAX would point to [ESP+0Ch]

    LEA RAX, [R10 + 0Ch]
    FSTP dword ptr [RDX]
    FSTP dword ptr [RAX]

    FLD dword ptr [RCX + 8]
    ; LEA EDX, [ESP + 10h] ; EDX would point to [ESP+10h]
    FMUL dword ptr [DEG2RAD_MUL_F]
    ; LEA EAX, [ESP + 24h] ; EAX would point to angles
    ; MOV [ESP + 18h], EDX ; [ESP+18h] would point to [ESP+10h]
    ; MOV [ESP + 1Ch], EAX ; [ESP+1Ch] would point to angles
    FSTP dword ptr [R10 + 14h]
    FLD dword ptr [R10 + 14h]
    FSINCOS
    ; MOV EDX, [ESP + 18h] ; EDX would point to [ESP+10h]
    ; MOV EAX, [ESP + 1Ch] ; EAX would point to angles, we use [R10+1Ch] instead
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 + 10h]
    FSTP dword ptr [R10 + 1Ch]

    ; MOV EAX, [ESP + 28h] ; EAX would point to matrix
    MOV RAX, R9

    FLD dword ptr [R10]
    FLD ST(0)
    FLD dword ptr [R10 + 4]
    FMUL ST(1), ST
    FXCH
    FSTP dword ptr [RAX]
    FLD ST(1)
    FLD dword ptr [R10 + 8]
    FMUL ST(1), ST
    FXCH
    FSTP dword ptr [RAX + 10h]
    FLD dword ptr [R10 + 0Ch]
    FLD ST(0)
    FCHS
    FSTP dword ptr [RAX + 20h]
    FLD dword ptr [R10 + 10h]
    FLD ST(0)
    FMUL ST, ST(4)
    FLD ST(1)
    FMUL ST, ST(4)
    ; FLD dword ptr [ESP + 24h] ; [ESP+24] is angles ptr
    FLD dword ptr [R10 + 1Ch]

    FMULP ST(6), ST
    ; FLD dword ptr [ESP + 24h]
    FLD dword ptr [R10 + 1Ch]

    FMULP ST(5), ST
    FLD ST(5)
    FMUL ST, ST(4)
    FSUB ST, ST(1)
    FSTP dword ptr [RAX + 4]
    FLD ST(4)
    FMUL ST, ST(4)
    FADD ST, ST(2)
    FSTP dword ptr [RAX + 14h]
    ; FLD dword ptr [ESP + 24h]
    FLD dword ptr [R10 + 1Ch]

    FMUL ST, ST(7)
    FSTP dword ptr [RAX + 24h]
    FXCH
    FMUL ST, ST(3)
    FADDP ST(4), ST
    FXCH ST(3)
    FSTP dword ptr [RAX + 8]
    FXCH ST(2)
    FMULP
    FSUBRP ST(2), ST
    FXCH
    FSTP dword ptr [RAX + 18h]
    FMULP
    FSTP dword ptr [RAX + 28h]
    FLDZ
    FST dword ptr [RAX + 0Ch]
    FST dword ptr [RAX + 1Ch]
    FSTP dword ptr [RAX + 2Ch]
    ; ADD ESP, 20h
    RET
MonAsm_AngleMatrix_5135 ENDP

; void __cdecl AngleVectors(const QAngle* angles, Vector* f, Vector* r, Vector* u)
MonAsm_AngleVectors_5135 PROC PUBLIC
    ; SUB ESP, 20h
    ; x86:
    ; [ESP + 00-1Ch] 32 bytes on stack
    ; [ESP + 20h]    return address
    ; [ESP + 24h]    angles ptr (this is repurposed for a float later)
    ; [ESP + 28h]    f ptr
    ; [ESP + 2Ch]    r ptr
    ; [ESP + 30h]    u ptr

    ; x64:
    ; RCX : angles ptr
    ; R11 : f ptr
    ; R8  : r ptr
    ; R9  : u ptr
    ; R10 : 32 bytes of shadow space

    MOV R11, RDX
    LEA R10, [RSP + 8]

    ; LEA ECX, [ESP + 4]
    ; MOV [ESP + 14h], ECX ; [ESP+14h] would point to [ESP+4]
    ; MOV ECX, [ESP + 24h] ; RCX already points to angles ptr
    FLD dword ptr [RCX + 4]
    ; LEA EAX, [ESP] ; EAX would point to start of stack space
    FMUL dword ptr [DEG2RAD_MUL_F]
    ; MOV [ESP + 18h], EAX ; [ESP + 18h] would point to start of stack space
    FSTP dword ptr [R10 + 1Ch]
    FLD dword ptr [R10 + 1Ch]
    FSINCOS
    ; MOV EDX, [ESP + 18h] ; EDX would point to start of stack space
    ; MOV EAX, [ESP + 14h] ; EAX would point to [ESP+4h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10]
    FSTP dword ptr [R10 + 4h]

    FLD dword ptr [RCX]
    ; LEA EDX, [ESP + 8] ; EDX would point to [ESP+8]
    FMUL dword ptr [DEG2RAD_MUL_F]

    ; LEA EAX, [ESP + 24h] ; [ESP+24h] now becomes stack space, EAX points to it
    ; MOV [ESP + 18h], EDX ; [ESP+18h] would point to [ESP+8]
    ; MOV [ESP + 1Ch], EAX ; [ESP+1Ch] would point to the dummy [ESP+24h] slot
    FSTP dword ptr [R10 + 14h]
    FLD dword ptr [R10 + 14h]
    FSINCOS
    ; MOV EDX, [ESP + 18h] ; would point to [ESP+8]
    ; MOV EAX, [ESP + 1Ch] ; EAX would point to the dummy [ESP+24h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 + 8]
    ; we keep the sin result in ST(0) for now instead of popping it off

    FLD dword ptr [RCX + 8]
    ; LEA EDX, [ESP + 0Ch] ; EDX would point to [ESP+0Ch]
    FMUL dword ptr [DEG2RAD_MUL_F]
    ; LEA EAX, [ESP + 10h] ; EAX would point to [ESP+10h]
    ; MOV [ESP + 18h], EDX ; [ESP+18h] would point to [ESP+0Ch]
    ; MOV [ESP + 1Ch], EAX ; [ESP+1Ch] would point to [ESP+10h]
    FSTP dword ptr [R10 + 14h]
    FLD dword ptr [R10 + 14h]
    FSINCOS
    ; MOV EDX, [ESP + 18h] ; EDX would point to [ESP+0Ch]
    ; MOV EAX, [ESP + 1Ch] ; EAX would point to [ESP+10h]
    ; FSTP dword ptr [EDX]
    ; FSTP dword ptr [EAX]
    FSTP dword ptr [R10 + 0Ch]
    FSTP dword ptr [R10 + 10h]

    ; [R10+14h] is not used anymore, so we store the sin(angles[1]) there
    FSTP dword ptr [R10+14h] ; would be in [ESP+24h] instead

    ; MOV EAX, [ESP + 28h] ; EAX would point to f
    MOV RAX, R11

    FLD dword ptr [R10]
    TEST RAX, RAX
    FLD dword ptr [R10 + 4]
    FLD dword ptr [R10 + 8]

    ; FLD dword ptr [ESP + 24h]
    FLD dword ptr [R10 + 14h]

    JE short no_f
    FLD ST(1)
    FMUL ST, ST(4)
    FSTP dword ptr [RAX]
    FLD ST(1)
    FMUL ST, ST(3)
    FSTP dword ptr [RAX + 4]
    FLD ST(0)
    FCHS
    FSTP dword ptr [RAX + 8]
no_f:
    ; MOV EAX, [ESP + 2Ch] ; EAX would point to r
    MOV RAX, R8

    FLD dword ptr [R10 + 0Ch]
    TEST RAX, RAX
    FLD dword ptr [R10 + 10h]
    JE short no_r
    FLD ST(0)
    FMULP ST(3), ST
    FLD ST(1)
    FMUL ST, ST(5)
    FLD ST(3)
    FMUL ST, ST(7)
    FSUBP
    FSTP dword ptr [RAX]
    FLD ST(1)
    FMUL ST, ST(6)
    FLD dword ptr [NEG1_F]
    FMUL ST(1), ST
    FXCH ST(4)
    FMUL ST, ST(6)
    FSUBP
    FSTP dword ptr [RAX + 4]
    FLD ST(0)
    FMUL ST, ST(4)
    FMULP ST(3), ST
    FXCH ST(2)
    FSTP dword ptr [RAX + 8]

    ; FLD dword ptr [ESP + 24h]
    FLD dword ptr [R10 + 14h]

    FXCH ST(2)
no_r:
    ; MOV EAX, [ESP + 30h] ; EAX would point to u
    MOV RAX, R9

    TEST RAX, RAX
    JE short no_u
    FLD ST(1)
    FMULP ST(3), ST
    FLD ST(2)
    FMUL ST, ST(6)
    FLD ST(1)
    FMUL ST, ST(6)
    FADDP
    FSTP dword ptr [RAX]
    FXCH ST(2)
    FMULP ST(4), ST
    FXCH
    FMULP ST(4), ST
    FXCH ST(2)
    FSUBRP ST(3), ST
    FXCH ST(2)
    FSTP dword ptr [RAX + 4]
    FMULP
    FSTP dword ptr [RAX + 8]
    ; ADD ESP, 20h
    RET
no_u:
    FSTP ST(5)
    FSTP ST(3)
    FSTP ST(2)
    FSTP ST(2)
    FSTP ST(0)
    FSTP ST(0)
    ; ADD ESP, 20h
    RET
MonAsm_AngleVectors_5135 ENDP

; void __cdecl MatrixInverseTR(const VMatrix* src, VMatrix* dst)
MonAsm_MatrixInverseTR_5135 PROC PUBLIC FRAME
    ; SUB ESP, 18h
    ; x86:
    ; [ESP + 00-14h] : 20 bytes of stack space
    ; [ESP + 18h]    : return address
    ; [ESP + 1Ch]    : src ptr
    ; [ESP + 20h]    : dst ptr

    ; x64:
    ; [RSP + 00-1Ch]  : shadow space for callee
    ; [RSP + 20h]     : register backup (and align stack to 16 bytes)
    ; [RSP + 28h]     : return address
    ; [RSP + 30h-4Ch] : 32 bytes of shadow space (pointed to by R10)
    ; RCX : pointer to src
    ; RDX : pointer to dst

    ; alloc shadow space for callee & register backup
    SUB RSP, 28h
    .ALLOCSTACK 28h
    .ENDPROLOG

    LEA R10, [RSP + 30h]

    ; MOV EAX, [ESP + 1Ch] ; EAX would point to src
    MOV RAX, RCX
    FLD dword ptr [RAX]

    ; PUSH ESI ; stack is not 4 bytes offset from everything I do
    ; MOV ESI, [ESP + 24h] ; ESI would point to dst, we use RDX instead
    FSTP dword ptr [RDX]
    ; LEA ECX, [ESP + 4] ; ECX would point to stack space, we use R10
    FLD dword ptr [RAX + 10h]
    FSTP dword ptr [RDX + 4]
    FLD dword ptr [RAX + 20h]
    FSTP dword ptr [RDX + 8]
    FLD dword ptr [RAX + 4]
    FSTP dword ptr [RDX + 10h]
    FLD dword ptr [RAX + 14h]
    FSTP dword ptr [RDX + 14h]
    FLD dword ptr [RAX + 24h]
    FSTP dword ptr [RDX + 18h]
    FLD dword ptr [RAX + 8]
    FSTP dword ptr [RDX + 20h]
    FLD dword ptr [RAX + 18h]
    FSTP dword ptr [RDX + 24h]
    FLD dword ptr [RAX + 28h]
    FSTP dword ptr [RDX + 28h]
    FLD dword ptr [RAX + 0Ch]
    FCHS
    ; FSTP dword ptr [ESP + 4]
    FSTP dword ptr [R10]

    FLD dword ptr [RAX + 1Ch]
    FCHS
    ; FSTP dword ptr [ESP + 8]
    FSTP dword ptr [R10 + 4]

    FLD dword ptr [RAX + 2Ch]
    ; LEA EAX, [ESP + 10h] ; EAX would point to the original [ESP + Ch]
    ; PUSH EAX ; dst param - [ESP + Ch] (stack is now 8 bytes offset)
    LEA R8, [R10 + 0Ch]

    FCHS
    ; PUSH ECX ; src2 param - stack space (stack is now 12 bytes offset)
    MOV [RSP + 20h], RDX ; backup RDX
    MOV RDX, R10

    ; FSTP dword ptr [ESP + 14h]
    FSTP dword ptr [R10 + 8]

    ; PUSH ESI ; src1 param - pointer to dst (stack is now 16 bytes offset)
    MOV RCX, [RSP + 20h]

    CALL MonAsmVector3DMultiply_5135
    
    ; restore registers
    LEA R10, [RSP + 30h]
    MOV RDX, [RSP + 20h]

    ; FLD dword ptr [ESP + 1Ch]
    FLD dword ptr [R10 + 0Ch]

    FSTP dword ptr [RDX + 0Ch]
    ; ADD ESP, 0Ch ; caller cleanup (not needed here)

    ; FLD dword ptr [ESP + 14h]
    FLD dword ptr [R10 + 10h]

    FSTP dword ptr [RDX + 1Ch]

    ; FLD dword ptr [ESP + 18h]
    FLD dword ptr [R10 + 14h]

    FSTP dword ptr [RDX + 2Ch]
    FLDZ
    FST dword ptr [RDX + 38h]
    FST dword ptr [RDX + 34h]
    FSTP dword ptr [RDX + 30h]
    FLD1
    FSTP dword ptr [RDX + 3Ch]
    ; POP ESI
    ; ADD ESP, 18h
    ADD RSP, 28h
    RET
MonAsm_MatrixInverseTR_5135 ENDP

; void __cdecl Vector3DMultiply(const VMatrix* src1, const Vector* src2, Vector* dst)
MonAsmVector3DMultiply_5135 PROC PUBLIC
    ; MOV EAX, [ESP + 8]
    ; MOV ECX, [ESP + 0Ch]
    ; SUB ESP, 18h
    ;
    ; x86:
    ; [ESP + 00-14h] : stack space
    ; [ESP + 18h]    : return address
    ; [ESP + 1Ch]    : src1 pointer
    ; [ESP + 20h]    : src2 pointer (EAX)
    ; [ESP + 24h]    : dst pointer (ECX)

    LEA R10, [RSP + 8] ; stack space
    MOV R9, RCX        ; src1 pointer
    MOV RCX, R8        ; dst pointer
    MOV RAX, RDX       ; src2 pointer

    ; the x86 code does some weird shuffling of src2, we just copy it to the stack
    ; 
    ; CMP RAX, RCX
    ; JNE short src_not_dst
    ; MOV EAX, [ESP + 0Ch] ; EAX would have garbage from [ESP+0Ch]
    ; MOV EDX, [ESP + 10h] ; EDX would have garbage from [ESP+10h]
    ; MOV [ESP + 0Ch], EAX ; noop
    ; MOV EAX, [ESP + 14h] ; EAX would have garbage from [ESP+14h]
    ; MOV [ESP + 14h], EAX ; noop
    ; MOV [ESP + 10h], EDX ; noop
    ; LEA EAX, [ESP + 0Ch] ; EAX would point to [ESP+0Ch]
; src_not_dst:
    ; MOV EDX, [EAX] ; EDX would have (int)src2.x
    ; MOV [ESP], EDX ; [ESP] would have src2.x
    ; MOV EDX, [EAX + 4] ; EDX would have (int)src2.y
    ; MOV EAX, [EAX + 8] ; EAX would have (int)src2.z
    ; MOV [ESP + 8], EAX ; [ESP+8] would have src2.z
    
    ; copy src2 to the stack
    MOV EDX, dword ptr [RAX]
    MOV dword ptr [R10], EDX
    MOV EDX, dword ptr [RAX + 4]
    MOV dword ptr [R10 + 4], EDX
    MOV EDX, dword ptr [RAX + 8]
    MOV dword ptr [R10 + 8], EDX

    ; MOV EAX, [ESP + 1Ch] ; EAX would have src1 pointer
    MOV RAX, R9

    FLD dword ptr [RAX + 4]
    ; MOV [ESP + 4], EDX ; [ESP+4] would have src2.y
    FLD dword ptr [R10 + 4]
    FMUL ST(1), ST
    FLD dword ptr [RAX + 8]
    FLD dword ptr [R10 + 8]
    FMUL ST(1), ST
    FXCH ST(3)
    FADDP
    FLD dword ptr [RAX]
    FLD dword ptr [R10]
    FMUL ST(1), ST
    FXCH ST(2)
    FADDP
    FSTP dword ptr [RCX]
    FLD dword ptr [RAX + 10h]
    FMUL ST, ST(1)
    FLD dword ptr [RAX + 14h]
    FMUL ST, ST(3)
    FADDP
    FLD dword ptr [RAX + 18h]
    FMUL ST, ST(4)
    FADDP
    FSTP dword ptr [RCX + 4]
    FMUL dword ptr [RAX + 20h]
    FLD dword ptr [RAX + 24h]
    FMULP ST(2), ST
    FADDP
    FLD dword ptr [RAX + 28h]
    FMULP ST(2), ST
    FADDP
    FSTP dword ptr [RCX + 8]
    ; ADD ESP, 18h
    RET
MonAsmVector3DMultiply_5135 ENDP

; void __thiscall VMatrix::MatrixMul(VMatrix *this, VMatrix *vm, VMatrix *out)
MonAsm_MatrixMul_5135 PROC PUBLIC FRAME
    ; SUB ESP, 20h
    ;
    ; x86:
    ; [ESP + 00-1Ch] : stack space
    ; [ESP + 20h]    : return address
    ; [ESP + 24h]    : vm
    ; [ESP + 28h]    : out
    ; ECX            : this

    ; this function reuses vm but I am getting lazy so it gets proper dedicated stack space
    SUB RSP, 30h
    .ALLOCSTACK 30h
    .ENDPROLOG

    LEA R10, [RSP + 8]
    ; RCX : this
    ; RDX : dummy
    ; R8  : vm
    ; R9  : out


    ; MOV EAX, [ESP + 24h]
    MOV RAX, R8

    FLD dword ptr [RAX + 24h]
    FMUL dword ptr [RCX + 8]
    FLD dword ptr [RAX + 14h]
    FMUL dword ptr [RCX + 4]
    FADDP
    FLD dword ptr [RCX + 0Ch]
    FMUL dword ptr [RAX + 34h]
    FADDP
    FLD dword ptr [RAX + 4]
    FMUL dword ptr [RCX]
    FADDP
    FLD dword ptr [RAX + 18h]
    FMUL dword ptr [RCX + 4]
    FLD dword ptr [RAX + 28h]
    FMUL dword ptr [RCX + 8]
    FADDP
    FLD dword ptr [RCX]
    FMUL dword ptr [RAX + 8]
    FADDP
    FLD dword ptr [RAX + 38h]
    FMUL dword ptr [RCX + 0Ch]
    FADDP
    FLD dword ptr [RAX + 3Ch]
    FMUL dword ptr [RCX + 0Ch]
    FLD dword ptr [RAX + 1Ch]
    FMUL dword ptr [RCX + 4]
    FADDP
    FLD dword ptr [RAX + 2Ch]
    FMUL dword ptr [RCX + 8]
    FADDP
    FLD dword ptr [RAX + 0Ch]
    FMUL dword ptr [RCX]
    FADDP
    FLD dword ptr [RAX + 20h]
    FMUL dword ptr [RCX + 18h]
    FLD dword ptr [RAX + 10h]
    FMUL dword ptr [RCX + 14h]
    FADDP
    FLD dword ptr [RCX + 10h]
    FMUL dword ptr [RAX]
    FADDP
    FLD dword ptr [RCX + 1Ch]
    FMUL dword ptr [RAX + 30h]
    FADDP
    FLD dword ptr [RAX + 24h]
    FMUL dword ptr [RCX + 18h]
    FLD dword ptr [RAX + 14h]
    FMUL dword ptr [RCX + 14h]
    FADDP
    FLD dword ptr [RCX + 1Ch]
    FMUL dword ptr [RAX + 34h]
    FADDP
    FLD dword ptr [RAX + 4]
    FMUL dword ptr [RCX + 10h]
    FADDP
    FLD dword ptr [RAX + 18h]
    FMUL dword ptr [RCX + 14h]
    FLD dword ptr [RCX + 10h]
    FMUL dword ptr [RAX + 8]
    FADDP
    FLD dword ptr [RAX + 28h]
    FMUL dword ptr [RCX + 18h]
    FADDP
    FLD dword ptr [RAX + 38h]
    FMUL dword ptr [RCX + 1Ch]
    FADDP
    FLD dword ptr [RAX + 3Ch]
    FMUL dword ptr [RCX + 1Ch]
    FLD dword ptr [RAX + 1Ch]
    FMUL dword ptr [RCX + 14h]
    FADDP
    FLD dword ptr [RAX + 2Ch]
    FMUL dword ptr [RCX + 18h]
    FADDP
    FLD dword ptr [RAX + 0Ch]
    FMUL dword ptr [RCX + 10h]
    FADDP
    FSTP dword ptr [R10 + 24h]
    FLD dword ptr [RAX]
    FMUL dword ptr [RCX + 20h]
    FLD dword ptr [RAX + 10h]
    FMUL dword ptr [RCX + 24h]
    FADDP
    FLD dword ptr [RCX + 2Ch]
    FMUL dword ptr [RAX + 30h]
    FADDP
    FLD dword ptr [RAX + 20h]
    FMUL dword ptr [RCX + 28h]
    FADDP
    FSTP dword ptr [R10]
    FLD dword ptr [RAX + 14h]
    FMUL dword ptr [RCX + 24h]
    FLD dword ptr [RCX + 2Ch]
    FMUL dword ptr [RAX + 34h]
    FADDP
    FLD dword ptr [RAX + 24h]
    FMUL dword ptr [RCX + 28h]
    FADDP
    FLD dword ptr [RAX + 4]
    FMUL dword ptr [RCX + 20h]
    FADDP
    FSTP dword ptr [R10 + 4]
    FLD dword ptr [RAX + 18h]
    FMUL dword ptr [RCX + 24h]
    FLD dword ptr [RCX + 2Ch]
    FMUL dword ptr [RAX + 38h]
    FADDP
    FLD dword ptr [RCX + 28h]
    FMUL dword ptr [RAX + 28h]
    FADDP
    FLD dword ptr [RCX + 20h]
    FMUL dword ptr [RAX + 8]
    FADDP
    FSTP dword ptr [R10 + 8]
    FLD dword ptr [RAX + 1Ch]
    FMUL dword ptr [RCX + 24h]
    FLD dword ptr [RCX + 2Ch]
    FMUL dword ptr [RAX + 3Ch]
    FADDP
    FLD dword ptr [RCX + 28h]
    FMUL dword ptr [RAX + 2Ch]
    FADDP
    FLD dword ptr [RAX + 0Ch]
    FMUL dword ptr [RCX + 20h]
    FADDP
    FSTP dword ptr [R10 + 0Ch]
    FLD dword ptr [RAX]
    FMUL dword ptr [RCX + 30h]
    FLD dword ptr [RCX + 3Ch]
    FMUL dword ptr [RAX + 30h]
    FADDP
    FLD dword ptr [RAX + 10h]
    FMUL dword ptr [RCX + 34h]
    FADDP
    FLD dword ptr [RAX + 20h]
    FMUL dword ptr [RCX + 38h]
    FADDP
    FSTP dword ptr [R10 + 10h]
    FLD dword ptr [RCX + 3Ch]
    FMUL dword ptr [RAX + 34h]
    FLD dword ptr [RAX + 14h]
    FMUL dword ptr [RCX + 34h]
    FADDP
    FLD dword ptr [RAX + 4]
    FMUL dword ptr [RCX + 30h]
    FADDP
    FLD dword ptr [RAX + 24h]
    FMUL dword ptr [RCX + 38h]
    FADDP
    FSTP dword ptr [R10 + 14h]
    FLD dword ptr [RAX + 18h]
    FMUL dword ptr [RCX + 34h]
    FLD dword ptr [RCX + 3Ch]
    FMUL dword ptr [RAX + 38h]
    FADDP
    FLD dword ptr [RCX + 38h]
    FMUL dword ptr [RAX + 28h]
    FADDP
    FLD dword ptr [RCX + 30h]
    FMUL dword ptr [RAX + 8]
    FADDP
    FSTP dword ptr [R10 + 18h]
    FLD dword ptr [RAX + 1Ch]
    FMUL dword ptr [RCX + 34h]
    FLD dword ptr [RCX + 3Ch]
    FMUL dword ptr [RAX + 3Ch]
    FADDP
    FLD dword ptr [RCX + 38h]
    FMUL dword ptr [RAX + 2Ch]
    FADDP
    FLD dword ptr [RAX + 0Ch]
    FMUL dword ptr [RCX + 30h]
    FADDP
    FSTP dword ptr [R10 + 1Ch]
    FLD dword ptr [RAX + 20h]
    FMUL dword ptr [RCX + 8]
    FLD dword ptr [RAX + 10h]
    FMUL dword ptr [RCX + 4]
    FADDP
    FLD dword ptr [RAX]
    FMUL dword ptr [RCX]
    FADDP
    FLD dword ptr [RCX + 0Ch]
    FMUL dword ptr [RAX + 30h]

    ; MOV EAX, [ESP + 28h] ; EAX would point to out
    MOV RAX, R9

    FADDP
    FSTP dword ptr [RAX]
    FXCH ST(5)
    FSTP dword ptr [RAX + 4]
    FXCH ST(3)
    FSTP dword ptr [RAX + 8]
    FXCH
    FSTP dword ptr [RAX + 0Ch]
    FSTP dword ptr [RAX + 10h]
    FSTP dword ptr [RAX + 14h]
    FSTP dword ptr [RAX + 18h]
    FLD dword ptr [R10 + 24h]
    FSTP dword ptr [RAX + 1Ch]
    FLD dword ptr [R10]
    FSTP dword ptr [RAX + 20h]
    FLD dword ptr [R10 + 4]
    FSTP dword ptr [RAX + 24h]
    FLD dword ptr [R10 + 8]
    FSTP dword ptr [RAX + 28h]
    FLD dword ptr [R10 + 0Ch]
    FSTP dword ptr [RAX + 2Ch]
    FLD dword ptr [R10 + 10h]
    FSTP dword ptr [RAX + 30h]
    FLD dword ptr [R10 + 14h]
    FSTP dword ptr [RAX + 34h]
    FLD dword ptr [R10 + 18h]
    FSTP dword ptr [RAX + 38h]
    FLD dword ptr [R10 + 1Ch]
    FSTP dword ptr [RAX + 3Ch]
    ; ADD ESP, 20h
    ; RET 8
    ADD RSP, 30h
    RET
MonAsm_MatrixMul_5135 ENDP

; Vector* __thiscall VMatrix::operator*(VMatrix *this,Vector *__return_storage_ptr__,Vector *vVec)
MonAsm_MatrixMulVector_5135 PROC PUBLIC

    ; MOV EDX, [ESP + 8]
    MOV RDX, R9

    FLD dword ptr [RCX + 4]
    FMUL dword ptr [RDX + 4]

    ; MOV EAX, [ESP + 4]
    MOV RAX, R8

    FLD dword ptr [RCX + 8]
    FMUL dword ptr [RDX + 8]
    FADDP
    FLD dword ptr [RDX]
    FMUL dword ptr [RCX]
    FADDP
    FADD dword ptr [RCX + 0Ch]
    FSTP dword ptr [RAX]
    FLD dword ptr [RCX + 14h]
    FMUL dword ptr [RDX + 4]
    FLD dword ptr [RCX + 10h]
    FMUL dword ptr [RDX]
    FADDP
    FLD dword ptr [RCX + 18h]
    FMUL dword ptr [RDX + 8]
    FADDP
    FADD dword ptr [RCX + 1Ch]
    FSTP dword ptr [RAX + 4]
    FLD dword ptr [RCX + 24h]
    FMUL dword ptr [RDX + 4]
    FLD dword ptr [RCX + 20h]
    FMUL dword ptr [RDX]
    FADDP
    FLD dword ptr [RCX + 28h]
    FMUL dword ptr [RDX + 8]
    FADDP
    FADD dword ptr [RCX + 2Ch]
    FSTP dword ptr [RAX + 8]
    RET
MonAsm_MatrixMulVector_5135 ENDP

; void __cdecl MonAsm_PosAndNormToPlane(const mon::Vector& pos, const mon::Vector& dir, mon::VPlane& out)
MonAsm_PosAndNormToPlane_5135 PROC PUBLIC
    ; MOV ECX, [ESP + 12] ; ecx : plane
    ; MOV EDX, [ESP + 8]  ; edx : normal
    ; MOV EAX, [ESP + 4]  ; eax : pos

    MOV RAX, RCX ; pos
    MOV RCX, R8  ; plane
    ; RDX already has normal

    FLD  dword ptr [RAX + Vector.z]
    FMUL dword ptr [RDX + Vector.z]
    FLD  dword ptr [RAX + Vector.y]
    FMUL dword ptr [RDX + Vector.y]
    FADDP
    FLD  dword ptr [RAX + Vector.x]
    FMUL dword ptr [RDX + Vector.x]
    FADDP
    FSTP dword ptr [RCX + VPlane.d]
    FLD  dword ptr [RDX + Vector.x]
    FSTP dword ptr [RCX + VPlane.n.x]
    FLD  dword ptr [RDX + Vector.y]
    FSTP dword ptr [RCX + VPlane.n.y]
    FLD  dword ptr [RDX + Vector.z]
    FSTP dword ptr [RCX + VPlane.n.z]
    RET
MonAsm_PosAndNormToPlane_5135 ENDP

; bool __cdecl MonAsm_PointBehindPlane(const mon::VPlane& plane, const mon::Vector& pt)
MonAsm_PointBehindPlane_5135 PROC PUBLIC
    ; MOV ECX, [ESP + 4] ; plane
    ; MOV EDX, [ESP + 8] ; point

    ; RCX & RDX already contain the plane & pt
    FLD   dword ptr [RCX + VPlane.n.z]
    FMUL  dword ptr [RDX + Vector.z]
    FLD   dword ptr [RCX + VPlane.n.y]
    FMUL  dword ptr [RDX + Vector.y]
    FADDP
    FLD   dword ptr [RCX + VPlane.n.x]
    FMUL  dword ptr [RDX + Vector.x]
    FADDP
    FCOMP dword ptr [RCX + VPlane.d]
    FNSTSW ax
    TEST   ah, 5
    SETNP  al
    RET
MonAsm_PointBehindPlane_5135 ENDP

END
