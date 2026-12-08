(* SPDX-License-Identifier: MIT *)
(** * Task 2 (02-symbolic-branch) — Student Starter Skeleton

    验证目标：[demo.plain] 与 [demo.ubsan] 对任意输入都以 [exit_group(0)] 或
    [exit_group(2)] 退出。程序逻辑对应 Hoare 三元组
      { y > 0 /\ x <> 0 }  z := (x < 0) ? y : x  { z > 0 }。

    Part 1 中的 3 个引理需要自己完成；Part 2 是已写好的机器码驱动证明，
    它调用这 3 个引理，不需要修改。辅助引理见实验包中的 [support/Lab3Support.v]。 *)

From Stdlib Require Import ZArith NArith List Lia Bool.
From stdpp.bitvector Require Import bitvector.
From LinuxProcessSemantics.Riscv Require Import Prelude Instr Sem.
From LinuxProcessSemantics.LinuxProcessSem Require Import
  BvBase MemImageType StackLayout State Run OmniRun.
From LinuxProcessSemantics.EquivalenceDefinition Require Import
  MustExit Classifier.
From LinuxProcessSemantics.Common Require Import
  PropExec CatExec CatSim SymExec SymTac StepTac.
From OSSVerify.Core Require Import Shapes Images.
From Lab3.Support Require Import Lab3Support.
From Task2 Require Statements Images.
From Task2.images Require Plain Ubsan.

Import ListNotations.
Local Open Scope bv_scope.
Local Existing Instance fx0.

(* ========================================================================= *)
(* === BEGIN TASK 2 PROOFS ===                                               *)
(* ========================================================================= *)

(** 引理 1：Hoare 后置条件。在前置条件 [y > 0] 与 [x <> 0] 下，
    [z := (x < 0) ? y : x] 满足 [z > 0]。 *)
Lemma task2_hoare_z_pos :
  forall (x y : word),
    (0 < bv_signed y)%Z ->
    (bv_signed x <> 0)%Z ->
    let z := if Z.ltb (bv_signed x) 0 then y else x in
    (0 < bv_signed z)%Z.
Proof.
  intros x y Hy Hx. cbv zeta.
  destruct (Z.ltb_spec0 (bv_signed x) 0) as [Hneg | Hnonneg].
  - exact Hy.  (* x < 0 时选 y，前提给出 y > 0。 *)
  - lia.       (* 此时选 x，由 x >= 0 且 x <> 0 得 x > 0。 *)
Qed.

(** 引理 2：[y <= 0] 时 [blez] 跳转（前置条件不成立，程序以 2 退出）。
    可以参考 Part 2 中已证明的 [task2_branch_blez_not_taken]。 *)
Lemma task2_branch_blez_taken :
  forall (y : word),
    (bv_signed y <= 0)%Z ->
    negb (bv_lts (Z_to_bv 64 0) y) = true.
Proof.
  intros y Hy.
  rewrite lab3_bv_lts_0.
  apply negb_true_iff.
  apply Z.ltb_ge.
  exact Hy.
Qed.

(** 引理 3：UBSan 版本在计算 [buf + 4] 前检查 [buf = -4]，即无符号意义下的
    [2^64 - 4]，以防 64 位地址回绕。[s] 表示初始栈指针 [sp] 的无符号值，它位于
    窗口 [[sp_window_lo, sp_window_hi]] 内；[b = s - 8] 是缓冲区 [buf] 的地址。
    证明 [b] 不可能等于 [2^64 - 4]，从而这一检查不会触发。 *)
Lemma task2_buf_no_wrap :
  forall (s b : Z),
    (sp_window_lo <= s <= sp_window_hi)%Z ->
    b = (s - 8)%Z ->
    b <> (2 ^ 64 - 4)%Z.
Proof.
  intros s b [_ Hhi] Hb.
  subst b.
  unfold sp_window_hi in Hhi.
  lia.
Qed.

(* === END TASK 2 PROOFS ===                                                 *)
(* ========================================================================= *)

