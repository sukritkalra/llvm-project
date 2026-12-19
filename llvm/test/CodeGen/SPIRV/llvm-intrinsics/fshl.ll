; RUN: llc -O0 -mtriple=spirv64-unknown-unknown %s -o - | FileCheck %s --implicit-check-not=OpFunctionCall
; RUN: %if spirv-tools %{ llc -O0 -mtriple=spirv64-unknown-unknown %s -o - -filetype=obj | spirv-val %}

; llvm.fshl is expanded inline. Whatever the shift amount is, including zero,
; no emitted shift may have an amount equal to the bit width, as the result of
; such a shift is undefined in SPIR-V.

; CHECK-DAG: %[[#I32:]] = OpTypeInt 32 0
; CHECK-DAG: %[[#I16:]] = OpTypeInt 16 0
; CHECK-DAG: %[[#V2I16:]] = OpTypeVector %[[#I16]] 2
; CHECK-DAG: %[[#C1:]] = OpConstant %[[#I32]] 1{{$}}
; CHECK-DAG: %[[#C8:]] = OpConstant %[[#I32]] 8{{$}}
; CHECK-DAG: %[[#C23:]] = OpConstant %[[#I32]] 23{{$}}
; CHECK-DAG: %[[#C24:]] = OpConstant %[[#I32]] 24{{$}}
; CHECK-DAG: %[[#C31:]] = OpConstant %[[#I32]] 31{{$}}
; CHECK-DAG: %[[#CM1:]] = OpConstant %[[#I32]] 4294967295{{$}}
; CHECK-DAG: %[[#C0:]] = OpConstantNull %[[#I32]]
; CHECK-DAG: %[[#S1:]] = OpConstant %[[#I16]] 1{{$}}
; CHECK-DAG: %[[#S8:]] = OpConstant %[[#I16]] 8{{$}}
; CHECK-DAG: %[[#S15:]] = OpConstant %[[#I16]] 15{{$}}
; CHECK-DAG: %[[#SM1:]] = OpConstant %[[#I16]] 65535{{$}}
; CHECK-DAG: %[[#V1:]] = OpConstantComposite %[[#V2I16]] %[[#S1]] %[[#S1]]
; CHECK-DAG: %[[#V8:]] = OpConstantComposite %[[#V2I16]] %[[#S8]] %[[#S8]]
; CHECK-DAG: %[[#V15:]] = OpConstantComposite %[[#V2I16]] %[[#S15]] %[[#S15]]
; CHECK-DAG: %[[#VM1:]] = OpConstantComposite %[[#V2I16]] %[[#SM1]] %[[#SM1]]

; CHECK: OpFunction %[[#I32]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#I32]] %[[#X]] %[[#C8]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#I32]] %[[#Y]] %[[#C24]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#I32]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func i32 @fshl_i32_const(i32 %x, i32 %y) {
  %r = call i32 @llvm.fshl.i32(i32 %x, i32 %y, i32 8)
  ret i32 %r
}

; A zero amount must not shift %y by 32.
; CHECK: OpFunction %[[#I32]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#I32]] %[[#X]] %[[#C0]]
; CHECK: %[[#SHY1:]] = OpShiftRightLogical %[[#I32]] %[[#Y]] %[[#C1]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#I32]] %[[#SHY1]] %[[#C31]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#I32]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func i32 @fshl_i32_zero(i32 %x, i32 %y) {
  %r = call i32 @llvm.fshl.i32(i32 %x, i32 %y, i32 0)
  ret i32 %r
}

; CHECK: OpFunction %[[#I32]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Z:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#AMT:]] = OpBitwiseAnd %[[#I32]] %[[#Z]] %[[#C31]]
; CHECK: %[[#NOT:]] = OpBitwiseXor %[[#I32]] %[[#Z]] %[[#CM1]]
; CHECK: %[[#INV:]] = OpBitwiseAnd %[[#I32]] %[[#NOT]] %[[#C31]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#I32]] %[[#X]] %[[#AMT]]
; CHECK: %[[#SHY1:]] = OpShiftRightLogical %[[#I32]] %[[#Y]] %[[#C1]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#I32]] %[[#SHY1]] %[[#INV]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#I32]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func i32 @fshl_i32_var(i32 %x, i32 %y, i32 %z) {
  %r = call i32 @llvm.fshl.i32(i32 %x, i32 %y, i32 %z)
  ret i32 %r
}

; CHECK: OpFunction %[[#I16]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#I16]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#I16]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#I16]] %[[#X]] %[[#S8]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#I16]] %[[#Y]] %[[#S8]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#I16]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func i16 @fshl_i16_const(i16 %x, i16 %y) {
  %r = call i16 @llvm.fshl.i16(i16 %x, i16 %y, i16 8)
  ret i16 %r
}

; CHECK: OpFunction %[[#V2I16]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#V2I16]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#V2I16]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#V2I16]] %[[#X]] %[[#V8]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#V2I16]] %[[#Y]] %[[#V8]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#V2I16]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func <2 x i16> @fshl_v2i16_const(<2 x i16> %x, <2 x i16> %y) {
  %r = call <2 x i16> @llvm.fshl.v2i16(<2 x i16> %x, <2 x i16> %y, <2 x i16> <i16 8, i16 8>)
  ret <2 x i16> %r
}

; CHECK: OpFunction %[[#V2I16]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#V2I16]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#V2I16]]
; CHECK: %[[#Z:]] = OpFunctionParameter %[[#V2I16]]
; CHECK: %[[#AMT:]] = OpBitwiseAnd %[[#V2I16]] %[[#Z]] %[[#V15]]
; CHECK: %[[#NOT:]] = OpBitwiseXor %[[#V2I16]] %[[#Z]] %[[#VM1]]
; CHECK: %[[#INV:]] = OpBitwiseAnd %[[#V2I16]] %[[#NOT]] %[[#V15]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#V2I16]] %[[#X]] %[[#AMT]]
; CHECK: %[[#SHY1:]] = OpShiftRightLogical %[[#V2I16]] %[[#Y]] %[[#V1]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#V2I16]] %[[#SHY1]] %[[#INV]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#V2I16]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func <2 x i16> @fshl_v2i16_var(<2 x i16> %x, <2 x i16> %y, <2 x i16> %z) {
  %r = call <2 x i16> @llvm.fshl.v2i16(<2 x i16> %x, <2 x i16> %y, <2 x i16> %z)
  ret <2 x i16> %r
}

; i24 has no SPIR-V type without SPV_ALTERA_arbitrary_precision_integers and is
; widened to 32 bits, so the amount must still be reduced modulo 24.
; CHECK: OpFunction %[[#I32]]
; CHECK: %[[#X:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Y:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#Z:]] = OpFunctionParameter %[[#I32]]
; CHECK: %[[#AMT:]] = OpUMod %[[#I32]] %[[#Z]] %[[#C24]]
; CHECK: %[[#INV:]] = OpISub %[[#I32]] %[[#C23]] %[[#AMT]]
; CHECK: %[[#SHX:]] = OpShiftLeftLogical %[[#I32]] %[[#X]] %[[#AMT]]
; CHECK: %[[#SHY1:]] = OpShiftRightLogical %[[#I32]] %[[#Y]] %[[#C1]]
; CHECK: %[[#SHY:]] = OpShiftRightLogical %[[#I32]] %[[#SHY1]] %[[#INV]]
; CHECK: %[[#RES:]] = OpBitwiseOr %[[#I32]] %[[#SHX]] %[[#SHY]]
; CHECK: OpReturnValue %[[#RES]]
define spir_func i24 @fshl_i24_var(i24 %x, i24 %y, i24 %z) {
  %r = call i24 @llvm.fshl.i24(i24 %x, i24 %y, i24 %z)
  ret i24 %r
}
