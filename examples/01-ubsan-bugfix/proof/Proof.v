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

(* 把可计算的检查连到题目的规约。先证明每条执行都以 0 退出；
   允许的退出码从 {0} 放宽到 {0, 2}，这个结论当然仍成立。 *)
Lemma halts_of_exits_c : forall img fuel,
  (forall sp mbase draw inp,
     exits_c (run_segments (img_segments img) inp sp mbase) verdict_accept fuel
       (init_machine_state (run_segments (img_segments img) inp sp mbase)
          (img_init_pc img) (img_phdrs img) sp mbase draw inp) = true) ->
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused img.
Proof.
  intros img fuel Hexit.
  apply (halts_within_budget_mono _ [verdict_accept]).
  { intros code [<- | []]. left. reflexivity. }
  intros [sp brk0 mbase draw] inp _ _ _.
  destruct img as [segs pc ph].
  cbn [img_segments img_init_pc img_phdrs] in Hexit.
  cbn [must_exit_in_scfg].
  apply must_exit_in_at_cfg_singleton. unfold init_config.
  apply (exits_c_must_exit_at_cfg _ _ _ fuel);
    [reflexivity | reflexivity | apply Hexit].
Qed.

(* 两个版本都只用寄存器做计算，不读初始栈。保留任意的内存 mem，
   不展开栈的构造；取指用的程序段仍是该版本 ELF 的真实字节。 *)
Local Ltac compute_exit :=
  intros sp mbase draw inp;
  match goal with
  | |- exits_c _ _ _ ?st = true =>
      rewrite (with_mem_eta st); generalize (ms_mem st)
  end;
  intro mem; unfold run_segments; vm_compute; reflexivity.

Theorem plain_halts_holds : Statements.plain_halts.
Proof.
  apply (halts_of_exits_c Images.plain 256).
  compute_exit.
Qed.

Theorem ubsan_halts_holds : Statements.ubsan_halts.
Proof.
  apply (halts_of_exits_c Images.ubsan 256).
  compute_exit.
Qed.

(* === END TASK 1 PROOFS ===                                                 *)
(* ========================================================================= *)

Print Assumptions plain_halts_holds.
Print Assumptions ubsan_halts_holds.
