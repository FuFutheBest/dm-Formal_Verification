(* SPDX-License-Identifier: MIT *)
(** * Task 1 (01-ubsan-bugfix) — Student Starter Template

    [harness.c]（不可修改）按其开头注释中的规范测试 [student_fix.h] 中的
    三个函数。当前实现中存在未定义行为，需要找出并修复，然后证明重新编译
    得到的 [demo.plain] 与 [demo.ubsan] 都以 [exit_group(0)] 退出。
    参考学生包中的 [examples/00-demo/proof/Proof.v]。 *)

From Stdlib Require Import List.
From LinuxProcessSemantics.LinuxProcessSem Require Import
  BvBase MemImageType RiscvSemantics State Run OmniRun.
From LinuxProcessSemantics.LinuxProcessSem.Checks Require Import
  Examples Omni SpuriousCfg.
From LinuxProcessSemantics.EquivalenceDefinition Require Import
  MustExit Classifier.
From OSSVerify.Core Require Import Shapes.
From Task1 Require Statements Images.
From Task1.images Require Plain Ubsan.
Import ListNotations.

(* ========================================================================= *)
(* === BEGIN TASK 1 PROOFS ===                                               *)
(* ========================================================================= *)

(* 完成 student_fix.h 中的三处修复后，在此补全证明。两个定理共用的辅助引理可写在这里。 *)

Theorem plain_halts_holds : Statements.plain_halts.
Proof.
  (* TODO 4：证明普通版 demo.plain 通过测试程序的全部断言并以 0 退出。 *)
Admitted.

Theorem ubsan_halts_holds : Statements.ubsan_halts.
Proof.
  (* TODO 5：证明 demo.ubsan 通过断言和 UBSan 插入的检查，并以 0 退出。 *)
Admitted.

(* === END TASK 1 PROOFS ===                                                 *)
(* ========================================================================= *)

Print Assumptions plain_halts_holds.
Print Assumptions ubsan_halts_holds.
