(* SPDX-License-Identifier: MIT *)
(** Worked warm-up proof: both demo binaries reach [exit_group(0)]. *)
From Stdlib Require Import List.
From LinuxProcessSemantics.LinuxProcessSem Require Import
  BvBase MemImageType RiscvSemantics State Run OmniRun.
From LinuxProcessSemantics.LinuxProcessSem.Checks Require Import Examples Omni SpuriousCfg.
From LinuxProcessSemantics.EquivalenceDefinition Require Import MustExit Classifier.
From OSSVerify.Core Require Import Shapes.
From Demo Require Statements Images.
From Demo.images Require Plain Ubsan.
Import ListNotations.

(** Both programs use only registers and their own instruction bytes.
    Abstracting the initial stack memory keeps input-dependent stack contents
    out of [vm_compute], while [run_segments] checks the program's own segments
    before the vDSO pair. *)
Lemma plain_exits_c : forall sp mbase draw inp,
  exits_c (run_segments Plain.M.loaded_segments inp sp mbase) verdict_accept 32
    (init_machine_state (run_segments Plain.M.loaded_segments inp sp mbase)
       Plain.M.init_pc Plain.M.phdrs sp mbase draw inp) = true.
Proof.
  intros. rewrite (with_mem_eta (init_machine_state _ _ _ _ _ _ _)).
  generalize (ms_mem (init_machine_state
    (run_segments Plain.M.loaded_segments inp sp mbase)
    Plain.M.init_pc Plain.M.phdrs sp mbase draw inp)).
  intros mem. unfold run_segments. vm_compute. reflexivity.
Qed.

Lemma ubsan_exits_c : forall sp mbase draw inp,
  exits_c (run_segments Ubsan.M.loaded_segments inp sp mbase) verdict_accept 32
    (init_machine_state (run_segments Ubsan.M.loaded_segments inp sp mbase)
       Ubsan.M.init_pc Ubsan.M.phdrs sp mbase draw inp) = true.
Proof.
  intros. rewrite (with_mem_eta (init_machine_state _ _ _ _ _ _ _)).
  generalize (ms_mem (init_machine_state
    (run_segments Ubsan.M.loaded_segments inp sp mbase)
    Ubsan.M.init_pc Ubsan.M.phdrs sp mbase draw inp)).
  intros mem. unfold run_segments. vm_compute. reflexivity.
Qed.

(** LPS's executable checker [exits_c] implies universal must-exit under
    [Env.forced_only]: these straight-line binaries make no syscall before
    the final [exit_group(0)]. *)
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

Theorem plain_halts_holds : Statements.plain_halts.
Proof. apply (halts_of_exits_c _ 32). apply plain_exits_c. Qed.

Theorem ubsan_halts_holds : Statements.ubsan_halts.
Proof. apply (halts_of_exits_c _ 32). apply ubsan_exits_c. Qed.

Print Assumptions plain_halts_holds.
Print Assumptions ubsan_halts_holds.
