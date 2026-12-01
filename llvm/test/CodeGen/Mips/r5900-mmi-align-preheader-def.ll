; RUN: opt -mtriple=mips64r5900el-ps2-elf -mcpu=r5900 -mips-mmi-align-disable=false -passes='mips-mmi-align,verify' -S %s | FileCheck %s

; The start of the access is defined in the preheader. The alignment check
; goes before the preheader, where that value does not exist, so the loop
; is left alone.

; CHECK-LABEL: @start_defined_in_preheader
; CHECK-NOT: mmi.align.check
; CHECK: store <8 x i16> zeroinitializer, ptr %{{.*}}, align 2

define void @start_defined_in_preheader(i1 %c, ptr %p) {
entry:
  br i1 %c, label %ph, label %exit

ph:
  %base = tail call ptr %p(i32 0)
  br label %vector.body

vector.body:
  %index = phi i32 [ 0, %ph ], [ %index.next, %vector.body ]
  %start = getelementptr i8, ptr %base, i32 8192
  %addr = getelementptr [2 x i8], ptr %start, i32 %index
  store <8 x i16> zeroinitializer, ptr %addr, align 2
  %index.next = add i32 %index, 32
  br label %vector.body, !llvm.loop !0

exit:
  ret void
}

!0 = distinct !{!0, !1}
!1 = !{!"llvm.loop.isvectorized", i32 1}