(* ========================================================================= *)
(* Part 2: Pre-Proved SymTac Machine-Code Driver (无需修改)                   *)
(* ========================================================================= *)

(** 读到的字节少于 8 个时，[bne a0, 8] 跳转（程序以 2 退出）。 *)
Lemma task2_short_read_branch :
  forall (bs : list byte),
    (Z.of_nat (length bs) < Z.of_nat 8)%Z ->
    negb (bv_eqb (len_word bs) (Z_to_bv 64 8)) = true.
Proof.
  intros bs Hlen.
  rewrite bv_eqb_neq; [reflexivity | apply (lab3_len_word_neq bs 8%nat); lia].
Qed.

(** 由引理 3 得到：合法栈缓冲区地址不会触发 UBSan 的 [buf = -4] 检查。 *)
Lemma task2_ubsan_ptr_safe :
  forall (sp buf : word),
    valid_sp sp ->
    bv_unsigned buf = (bv_unsigned sp - 8)%Z ->
    bv_eqb buf (Z_to_bv 64 (-4)) = false.
Proof.
  intros sp buf (Hlo & Hhi & _) Hbuf.
  apply bv_eqb_neq. intros Heq.
  apply (f_equal bv_unsigned) in Heq. rewrite Hbuf in Heq.
  replace (bv_unsigned (Z_to_bv 64 (-4))) with (2 ^ 64 - 4)%Z in Heq
    by (vm_compute; reflexivity).
  exact (task2_buf_no_wrap (bv_unsigned sp) (bv_unsigned sp - 8)
           (conj Hlo Hhi) eq_refl Heq).
Qed.

(** [x = 0] 时 [beqz] 跳转（前置条件不成立，程序以 2 退出）。 *)
Lemma task2_branch_beqz_taken :
  forall (x : word),
    (bv_signed x = 0)%Z ->
    bv_eqb x (Z_to_bv 64 0) = true.
Proof.
  intros x Hx. rewrite lab3_bv_eqb_0.
  destruct (Z.eqb_spec (bv_signed x) 0); [reflexivity | lia].
Qed.

(** [z > 0] 时 [ASSERT(z > 0)] 通过。[z] 是经过 [sext.w] 符号扩展的值。 *)
Lemma task2_branch_assert_pos :
  forall (raw : word),
    let z := v_lw raw in
    (0 < bv_signed z)%Z ->
    bv_lts (Z_to_bv 64 0) (v_lw z) = true.
Proof.
  intros raw. cbv zeta. intros Hz.
  rewrite lab3_v_lw_idemp, lab3_bv_lts_0.
  destruct (Z.ltb_spec0 0 (bv_signed (v_lw raw))); [reflexivity | lia].
Qed.

Ltac run_blk segs fuel dirs ps pvals rvals R H :=
  lab3_run_sym segs fuel dirs (@nil expr) ps pvals rvals R H.

Ltac finish_exit H :=
  lab3_close_exit;
  [ sym_regs H; u_norm; reflexivity
  | sym_regs H; first [ left; reflexivity | right; reflexivity ] ].

Ltac read_slice o :=
  eapply sc_read_wbytes with (off := o);
  [ lia | lia | lia | apply bv_eq; u_norm; lia ].

Lemma task2_branch_blez_not_taken :
  forall (w : word), (0 < bv_signed w)%Z -> negb (bv_lts (Z_to_bv 64 0) w) = false.
Proof.
  intros w Hw. rewrite lab3_bv_lts_0.
  destruct (Z.ltb_spec0 0 (bv_signed w)); [reflexivity | lia].
Qed.

Lemma task2_branch_beqz_not_taken :
  forall (w : word), (bv_signed w <> 0)%Z -> bv_eqb w (Z_to_bv 64 0) = false.
Proof.
  intros w Hw. rewrite lab3_bv_eqb_0.
  destruct (Z.eqb_spec (bv_signed w) 0); [lia | reflexivity].
Qed.

Lemma task2_branch_bltz_neg :
  forall (raw : word),
    let w := v_lw raw in
    (bv_signed w < 0)%Z -> bv_lts (v_lw w) (Z_to_bv 64 0) = true.
Proof.
  intros raw. cbv zeta. intros Hw.
  rewrite lab3_v_lw_idemp, lab3_bv_lts_0_neg.
  destruct (Z.ltb_spec0 (bv_signed (v_lw raw)) 0); [reflexivity | lia].
Qed.

Lemma task2_branch_bltz_pos :
  forall (raw : word),
    let w := v_lw raw in
    (0 < bv_signed w)%Z -> bv_lts (v_lw w) (Z_to_bv 64 0) = false.
Proof.
  intros raw. cbv zeta. intros Hw.
  rewrite lab3_v_lw_idemp, lab3_bv_lts_0_neg.
  destruct (Z.ltb_spec0 (bv_signed (v_lw raw)) 0); [lia | reflexivity].
Qed.

(** 顶层定理 1：[demo.plain]（27 条指令）对任意合法输入与启动状态必然正常退出。 *)
Theorem plain_halts_holds : Statements.plain_halts.
Proof.
  apply halts_from_init; intros sp brk0 mbase draw inp Hsp Hvl Hlau.
  unfold Images.plain; cbn [img_segments img_init_pc img_phdrs].
  set (segs := Plain.M.loaded_segments).
  set (buf := Z_to_bv 64 (bv_unsigned sp - 8)); set (sp1 := Z_to_bv 64 (bv_unsigned sp - 16)).
  destruct (valid_entry_stack_buf segs Plain.M.init_pc Plain.M.phdrs
              sp brk0 mbase draw inp 8 8 Hsp Hvl Hlau ltac:(lia) ltac:(lia))
    as (Hbuf_u & _ & Hst_run & Haok).
  change (Z_to_bv 64 (bv_unsigned sp - 8)) with buf in Hbuf_u, Hst_run, Haok.
  destruct Hsp as (Hsp_lo & Hsp_hi & _); unfold sp_window_lo, sp_window_hi in Hsp_lo, Hsp_hi.
  assert (Hsp1_u : bv_unsigned sp1 = (bv_unsigned sp - 16)%Z) by (subst sp1; u_norm; lia).

  (* 序言 (0x11158 -> 0x11170) 与 read(0, buf, 8) *)
  run_blk segs 10%nat (@nil bool) (@nil (reg * expr)) (@nil word) (@nil word) R1 H1.
  lab3_step_read buf 8%nat H1 Hst_run Haok.

  - (* 短读 / EOF (length bs < 8): bne TAKEN -> exit_group(2) *)
    intros bs model' Hlen Hh Hk Hlazy.
    replace (v_addi (Z_to_bv 64 0x11170) 4) with (Z_to_bv 64 0x11174) by bveq.
    run_blk segs 10%nat [true] [(13 : reg, ELit 8)] (@nil word) (@nil word) R2 H2.
    { sym_regs H1. apply task2_short_read_branch; lia. }
    finish_exit H2.

  - (* 完整读入 8 字节 (length bs = 8): x = buf[0], y = buf[1] *)
    intros bs model' Hlen Hh Hk Hlazy.
    replace (v_addi (Z_to_bv 64 0x11170) 4) with (Z_to_bv 64 0x11174) by bveq.
    set (x_raw := le_word_of_slice bs 0 4); set (y_raw := le_word_of_slice bs 4 4).
    set (x := v_lw x_raw); set (y := v_lw y_raw).
    run_blk segs 2%nat [false] [(2:reg, EVar 32); (10:reg, ELit 8); (13:reg, ELit 8)] [sp1] [y_raw] R2 H2.
    { read_slice 4%nat. }

    (* 前置条件检查 1: if (y <= 0) sys_exit(2) *)
    destruct (Z_le_gt_dec (bv_signed y) 0) as [Hy_le | Hy_gt].
    + run_blk segs 10%nat [true] [(10:reg, EVar 32)] [y] (@nil word) R3 H3;
        [apply task2_branch_blez_taken; lia |].
      finish_exit H3.
    + run_blk segs 2%nat [false] [(2:reg, EVar 32); (10:reg, EVar 33)] [sp1; y] [x_raw] R3 H3;
        [read_slice 0%nat | apply task2_branch_blez_not_taken; lia |].

      (* 前置条件检查 2 (x == 0)、三元分支 (x < 0) 与 ASSERT(z > 0) *)
      destruct (Z.lt_trichotomy (bv_signed x) 0) as [Hx_lt | [Hx_eq | Hx_gt]].
      * assert (Hz : (0 < bv_signed y)%Z).
        { pose proof (task2_hoare_z_pos x y ltac:(lia) ltac:(lia)) as Hhp.
          cbv zeta in Hhp. rewrite (proj2 (Z.ltb_lt (bv_signed x) 0) Hx_lt) in Hhp. exact Hhp. }
        run_blk segs 12%nat [false; true; true] [(10:reg, EVar 32); (11:reg, EVar 33)] [y; x] (@nil word) R4 H4;
          [ apply task2_branch_assert_pos; exact Hz
          | apply task2_branch_bltz_neg; exact Hx_lt
          | apply task2_branch_beqz_not_taken; lia | ].
        finish_exit H4.
      * run_blk segs 10%nat [true] [(11:reg, EVar 32)] [x] (@nil word) R4 H4;
          [apply task2_branch_beqz_taken; exact Hx_eq |].
        finish_exit H4.
      * assert (Hz : (0 < bv_signed x)%Z).
        { pose proof (task2_hoare_z_pos x y ltac:(lia) ltac:(lia)) as Hhp.
          cbv zeta in Hhp. rewrite (proj2 (Z.ltb_ge (bv_signed x) 0) ltac:(lia)) in Hhp. exact Hhp. }
        run_blk segs 12%nat [false; false; true] [(10:reg, EVar 32); (11:reg, EVar 33)] [y; x] (@nil word) R4 H4;
          [ apply task2_branch_assert_pos; exact Hz
          | apply task2_branch_bltz_pos; exact Hx_gt
          | apply task2_branch_beqz_not_taken; lia | ].
        finish_exit H4.
Qed.

(** 顶层定理 2：[demo.ubsan]（32 条指令）对任意合法输入与启动状态必然正常退出。 *)
Theorem ubsan_halts_holds : Statements.ubsan_halts.
Proof.
  apply halts_from_init; intros sp brk0 mbase draw inp Hsp Hvl Hlau.
  unfold Images.ubsan; cbn [img_segments img_init_pc img_phdrs].
  set (segs := Ubsan.M.loaded_segments).
  set (buf := Z_to_bv 64 (bv_unsigned sp - 8)); set (sp1 := Z_to_bv 64 (bv_unsigned sp - 16)).
  destruct (valid_entry_stack_buf segs Ubsan.M.init_pc Ubsan.M.phdrs
              sp brk0 mbase draw inp 8 8 Hsp Hvl Hlau ltac:(lia) ltac:(lia))
    as (Hbuf_u & _ & Hst_run & Haok).
  change (Z_to_bv 64 (bv_unsigned sp - 8)) with buf in Hbuf_u, Hst_run, Haok.
  assert (Hbuf_neg4 : bv_eqb buf (Z_to_bv 64 (-4)) = false)
    by (eapply task2_ubsan_ptr_safe; eassumption).
  destruct Hsp as (Hsp_lo & Hsp_hi & _); unfold sp_window_lo, sp_window_hi in Hsp_lo, Hsp_hi.
  assert (Hsp1_u : bv_unsigned sp1 = (bv_unsigned sp - 16)%Z) by (subst sp1; u_norm; lia).

  (* 序言 (0x11158 -> 0x11174) 与 read(0, buf, 8) *)
  run_blk segs 10%nat (@nil bool) (@nil (reg * expr)) (@nil word) (@nil word) R1 H1.
  lab3_step_read buf 8%nat H1 Hst_run Haok.

  - (* 短读 / EOF (length bs < 8): bne TAKEN -> exit_group(2) *)
    intros bs model' Hlen Hh Hk Hlazy.
    replace (v_addi (Z_to_bv 64 0x11174) 4) with (Z_to_bv 64 0x11178) by bveq.
    run_blk segs 10%nat [true] [(14 : reg, ELit 8)] (@nil word) (@nil word) R2 H2.
    { sym_regs H1. apply task2_short_read_branch; lia. }
    finish_exit H2.

  - (* 完整读入 8 字节 (length bs = 8): 消解 UBSan 指针检查并分情况验证 *)
    intros bs model' Hlen Hh Hk Hlazy.
    replace (v_addi (Z_to_bv 64 0x11174) 4) with (Z_to_bv 64 0x11178) by bveq.
    set (x_raw := le_word_of_slice bs 0 4); set (y_raw := le_word_of_slice bs 4 4).
    set (x := v_lw x_raw); set (y := v_lw y_raw).
    run_blk segs 4%nat [false; false]
      [(2:reg, EVar 32); (10:reg, ELit 8); (13:reg, EVar 33); (14:reg, ELit 8)] [sp1; buf] [y_raw] R2 H2;
      [read_slice 4%nat | exact Hbuf_neg4 |].

    (* 前置条件检查 1: if (y <= 0) sys_exit(2) *)
    destruct (Z_le_gt_dec (bv_signed y) 0) as [Hy_le | Hy_gt].
    + run_blk segs 10%nat [true] [(10:reg, EVar 32)] [y] (@nil word) R3 H3;
        [apply task2_branch_blez_taken; lia |].
      finish_exit H3.
    + run_blk segs 2%nat [false] [(2:reg, EVar 32); (10:reg, EVar 33)] [sp1; y] [x_raw] R3 H3;
        [read_slice 0%nat | apply task2_branch_blez_not_taken; lia |].

      (* 前置条件检查 2 (x == 0)、三元分支 (x < 0) 与 ASSERT(z > 0) (blez NOT taken) *)
      destruct (Z.lt_trichotomy (bv_signed x) 0) as [Hx_lt | [Hx_eq | Hx_gt]].
      * assert (Hz : (0 < bv_signed y)%Z).
        { pose proof (task2_hoare_z_pos x y ltac:(lia) ltac:(lia)) as Hhp.
          cbv zeta in Hhp. rewrite (proj2 (Z.ltb_lt (bv_signed x) 0) Hx_lt) in Hhp. exact Hhp. }
        run_blk segs 12%nat [false; true; false] [(10:reg, EVar 32); (11:reg, EVar 33)] [y; x] (@nil word) R4 H4;
          [ apply negb_false_iff, task2_branch_assert_pos; exact Hz
          | apply task2_branch_bltz_neg; exact Hx_lt
          | apply task2_branch_beqz_not_taken; lia | ].
        finish_exit H4.
      * run_blk segs 10%nat [true] [(11:reg, EVar 32)] [x] (@nil word) R4 H4;
          [apply task2_branch_beqz_taken; exact Hx_eq |].
        finish_exit H4.
      * assert (Hz : (0 < bv_signed x)%Z).
        { pose proof (task2_hoare_z_pos x y ltac:(lia) ltac:(lia)) as Hhp.
          cbv zeta in Hhp. rewrite (proj2 (Z.ltb_ge (bv_signed x) 0) ltac:(lia)) in Hhp. exact Hhp. }
        run_blk segs 12%nat [false; false; false] [(10:reg, EVar 32); (11:reg, EVar 33)] [y; x] (@nil word) R4 H4;
          [ apply negb_false_iff, task2_branch_assert_pos; exact Hz
          | apply task2_branch_bltz_pos; exact Hx_gt
          | apply task2_branch_beqz_not_taken; lia | ].
        finish_exit H4.
Qed.

Print Assumptions plain_halts_holds.
Print Assumptions ubsan_halts_holds.
