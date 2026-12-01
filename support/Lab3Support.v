(* SPDX-License-Identifier: MIT *)
(** * Lab3.Support.Lab3Support — zero-axiom shared verification helpers for CDM Lab 3

    This module packages ONLY generic Linux Process Semantics (LPS) plumbing so
    student proofs in Tasks 1–3 can focus on the actual program verification
    obligations (branching postconditions, UBSan arithmetic/bounds safety, and
    loop invariants):

    1. [msteps_run_segments] / [msteps_segs_must_exit]: lift symbolic execution
       on the concrete static binary segments [segs] (e.g. [SymTac.sym_block]
       or [StepTac]) directly into [run_segments segs inp sp mbase] and
       [MustExit.must_exit_in_at_cfg].
    2. [halts_from_init] + [init_model_*]: unpack
       [OSSVerify.Core.Shapes.halts_within_budget] into an initial [mkst]
       machine state with [valid_sp], [valid_launch], [entry_launch_ok_va],
       and initial [Model] invariants.
    3. [valid_entry_stack_buf] / [store_ok_wbytes]: prove that small stack
       frames [[sp - off, sp)] ([off <= 4096]) are writable-mapped and pass
       [access_okb].
    4. [step_ecall_read_stdin]: execute a freestanding Linux [read(0, buf, N)]
       syscall ([a7 = 63]) in [must_exit_in_at_cfg], splitting cleanly into:
         - short read / EOF ([0 <= length bs < N], [a0 = len_word bs]), and
         - full read ([length bs = N], [a0 = Z_to_bv 64 (Z.of_nat N)], memory
           updated by [wbytes mem buf bs]).
    5. [step_ecall_exit_ok_or_refused]: close [must_exit_in_at_cfg] at an
       [exit_group] ([a7 = 94]) [ecall] with status [0] or [2].
    6. [wbytes_lookup_in] / [rdn_wbytes_slice] / [sc_read_wbytes] /
       [bytes_le_to_Z_bound] / [u_le_word_of_slice]: connect little-endian
       loads from [wbytes] directly to [SymTac]'s [SCReadBase] and [lia].

    Zero axioms are declared or admitted. *)

From Stdlib Require Import ZArith NArith List Lia Bool.
From stdpp.bitvector Require Import bitvector.
From LinuxProcessSemantics.Riscv Require Import Prelude Instr Decode DecodeC Sem.
From LinuxProcessSemantics.LinuxProcessSem Require Import
  BvBase MemImageType StackLayout Fs State Monad Specs Vdso VdsoSegs
  RiscvSemantics Run OmniRun.
From LinuxProcessSemantics.EquivalenceDefinition Require Import
  Equivalence MustExit HaltsAllowed Classifier.
From LinuxProcessSemantics.Common Require Import
  PropExec CatExec CatSim ExitSim StreamSim StoreOk ShapeNodes StepTac SymExec SymTac.
From OSSVerify.Core Require Import Shapes.

Import ListNotations.
Local Open Scope bv_scope.

(* ========================================================================= *)
(* 1. Lifting concrete [segs] machine steps into [run_segments] & [MustExit] *)
(* ========================================================================= *)

Section SegsAppend.

  Lemma find_segment_app_some : forall segs extra a n s,
    find_segment segs a n = Some s ->
    find_segment (segs ++ extra) a n = Some s.
  Proof.
    induction segs as [|seg rest IH]; intros extra a n s H; [discriminate|].
    cbn [app find_segment] in *.
    destruct (Z.leb (Z.of_N (seg_base seg)) a
              && Z.leb (a + n) (Z.of_N (seg_base seg) + Z.of_N (seg_size seg)))%bool;
      [exact H | apply IH; exact H].
  Qed.

  Lemma find_segment_in : forall segs a n s,
    find_segment segs a n = Some s -> In s segs.
  Proof.
    induction segs as [|seg rest IH]; intros a n s H; [discriminate|].
    cbn [find_segment] in H.
    destruct (Z.leb (Z.of_N (seg_base seg)) a
              && Z.leb (a + n) (Z.of_N (seg_base seg) + Z.of_N (seg_size seg)))%bool.
    - inversion H; subst. left. reflexivity.
    - right. eapply IH. exact H.
  Qed.

  Lemma find_segment_app_none_in : forall segs extra a n s,
    find_segment segs a n = None ->
    find_segment (segs ++ extra) a n = Some s ->
    In s extra.
  Proof.
    induction segs as [|seg rest IH]; intros extra a n s Hnone Hsome.
    - cbn [app] in Hsome. eapply find_segment_in; exact Hsome.
    - cbn [find_segment app] in Hnone, Hsome.
      destruct (Z.leb (Z.of_N (seg_base seg)) a
                && Z.leb (a + n) (Z.of_N (seg_base seg) + Z.of_N (seg_size seg)))%bool;
        [discriminate | eapply IH; eassumption].
  Qed.

  Lemma code_read_app_nx : forall segs extra a n,
    (forall s, In s extra -> seg_executable s = false) ->
    code_read (segs ++ extra) a n = code_read segs a n.
  Proof.
    intros segs extra a n Hnx. unfold code_read.
    destruct (find_segment segs (bv_unsigned a) (Z.of_N n)) as [s|] eqn:Hf.
    - rewrite (find_segment_app_some _ extra _ _ _ Hf). reflexivity.
    - destruct (find_segment (segs ++ extra) (bv_unsigned a) (Z.of_N n)) as [s|] eqn:Hf2;
        [|reflexivity].
      pose proof (find_segment_app_none_in _ _ _ _ _ Hf Hf2) as Hin.
      rewrite (Hnx s Hin). reflexivity.
  Qed.

  Lemma code_read_ov_app_nx : forall segs extra m a n,
    (forall s, In s extra -> seg_executable s = false) ->
    code_read_ov (segs ++ extra) m a n = code_read_ov segs m a n.
  Proof.
    intros segs extra m a n Hnx. unfold code_read_ov.
    destruct (find_segment segs (bv_unsigned a) (Z.of_N n)) as [s|] eqn:Hf.
    - rewrite (find_segment_app_some _ extra _ _ _ Hf). reflexivity.
    - destruct (find_segment (segs ++ extra) (bv_unsigned a) (Z.of_N n)) as [s|] eqn:Hf2;
        [|reflexivity].
      pose proof (find_segment_app_none_in _ _ _ _ _ Hf Hf2) as Hin.
      rewrite (Hnx s Hin). reflexivity.
  Qed.

  Lemma fetch_word_app_nx : forall segs extra a,
    (forall s, In s extra -> seg_executable s = false) ->
    fetch_word (segs ++ extra) a = fetch_word segs a.
  Proof.
    intros segs extra a Hnx. unfold fetch_word.
    rewrite (code_read_app_nx _ _ _ _ Hnx). reflexivity.
  Qed.

  Lemma fetch_word_ov_app_nx : forall segs extra m a,
    (forall s, In s extra -> seg_executable s = false) ->
    fetch_word_ov (segs ++ extra) m a = fetch_word_ov segs m a.
  Proof.
    intros segs extra m a Hnx. unfold fetch_word_ov.
    rewrite (code_read_ov_app_nx _ _ _ _ _ Hnx). reflexivity.
  Qed.

  Lemma fetch_half_any_app_nx : forall segs extra m a,
    (forall s, In s extra -> seg_executable s = false) ->
    fetch_half_any (segs ++ extra) m a = fetch_half_any segs m a.
  Proof.
    intros segs extra m a Hnx. unfold fetch_half_any, fetch_half, fetch_half_ov.
    rewrite (code_read_app_nx _ _ _ _ Hnx), (code_read_ov_app_nx _ _ _ _ _ Hnx).
    reflexivity.
  Qed.

  Lemma fetch_tail_any_app_nx : forall segs extra m a,
    (forall s, In s extra -> seg_executable s = false) ->
    fetch_tail_any (segs ++ extra) m a = fetch_tail_any segs m a.
  Proof.
    intros segs extra m a Hnx. unfold fetch_tail_any.
    rewrite !(fetch_half_any_app_nx _ _ _ _ Hnx). reflexivity.
  Qed.

  Lemma memory_read_app_some : forall segs extra a n bs,
    memory_read segs a n = Some bs ->
    memory_read (segs ++ extra) a n = Some bs.
  Proof.
    intros segs extra a n bs H. unfold memory_read in *.
    destruct (find_segment segs (bv_unsigned a) (Z.of_N n)) as [s|] eqn:Hf;
      [|discriminate].
    rewrite (find_segment_app_some _ extra _ _ _ Hf). exact H.
  Qed.

  Lemma ov_read_bytes_app_some : forall segs extra m n a bs,
    ov_read_bytes segs m a n = Some bs ->
    ov_read_bytes (segs ++ extra) m a n = Some bs.
  Proof.
    intros segs extra m n. induction n as [|n IH]; intros a bs H.
    - exact H.
    - cbn [ov_read_bytes] in *.
      destruct (m a) as [b|] eqn:Hm.
      + destruct (ov_read_bytes segs m (a + 1) n) as [rest|] eqn:Hr; [|discriminate].
        rewrite (IH _ _ Hr). exact H.
      + destruct (memory_read segs a 1) as [bytes|] eqn:Hmr; [|discriminate].
        rewrite (memory_read_app_some _ extra _ _ _ Hmr).
        destruct bytes as [|b tl]; [discriminate|].
        destruct (ov_read_bytes segs m (a + 1) n) as [rest|] eqn:Hr; [|discriminate].
        rewrite (IH _ _ Hr). exact H.
  Qed.

  Lemma wview_app_some : forall segs extra m a b,
    wview segs m a = Some b ->
    wview (segs ++ extra) m a = Some b.
  Proof.
    intros segs extra m a b H. unfold wview in *.
    destruct (m a) as [b0|]; [exact H|].
    destruct (find_segment segs (bv_unsigned a) 1) as [s|] eqn:Hf; [|discriminate].
    rewrite (find_segment_app_some _ extra _ _ _ Hf). exact H.
  Qed.

  Lemma store_ok_app_true : forall segs extra m n a,
    store_ok segs m a n = true ->
    store_ok (segs ++ extra) m a n = true.
  Proof.
    intros segs extra m n. induction n as [|n IH]; intros a H; [reflexivity|].
    cbn [store_ok] in *.
    destruct (wview segs m a) as [b|] eqn:Hv; [|discriminate].
    rewrite (wview_app_some _ extra _ _ _ Hv). apply IH. exact H.
  Qed.

  Lemma interp_eff_accesses_app_ok : forall segs extra t m r,
    interp_eff_accesses segs t m = MachineOk r ->
    interp_eff_accesses (segs ++ extra) t m = MachineOk r.
  Proof.
    intros segs extra t. induction t; intros m r Hres; cbn [interp_eff_accesses] in *;
      try exact Hres; try discriminate.
    - (* ELoad *)
      destruct (ov_read_bytes segs m a (width_bytes n)) as [bs|] eqn:Hrd;
        [|destruct (range_meets_vvar segs a (width_bytes n)); discriminate].
      rewrite (ov_read_bytes_app_some _ extra _ _ _ _ Hrd).
      destruct (interp_eff_accesses segs (k (bv_extract 0 n (le_bytes_to_word bs))) m)
        as [rep| |] eqn:Hk; [|discriminate|discriminate].
      rewrite (H _ _ _ Hk). exact Hres.
    - (* EStore *)
      destruct (store_ok segs m a (width_bytes n)) eqn:Hst; [|discriminate].
      rewrite (store_ok_app_true _ extra _ _ _ Hst).
      destruct (interp_eff_accesses segs t
                  (write_to_mem m a (Z_to_le_bytes (width_bytes n) (bv_unsigned v))))
        as [rep| |] eqn:Hk; [|discriminate|discriminate].
      rewrite (IHt _ _ Hk). exact Hres.
  Qed.

  Lemma decode_exec_accesses_app_ok : forall segs extra st w r,
    decode_exec_accesses segs st w = MachineOk r ->
    decode_exec_accesses (segs ++ extra) st w = MachineOk r.
  Proof.
    intros segs extra st w r H. unfold decode_exec_accesses in *.
    destruct (is_ecall w); [exact H|].
    destruct (decode_any w) as [[ins sz]|];
      [|destruct (is_defined_illegal w); discriminate].
    destruct (interp_eff_accesses segs
                (Sem.exec (Z_to_bv 64 sz) ins
                   {| c_regs := ms_regs st; c_fregs := ms_fregs st;
                      c_pc := ms_pc_val st; c_fcsr := ms_fcsr st;
                      c_resv := ms_resv st |})
                (ms_mem st))
      as [rep| |] eqn:Hi; [|discriminate|discriminate].
    rewrite (interp_eff_accesses_app_ok _ extra _ _ _ Hi). exact H.
  Qed.

  Lemma fetch_failure_never_ok : forall segs m a r,
    fetch_failure segs m a <> MachineOk r.
  Proof.
    intros segs m a r. unfold fetch_failure.
    destruct (vdso_text_at segs a); [discriminate|].
    destruct (negb (bv_unsigned a mod 2 =? 0)%Z); [discriminate|].
    destruct (fetch_byte_traps segs a || fetch_byte_traps segs (a + 1)
              || match fetch_half_any segs m a with
                 | None => false
                 | Some _ =>
                     (fetch_byte_traps segs (a + 2) || fetch_byte_traps segs (a + 3))%bool
                 end)%bool; discriminate.
  Qed.

  Lemma step_accesses_app_nx : forall segs extra ms r,
    (forall s, In s extra -> seg_executable s = false) ->
    RiscvSemantics.step_accesses segs ms = MachineOk r ->
    RiscvSemantics.step_accesses (segs ++ extra) ms = MachineOk r.
  Proof.
    intros segs extra ms r Hnx H. unfold step_accesses in *.
    rewrite (fetch_word_app_nx _ _ _ Hnx),
            (fetch_word_ov_app_nx _ _ _ _ Hnx),
            (fetch_tail_any_app_nx _ _ _ _ Hnx).
    destruct (fetch_word segs (ms_pc ms)) as [w|];
      [apply decode_exec_accesses_app_ok; exact H|].
    destruct (fetch_word_ov segs (ms_mem ms) (ms_pc ms)) as [w|];
      [apply decode_exec_accesses_app_ok; exact H|].
    destruct (fetch_tail_any segs (ms_mem ms) (ms_pc ms)) as [w|];
      [apply decode_exec_accesses_app_ok; exact H|].
    destruct (fetch_failure segs (ms_mem ms) (ms_pc ms)) as [st'| |] eqn:Hff;
      [exfalso; exact (fetch_failure_never_ok _ _ _ _ Hff) | discriminate | discriminate].
  Qed.

  Lemma step_segs_app_nx : forall segs extra ms ms',
    (forall s, In s extra -> seg_executable s = false) ->
    RiscvSemantics.step segs ms = MachineOk ms' ->
    RiscvSemantics.step (segs ++ extra) ms = MachineOk ms'.
  Proof.
    intros segs extra ms ms' Hnx H. unfold RiscvSemantics.step in *.
    destruct (step_accesses segs ms) as [rep| |] eqn:Hs; [|discriminate|discriminate].
    rewrite (step_accesses_app_nx _ _ _ _ Hnx Hs). exact H.
  Qed.

End SegsAppend.

(** Lift any machine-step chain on the static binary segments [segs] directly
    into [run_segments segs inp sp mbase], with zero side conditions. *)
Lemma msteps_run_segments : forall segs inp sp mbase ms ms',
  msteps segs ms ms' ->
  msteps (run_segments segs inp sp mbase) ms ms'.
Proof.
  intros segs inp sp mbase ms ms' H.
  induction H as [ms | ms ms1 ms2 Hsvc Hstep _ IH].
  - apply mst_refl.
  - eapply mst_step; [exact Hsvc | | exact IH].
    unfold run_segments.
    apply step_segs_app_nx; [|exact Hstep].
    intros s Hin. exact (vdso_segments_nx (in_kernel inp) sp mbase s Hin).
Qed.

(** Advance [must_exit_in_at_cfg] across one [RiscvSemantics.step] when the
    model is unhalted and has no lazy mappings. *)
Lemma step_must_exit_in_at_cfg : forall cfg vsegs S ms ms' model,
  m_halted model = None ->
  m_vm_lazy model = [] ->
  ms_svc_pending ms = None ->
  RiscvSemantics.step vsegs ms = MachineOk ms' ->
  must_exit_in_at_cfg cfg vsegs S (mkCfg ms' model) ->
  must_exit_in_at_cfg cfg vsegs S (mkCfg ms model).
Proof.
  intros cfg vsegs S ms ms' model Hh Hlazy Hsvc Hstep Hcont.
  assert (Hacc : mi_account_step vsegs ms model = MachineOk (ms', model)).
  { rewrite (mi_account_step_no_lazy vsegs ms model Hlazy).
    rewrite Hstep. reflexivity. }
  apply must_exit_in_at_cfg_running; [exact Hh | | |].
  - exists [], (SNext (mkCfg ms' model)).
    eapply sstep_cfg_instr; [exact Hh | exact Hsvc | exact Hacc].
  - intros evs Hss. inversion Hss; subst; try congruence.
  - intros evs c' Hss. inversion Hss; subst; congruence.
Qed.

(** Advance [must_exit_in_at_cfg] across any [msteps] chain over [vsegs]. *)
Lemma msteps_must_exit_in_at_cfg : forall cfg vsegs S ms ms' model,
  m_halted model = None ->
  m_vm_lazy model = [] ->
  msteps vsegs ms ms' ->
  must_exit_in_at_cfg cfg vsegs S (mkCfg ms' model) ->
  must_exit_in_at_cfg cfg vsegs S (mkCfg ms model).
Proof.
  intros cfg vsegs S ms ms' model Hh Hlazy Hms Hcont.
  induction Hms as [ms | ms ms1 ms2 Hsvc Hstep _ IH]; [exact Hcont|].
  eapply step_must_exit_in_at_cfg; eauto.
Qed.

(** One-shot bridge: advance [must_exit_in_at_cfg] over [run_segments] using
    an [msteps] derivation on the concrete static [segs] (e.g. from [SymTac]). *)
Lemma msteps_segs_must_exit : forall cfg segs inp sp mbase S ms ms' model,
  m_halted model = None ->
  m_vm_lazy model = [] ->
  msteps segs ms ms' ->
  must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) S (mkCfg ms' model) ->
  must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) S (mkCfg ms model).
Proof.
  intros cfg segs inp sp mbase S ms ms' model Hh Hlazy Hms Hcont.
  eapply msteps_must_exit_in_at_cfg; [exact Hh | exact Hlazy | | exact Hcont].
  apply msteps_run_segments. exact Hms.
Qed.

(* ========================================================================= *)
(* 2. Closing [exit_group] / [exit] syscalls                                 *)
(* ========================================================================= *)

Lemma must_exit_at_exit_ecall : forall cfg vsegs S ms model x8,
  m_halted model = None ->
  ms_svc_pending ms = Some x8 ->
  is_exit_no x8 ->
  In (bv_and (ms_gpr ms 0) (Z_to_bv 64 255)) S ->
  must_exit_in_at_cfg cfg vsegs S (mkCfg ms model).
Proof.
  intros cfg vsegs S ms model x8 Hh Hsvc Hno Hin.
  set (code := bv_and (ms_gpr ms 0) (Z_to_bv 64 255)).
  apply must_exit_in_at_cfg_running; [exact Hh | | |].
  - exists ([] ++ [ExitEv code (m_fs (with_halted code model))]),
           (SNext (mkCfg ms (with_halted code model))).
    eapply sstep_cfg_exit;
      [exact Hh | exact Hsvc | exact (exit_dispatch_ok (sys_input vsegs ms x8) model Hno)
      | reflexivity | reflexivity].
  - intros evs Hss.
    inversion Hss as
      [ | | | | | |
      | ms0 m0 y0 eff0 m1 evs0 _ Hy0 Hspec _ Hm1_none _
      | |
      | ms0 m0 y0 _ Hy0 Hspec ]; subst; try congruence.
    + assert (Heqy : y0 = x8) by congruence. subst y0.
      destruct (exit_dispatch_ok_inv (sys_input vsegs ms x8) model _ _ _ Hno Hspec) as (_ & Hm1 & _).
      subst m1. cbn [m_halted with_halted] in Hm1_none. discriminate.
    + assert (Heqy : y0 = x8) by congruence. subst y0.
      exact (exit_dispatch_no_unmodeled (sys_input vsegs ms x8) model Hno Hspec).
  - intros evs c' Hss.
    inversion Hss as
      [ | | | | |
      | ms0 m0 y0 eff0 m1 m2 evs0 _ Hy0 Hspec _ Hm1 _
      |
      | ms0 m0 y0 eff0 m1 evs0 code0 _ Hy0 Hspec Hm1 _
      | ms0 m0 y0 eff0 m1 evs0 sig0 _ Hy0 Hspec Hk1
      | ]; subst; try congruence.
    + assert (Heqy : y0 = x8) by congruence. subst y0.
      destruct (exit_dispatch_ok_inv (sys_input vsegs ms x8) model _ _ _ Hno Hspec) as (_ & Hm1' & _).
      subst m1. cbn [m_halted with_halted] in Hm1. discriminate.
    + assert (Heqy : y0 = x8) by congruence. subst y0.
      destruct (exit_dispatch_ok_inv (sys_input vsegs ms x8) model _ _ _ Hno Hspec) as (_ & Hm1' & _).
      subst m1. cbn [m_halted with_halted] in Hm1. injection Hm1 as <-.
      eapply must_exit_in_at_cfg_halted; [reflexivity | exact Hin | reflexivity].
    + assert (Heqy : y0 = x8) by congruence. subst y0.
      destruct (exit_dispatch_ok_inv (sys_input vsegs ms x8) model _ _ _ Hno Hspec) as (_ & Hm1' & _).
      subst m1. cbn [m_killed with_halted] in Hk1. discriminate.
Qed.

(** Close [must_exit_in_at_cfg] for [Exits.ok_or_refused] right BEFORE an
    [ecall] instruction implementing [exit_group(0)] or [exit_group(2)]. *)
Lemma step_ecall_exit_ok_or_refused :
  forall `{fx : FPState} cfg segs inp sp mbase regs pc mem rom model w,
  m_halted model = None ->
  m_vm_lazy model = [] ->
  fetch_word segs pc = Some w ->
  is_ecall w = true ->
  bv_unsigned (getr regs 17) = 94%Z ->
  (getr regs 10 = Z_to_bv 64 0 \/ getr regs 10 = Z_to_bv 64 2) ->
  must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) Exits.ok_or_refused
    (mkCfg (mkst regs pc mem rom) model).
Proof.
  intros fx cfg segs inp sp mbase regs pc mem rom model w Hh Hlazy Hfw Hec Ha7 Ha0.
  eapply msteps_segs_must_exit; [exact Hh | exact Hlazy | |].
  - apply msteps_one; [reflexivity | exact (step_ecall_st segs regs pc mem rom w Hfw Hec)].
  - eapply must_exit_at_exit_ecall; [exact Hh | reflexivity | right; exact Ha7 |].
    rewrite ecall_st_gpr0. unfold Exits.ok_or_refused.
    destruct Ha0 as [-> | ->].
    + left. apply bv_eq. vm_compute. reflexivity.
    + right. left. apply bv_eq. vm_compute. reflexivity.
Qed.

(* ========================================================================= *)
(* 3. Stack buffer writability & [access_okb] from [valid_entry]             *)
(* ========================================================================= *)

Lemma store_ok_wbytes : forall segs m addr bs n a,
  store_ok segs m a n = true ->
  store_ok segs (wbytes m addr bs) a n = true.
Proof.
  intros segs m addr bs n.
  assert (Hw : forall x b, m x = Some b -> exists b', wbytes m addr bs x = Some b').
  { revert m addr. induction bs as [|b0 bs IH]; intros m addr x b Hx.
    - exists b. exact Hx.
    - cbn [wbytes]. destruct (bv_eqb x addr) eqn:Heq.
      + eapply IH. rewrite Heq. reflexivity.
      + eapply IH. rewrite Heq. exact Hx. }
  induction n as [|n IH]; intros a H; [reflexivity|].
  cbn [store_ok] in *.
  destruct (wview segs m a) as [b|] eqn:Hv; [|discriminate].
  assert (Hv' : exists b', wview segs (wbytes m addr bs) a = Some b').
  { unfold wview in *. destruct (m a) as [b0|] eqn:Hma.
    - destruct (Hw a b0 Hma) as [b' Hb']. rewrite Hb'. exists b'. reflexivity.
    - destruct (wbytes m addr bs a) as [b'|]; [exists b'; reflexivity | exists b; exact Hv]. }
  destruct Hv' as [b' Hb']. rewrite Hb'. apply IH. exact H.
Qed.

(** Any small stack frame [[sp - off, sp)] with [0 < off <= 4096] and
    [0 < N <= off] is writable-mapped and passes [access_okb] on every
    valid launch. *)
Lemma valid_entry_stack_buf :
  forall segs pc ph (sp brk0 mbase : word) draw inp (off : Z) (N : nat),
  valid_sp sp ->
  valid_launch inp ->
  entry_launch_ok_va Sv48 (mkEntry sp brk0 mbase draw) inp ->
  (0 < off <= 4096)%Z ->
  (0 < Z.of_nat N <= off)%Z ->
  let buf := Z_to_bv 64 (bv_unsigned sp - off) in
  let mem0 := wrap_mem inp mbase ph (Z_to_bv 64 (Z.of_N pc)) sp draw in
  bv_unsigned buf = (bv_unsigned sp - off)%Z
  /\ store_ok segs mem0 buf N = true
  /\ store_ok (run_segments segs inp sp mbase) mem0 buf N = true
  /\ access_okb buf (Z.of_nat N) = true.
Proof.
  intros segs pc ph sp brk0 mbase draw inp off N Hsp Hvl Hlau Hoff HN buf mem0.
  destruct Hsp as (Hsp_lo & Hsp_hi & _).
  unfold sp_window_lo, sp_window_hi in Hsp_lo, Hsp_hi.
  assert (Hbuf : bv_unsigned buf = (bv_unsigned sp - off)%Z).
  { subst buf. rewrite Z_to_bv_unsigned, bv_wrap_small;
      [reflexivity | unfold bv_modulus; cbn; lia]. }
  assert (Hst : store_ok segs mem0 buf N = true).
  { subst mem0. eapply store_ok_wrap_window_valid; try eassumption.
    - unfold stack_window_reach, stack_max_size. lia.
    - lia. }
  assert (Hst_run : store_ok (run_segments segs inp sp mbase) mem0 buf N = true).
  { unfold run_segments. apply store_ok_app_true. exact Hst. }
  assert (Haok : access_okb buf (Z.of_nat N) = true).
  { unfold access_okb, TASK_SIZE. apply andb_true_iff. split; apply Z.leb_le; lia. }
  repeat split; assumption.
Qed.

(* ========================================================================= *)
(* 4. Single [read(0, buf, N)] syscall step in [must_exit_in_at_cfg]         *)
(* ========================================================================= *)

Lemma injected_family_off_read : forall cfg vsegs ms x8,
  bv_unsigned x8 = 63%Z ->
  injected_family_off cfg (sys_input vsegs ms x8) = false.
Proof.
  intros cfg vsegs ms x8 Hno.
  unfold injected_family_off, injected_arm.
  change (in_sysno (sys_input vsegs ms x8)) with x8.
  rewrite Hno. reflexivity.
Qed.

Lemma not_spurious_read : forall cfg vsegs ms x8 model eff,
  bv_unsigned x8 = 63%Z ->
  ~ spurious_refusal_cfg cfg (sys_input vsegs ms x8) model eff.
Proof.
  intros cfg vsegs ms x8 model eff Hno (Hoff & _).
  rewrite (injected_family_off_read cfg vsegs ms x8 Hno) in Hoff.
  discriminate.
Qed.

Lemma m_killed_with_stdin : forall s m, m_killed (with_stdin s m) = m_killed m.
Proof. reflexivity. Qed.

(** Execute the [read(0, buf, N)] [ecall] at [pc] in [must_exit_in_at_cfg],
    advancing [pc] to [v_addi pc 4], setting [a0] to the number of bytes read,
    and writing the delivered bytes into [mem] via [wbytes].

    Splits cleanly into two subgoals:
    - Short read / EOF: [bs : list byte] with [(Z.of_nat (length bs) < Z.of_nat N)%Z],
      [a0 = len_word bs] (note [len_word [] = 0]).
    - Full read: [bs : list byte] with [length bs = N],
      [a0 = Z_to_bv 64 (Z.of_nat N)], memory = [wbytes mem buf bs]. *)
Lemma step_ecall_read_stdin :
  forall `{fx : FPState} cfg segs inp sp mbase regs pc mem rom model w
         (buf : word) (N : nat),
  m_halted model = None ->
  m_killed model = None ->
  m_vm_lazy model = [] ->
  fd_lookup (m_fds model) (Z_to_bv 64 0) = Some (FdChannel (Z_to_bv 64 0)) ->
  (0 < Z.of_nat N <= 4096)%Z ->
  fetch_word segs pc = Some w ->
  is_ecall w = true ->
  bv_unsigned (getr regs 17) = 63%Z ->
  getr regs 10 = Z_to_bv 64 0 ->
  getr regs 11 = buf ->
  getr regs 12 = Z_to_bv 64 (Z.of_nat N) ->
  store_ok (run_segments segs inp sp mbase) mem buf N = true ->
  access_okb buf (Z.of_nat N) = true ->
  (* Subgoal 1: short read or EOF (0 <= length bs < N) *)
  (forall (bs : list byte) (model' : Model),
     (Z.of_nat (length bs) < Z.of_nat N)%Z ->
     m_halted model' = None ->
     m_killed model' = None ->
     m_vm_lazy model' = [] ->
     must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) Exits.ok_or_refused
       (mkCfg (mkst (regupd regs 10 (len_word bs)) (v_addi pc 4)
                    (wbytes mem buf bs) rom) model')) ->
  (* Subgoal 2: full read (length bs = N) *)
  (forall (bs : list byte) (model' : Model),
     length bs = N ->
     m_halted model' = None ->
     m_killed model' = None ->
     m_vm_lazy model' = [] ->
     must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) Exits.ok_or_refused
       (mkCfg (mkst (regupd regs 10 (Z_to_bv 64 (Z.of_nat N))) (v_addi pc 4)
                    (wbytes mem buf bs) rom) model')) ->
  must_exit_in_at_cfg cfg (run_segments segs inp sp mbase) Exits.ok_or_refused
    (mkCfg (mkst regs pc mem rom) model).
Proof.
  intros fx cfg segs inp sp mbase regs pc mem rom model w buf N
         Hh Hk Hlazy Hfd HN Hfw Hec Ha7 Ha0 Ha1 Ha2 Hst Haok Hshort Hfull.
  set (vsegs := run_segments segs inp sp mbase).
  set (cnt := Z_to_bv 64 (Z.of_nat N)).
  assert (Hcnt_u : bv_unsigned cnt = Z.of_nat N).
  { subst cnt. rewrite Z_to_bv_unsigned, bv_wrap_small;
      [reflexivity | unfold bv_modulus; cbn; lia]. }
  assert (Hcnt_rng : (0 < bv_unsigned cnt <= rw_bytes_max)%Z).
  { rewrite Hcnt_u. unfold rw_bytes_max. lia. }
  assert (Hwbuf : exists w0,
      read_bytes_map (ms_writable_byte vsegs (ecall_st regs pc mem rom)) buf cnt = Some w0).
  { apply store_ok_wbuf. rewrite ecall_st_mem.
    replace (word_to_nat cnt) with N; [exact Hst|].
    unfold word_to_nat. rewrite Hcnt_u. lia. }
  destruct Hwbuf as [w0 Hw0].
  assert (Haok_cnt : access_okb buf (bv_unsigned cnt) = true)
    by (rewrite Hcnt_u; exact Haok).
  (* Step 1: execute the [ecall] instruction itself. *)
  eapply msteps_segs_must_exit; [exact Hh | exact Hlazy | |].
  { apply msteps_one; [reflexivity | exact (step_ecall_st segs regs pc mem rom w Hfw Hec)]. }
  (* Step 2: execute the [read(0, buf, cnt)] syscall. *)
  set (ems := ecall_st regs pc mem rom).
  assert (Hsvc : ms_svc_pending ems = Some (getr regs 17)) by reflexivity.
  assert (Hg0 : ms_gpr ems 0 = Z_to_bv 64 0) by exact Ha0.
  assert (Hg1 : ms_gpr ems 1 = buf) by exact Ha1.
  assert (Hg2 : ms_gpr ems 2 = cnt) by exact Ha2.
  apply must_exit_in_at_cfg_running; [exact Hh | | |].
  - (* Progress: either EOF or 1 byte delivered *)
    destruct (m_stdin model) as [|b0 s0] eqn:Hst_in.
    + pose proof (read0_ok_eof cnt Hcnt_rng vsegs ems (getr regs 17) model w0
                    Ha7 Hfd Hst_in Hg0 Hg2
                    (eq_ind_r (fun x => read_bytes_map _ x _ = Some w0) Hw0 Hg1)
                    (eq_ind_r (fun x => access_okb x _ = true) Haok_cnt Hg1)) as Hok.
      eexists [], (SNext _).
      eapply sstep_cfg_syscall; [exact Hh | exact Hsvc | exact Hok
        | apply (not_spurious_read _ _ _ _ _ _ Ha7)
        | exact Hh
        | apply materialize_model_accesses_no_lazy; exact Hlazy].
    + assert (Hpre : fst (stream_take (m_stdin model) (length [b0])) = [b0])
        by (rewrite Hst_in; reflexivity).
      pose proof (read0_ok_bytes cnt Hcnt_rng vsegs ems (getr regs 17) model w0 [b0]
                    Ha7 Hfd Hg0 Hg2
                    (eq_ind_r (fun x => read_bytes_map _ x _ = Some w0) Hw0 Hg1)
                    (eq_ind_r (fun x => access_okb x _ = true) Haok_cnt Hg1)
                    ltac:(cbn; lia) ltac:(cbn; lia) Hpre) as Hok.
      eexists _, (SNext _).
      eapply sstep_cfg_syscall; [exact Hh | exact Hsvc | exact Hok
        | apply (not_spurious_read _ _ _ _ _ _ Ha7)
        | rewrite m_halted_with_stdin; exact Hh
        | apply materialize_model_accesses_no_lazy; rewrite m_vm_lazy_with_stdin; exact Hlazy].
  - (* No error *)
    intros evs Hss.
    inversion Hss as
      [ | | | | | |
      | ms0 m0 y0 eff0 m1 evs0 _ Hy0 Hspec _ _ Hmat
      | |
      | ms0 m0 y0 _ Hy0 Hspec ]; try congruence.
    + subst ms0 m0.
      assert (Heqy : y0 = getr regs 17) by congruence. subst y0.
      destruct (read0_ok_inv cnt Hcnt_rng vsegs ems (getr regs 17) model buf w0 _ _ _
                  Ha7 Hfd Hg0 Hg1 Hg2 Hw0 Haok_cnt Hspec)
        as [(_ & _ & -> & _) | (bs & _ & _ & _ & _ & -> & _)].
      * rewrite (materialize_model_accesses_no_lazy _ _ Hlazy) in Hmat. discriminate.
      * rewrite (materialize_model_accesses_no_lazy _ _ (eq_trans (m_vm_lazy_with_stdin _ _) Hlazy)) in Hmat.
        discriminate.
    + subst ms0 m0.
      assert (Heqy : y0 = getr regs 17) by congruence. subst y0.
      exact (read0_no_unmodeled cnt Hcnt_rng vsegs ems (getr regs 17) model w0
               Ha7 Hfd Hg0 Hg2
               (eq_ind_r (fun x => read_bytes_map _ x _ = Some w0) Hw0 Hg1)
               (eq_ind_r (fun x => access_okb x _ = true) Haok_cnt Hg1) Hspec).
  - (* All admissible next states *)
    intros evs c' Hss.
    inversion Hss as
      [ | | | | |
      | ms0 m0 y0 eff0 m1 m2 evs0 _ Hy0 Hspec _ _ Hmat
      |
      | ms0 m0 y0 eff0 m1 evs0 code0 _ Hy0 Hspec Hm1 _
      | ms0 m0 y0 eff0 m1 evs0 sig0 _ Hy0 Hspec Hk1
      | ]; try congruence.
    + subst ms0 m0 c'.
      assert (Heqy : y0 = getr regs 17) by congruence. subst y0.
      destruct (read0_ok_inv cnt Hcnt_rng vsegs ems (getr regs 17) model buf w0 _ _ _
                  Ha7 Hfd Hg0 Hg1 Hg2 Hw0 Haok_cnt Hspec)
        as [(Heof & -> & -> & ->) | (bs & Hlo & Hhi & _ & -> & -> & ->)].
      * (* EOF: bs = [] *)
        rewrite (materialize_model_accesses_no_lazy _ _ Hlazy) in Hmat.
        injection Hmat as <-.
        pose proof (adv_delivered_st regs pc mem rom (Z_to_bv 64 0) buf []) as Hadv.
        cbn [delivered_writes] in Hadv.
        subst ems. rewrite Hadv, write_to_mem_wbytes.
        change (Z_to_bv 64 0) with (len_word (@nil byte)).
        apply Hshort; [cbn; lia | exact Hh | exact Hk | exact Hlazy].
      * (* Non-empty read: 1 <= length bs <= N *)
        rewrite (materialize_model_accesses_no_lazy _ _ (eq_trans (m_vm_lazy_with_stdin _ _) Hlazy)) in Hmat.
        injection Hmat as <-.
        pose proof (adv_delivered_st regs pc mem rom (len_word bs) buf bs) as Hadv.
        destruct bs as [|b1 bs'] eqn:Hbs; [cbn in Hlo; lia|].
        cbn [delivered_writes] in Hadv.
        subst ems. rewrite Hadv, write_to_mem_wbytes.
        rewrite <- Hbs in Hlo, Hhi |- *.
        rewrite Hcnt_u in Hhi.
        destruct (Z.eq_dec (Z.of_nat (length bs)) (Z.of_nat N)) as [HeqN | HltN].
        -- assert (HlenN : length bs = N) by lia.
           replace (len_word bs) with (Z_to_bv 64 (Z.of_nat N))
             by (unfold len_word; rewrite HlenN; reflexivity).
           apply Hfull;
             [exact HlenN | rewrite m_halted_with_stdin; exact Hh
             | rewrite m_killed_with_stdin; exact Hk
             | rewrite m_vm_lazy_with_stdin; exact Hlazy].
        -- apply Hshort;
             [lia | rewrite m_halted_with_stdin; exact Hh
             | rewrite m_killed_with_stdin; exact Hk
             | rewrite m_vm_lazy_with_stdin; exact Hlazy].
    + (* sstep_cfg_exit impossible: read never halts *)
      subst ms0 m0.
      assert (Heqy : y0 = getr regs 17) by congruence. subst y0.
      destruct (read0_ok_inv cnt Hcnt_rng vsegs ems (getr regs 17) model buf w0 _ _ _
                  Ha7 Hfd Hg0 Hg1 Hg2 Hw0 Haok_cnt Hspec)
        as [(_ & _ & -> & _) | (bs & _ & _ & _ & _ & -> & _)];
        [congruence | rewrite m_halted_with_stdin in Hm1; congruence].
    + (* sstep_cfg_killed impossible: read never kills *)
      subst ms0 m0.
      assert (Heqy : y0 = getr regs 17) by congruence. subst y0.
      destruct (read0_ok_inv cnt Hcnt_rng vsegs ems (getr regs 17) model buf w0 _ _ _
                  Ha7 Hfd Hg0 Hg1 Hg2 Hw0 Haok_cnt Hspec)
        as [(_ & _ & -> & _) | (bs & _ & _ & _ & _ & -> & _)];
        [congruence | rewrite m_killed_with_stdin in Hk1; congruence].
Qed.

(* ========================================================================= *)
(* 5. Little-endian byte & word load helpers on [wbytes]                     *)
(* ========================================================================= *)

Lemma wbytes_lookup_in : forall bs m (buf : word) (i : nat),
  (i < length bs)%nat ->
  (bv_unsigned buf + Z.of_nat (length bs) <= 2^64)%Z ->
  wbytes m buf bs (Z_to_bv 64 (bv_unsigned buf + Z.of_nat i)) =
    Some (nth i bs (Z_to_bv 8 0)).
Proof.
  induction bs as [|b bs IH]; intros m buf i Hi Hfit; [cbn in Hi; lia|].
  cbn [length] in Hi, Hfit.
  cbn [wbytes].
  destruct i as [|i'].
  - cbn [nth Z.of_nat]. rewrite Z.add_0_r.
    replace (Z_to_bv 64 (bv_unsigned buf)) with buf
      by (apply bv_eq; rewrite Z_to_bv_unsigned; symmetry; apply bv_wrap_small, bv_unsigned_in_range).
    destruct bs as [|b1 bs1].
    + cbn [wbytes]. rewrite bv_eqb_refl. reflexivity.
    + cbn [length] in Hfit.
      assert (Hbuf1 : bv_unsigned (buf + 1) = (bv_unsigned buf + 1)%Z)
        by (apply u_add1; pose proof (bv_unsigned_in_range 64 buf); unfold bv_modulus in *; cbn in *; lia).
      rewrite wbytes_below; [rewrite bv_eqb_refl; reflexivity | cbn [length]; lia | lia].
  - cbn [nth].
    assert (Hbuf1 : bv_unsigned (buf + 1) = (bv_unsigned buf + 1)%Z)
      by (apply u_add1; pose proof (bv_unsigned_in_range 64 buf); unfold bv_modulus in *; cbn in *; lia).
    replace (Z_to_bv 64 (bv_unsigned buf + Z.of_nat (S i')))
      with (Z_to_bv 64 (bv_unsigned (buf + 1) + Z.of_nat i'))
      by (rewrite Hbuf1; f_equal; lia).
    apply IH; lia.
Qed.

Lemma skipn_cons_nth : forall {A} (d : A) (bs : list A) (off : nat),
  (off < length bs)%nat ->
  skipn off bs = nth off bs d :: skipn (S off) bs.
Proof.
  intros A d bs. induction bs as [|b bs IH]; intros [|o] Hlt; cbn in *; try lia.
  - reflexivity.
  - apply IH. lia.
Qed.

Lemma rdn_wbytes_slice : forall segs bs m (buf : word) (k off : nat),
  (off + k <= length bs)%nat ->
  (bv_unsigned buf + Z.of_nat (length bs) <= 2^64)%Z ->
  rdn segs (wbytes m buf bs) (Z_to_bv 64 (bv_unsigned buf + Z.of_nat off)) k =
    Some (firstn k (skipn off bs)).
Proof.
  intros segs bs m buf k.
  induction k as [|k IH]; intros off Hle Hfit.
  - reflexivity.
  - cbn [rdn].
    rewrite (wbytes_lookup_in bs m buf off ltac:(lia) Hfit).
    destruct k as [|k'].
    + cbn [rdn].
      rewrite (skipn_cons_nth (Z_to_bv 8 0) bs off ltac:(lia)). reflexivity.
    + assert (Hstep : (Z_to_bv 64 (bv_unsigned buf + Z.of_nat off) + 1)%bv
                      = Z_to_bv 64 (bv_unsigned buf + Z.of_nat (S off))).
      { pose proof (bv_unsigned_in_range 64 buf).
        apply bv_eq.
        rewrite u_add1;
          rewrite !Z_to_bv_unsigned, !bv_wrap_small;
          try (unfold bv_modulus in *; cbn in *; lia). }
      rewrite Hstep.
      rewrite (IH (S off) ltac:(lia) Hfit).
      rewrite (skipn_cons_nth (Z_to_bv 8 0) bs off ltac:(lia)). reflexivity.
Qed.

Lemma Z_lor_lt_pow2 : forall a b m,
  (0 <= m)%Z -> (0 <= a < 2 ^ m)%Z -> (0 <= b < 2 ^ m)%Z ->
  (Z.lor a b < 2 ^ m)%Z.
Proof.
  intros a b m Hm Ha Hb.
  destruct (Z.eq_dec a 0) as [-> | Ha0]; [rewrite Z.lor_0_l; lia|].
  destruct (Z.eq_dec b 0) as [-> | Hb0]; [rewrite Z.lor_0_r; lia|].
  apply Z.log2_lt_pow2.
  - destruct (Z.eq_dec (Z.lor a b) 0) as [Hz | Hnz].
    + apply Z.lor_eq_0_iff in Hz. lia.
    + pose proof (proj2 (Z.lor_nonneg a b) (conj (proj1 Ha) (proj1 Hb))). lia.
  - rewrite Z.log2_lor by lia. apply Z.max_lub_lt; apply Z.log2_lt_pow2; lia.
Qed.

Lemma bytes_le_to_Z_bound : forall bs,
  (0 <= bytes_le_to_Z bs < 2 ^ (8 * Z.of_nat (length bs)))%Z.
Proof.
  induction bs as [|b bs IH].
  - cbn. lia.
  - cbn [bytes_le_to_Z length].
    pose proof (bv_unsigned_in_range 8 b) as Hb.
    change (bv_modulus 8) with 256%Z in Hb.
    replace (8 * Z.of_nat (S (length bs)))%Z with (8 + 8 * Z.of_nat (length bs))%Z by lia.
    assert (Hpow : (2 ^ (8 + 8 * Z.of_nat (length bs)) = 256 * 2 ^ (8 * Z.of_nat (length bs)))%Z).
    { rewrite Z.pow_add_r by lia. reflexivity. }
    assert (Hsh : Z.shiftl (bytes_le_to_Z bs) 8 = (bytes_le_to_Z bs * 256)%Z)
      by (rewrite Z.shiftl_mul_pow2 by lia; reflexivity).
    split.
    + apply Z.lor_nonneg. split; [lia | rewrite Hsh; lia].
    + apply Z_lor_lt_pow2; [lia | | rewrite Hsh, Hpow; lia].
      pose proof (Z.pow_nonneg 2 (8 * Z.of_nat (length bs)) ltac:(lia)).
      assert (Hge1 : (1 <= 2 ^ (8 * Z.of_nat (length bs)))%Z)
        by (apply Z.le_trans with (2 ^ 0)%Z; [cbn; lia | apply Z.pow_le_mono_r; lia]).
      rewrite Hpow. lia.
Qed.

(** Assemble [k] bytes starting at [off] in [bs] as a little-endian 64-bit [word]. *)
Definition le_word_of_slice (bs : list byte) (off k : nat) : word :=
  Z_to_bv 64 (bytes_le_to_Z (firstn k (skipn off bs))).

Lemma firstn_skipn_length : forall {A} (bs : list A) (off k : nat),
  (off + k <= length bs)%nat ->
  length (firstn k (skipn off bs)) = k.
Proof.
  intros A bs off k H.
  rewrite length_firstn, length_skipn. lia.
Qed.

Lemma u_le_word_of_slice : forall bs off k,
  (k <= 8)%nat ->
  (off + k <= length bs)%nat ->
  bv_unsigned (le_word_of_slice bs off k) = bytes_le_to_Z (firstn k (skipn off bs))
  /\ (0 <= bv_unsigned (le_word_of_slice bs off k) < 2 ^ (8 * Z.of_nat k))%Z.
Proof.
  intros bs off k Hk Hle.
  unfold le_word_of_slice.
  pose proof (bytes_le_to_Z_bound (firstn k (skipn off bs))) as Hb.
  rewrite (firstn_skipn_length bs off k Hle) in Hb.
  assert (Hpow : (2 ^ (8 * Z.of_nat k) <= 2 ^ 64)%Z)
    by (apply Z.pow_le_mono_r; lia).
  rewrite Z_to_bv_unsigned, bv_wrap_small;
    [split; [reflexivity | exact Hb] | unfold bv_modulus; cbn; lia].
Qed.

Lemma u_le_word_of_slice_1 : forall bs off,
  (off < length bs)%nat ->
  bv_unsigned (le_word_of_slice bs off 1) = bv_unsigned (nth off bs (Z_to_bv 8 0))
  /\ (0 <= bv_unsigned (le_word_of_slice bs off 1) < 256)%Z.
Proof.
  intros bs off Hlt.
  destruct (u_le_word_of_slice bs off 1 ltac:(lia) ltac:(lia)) as [Hu Hrng].
  rewrite (skipn_cons_nth (Z_to_bv 8 0) bs off Hlt) in Hu.
  cbn [firstn bytes_le_to_Z] in Hu.
  rewrite Z.shiftl_0_l, Z.lor_0_r in Hu.
  split; [exact Hu | change (2 ^ (8 * Z.of_nat 1))%Z with 256%Z in Hrng; exact Hrng].
Qed.

(** Direct discharge lemma for [SymExec.SCReadBase] on a buffer filled by
    [step_ecall_read_stdin]. *)
Lemma sc_read_wbytes : forall segs bs m (buf addr : word) (off k : nat),
  (k <= 8)%nat ->
  (off + k <= length bs)%nat ->
  (bv_unsigned buf + Z.of_nat (length bs) <= 2^64)%Z ->
  addr = Z_to_bv 64 (bv_unsigned buf + Z.of_nat off) ->
  exists slice,
    rdn segs (wbytes m buf bs) addr k = Some slice
    /\ bytes_le_to_Z slice = bv_unsigned (le_word_of_slice bs off k).
Proof.
  intros segs bs m buf addr off k Hk Hle Hfit ->.
  exists (firstn k (skipn off bs)). split.
  - apply rdn_wbytes_slice; assumption.
  - symmetry. apply (proj1 (u_le_word_of_slice bs off k Hk Hle)).
Qed.

(* ========================================================================= *)
(* 6. Top-level entry wrapper for [halts_within_budget]                      *)
(* ========================================================================= *)

Lemma init_model_halted : forall v res brk0 mbase sp lim inp,
  m_halted (with_vdso v (init_model res brk0 mbase sp lim inp)) = None.
Proof. reflexivity. Qed.

Lemma init_model_killed : forall v res brk0 mbase sp lim inp,
  m_killed (with_vdso v (init_model res brk0 mbase sp lim inp)) = None.
Proof. reflexivity. Qed.

Lemma init_model_lazy : forall v res brk0 mbase sp lim inp,
  m_vm_lazy (with_vdso v (init_model res brk0 mbase sp lim inp)) = [].
Proof. reflexivity. Qed.

Lemma init_model_fd0 : forall v res brk0 mbase sp lim inp,
  fd_lookup (m_fds (with_vdso v (init_model res brk0 mbase sp lim inp))) (Z_to_bv 64 0)
  = Some (FdChannel (Z_to_bv 64 0)).
Proof. reflexivity. Qed.

(** Top-level entry lemma for Lab 3 proofs: unpacks [halts_within_budget]
    at [Budgets.Standard.lim_source] / [Exits.ok_or_refused], extracts
    [valid_sp], [valid_launch], and [entry_launch_ok_va Sv48], and rewrites
    [init_config] into an explicit [mkst] machine state ready for [SymTac]
    or [StepTac]. *)
Lemma halts_from_init : forall img,
  (forall (sp brk0 mbase : word) (draw : EntryDraw) (inp : ProcInput),
     valid_sp sp ->
     valid_launch inp ->
     entry_launch_ok_va Sv48 (mkEntry sp brk0 mbase draw) inp ->
     let vsegs := run_segments (img_segments img) inp sp mbase in
     let pc0 := Z_to_bv 64 (Z.of_N (img_init_pc img)) in
     let regs0 := regupd (regupd bvmap_empty 10 (Z_to_bv 64 0)) 2 sp in
     let mem0 := wrap_mem inp mbase (img_phdrs img) pc0 sp draw in
     let model0 := with_vdso (vdso_run_init (ed_vdso draw))
                     (init_model (segments_reserved vsegs) brk0 mbase sp
                        Budgets.Standard.lim_source inp) in
     must_exit_in_at_cfg forced_only_cfg vsegs Exits.ok_or_refused
       (mkCfg (@mkst fx0 regs0 pc0 mem0 (seg_rom vsegs)) model0)) ->
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused img.
Proof.
  intros [segs pc ph] H [sp brk0 mbase draw] inp Hen Hinp _.
  pose proof (valid_input_va_size inp Hinp) as Hva.
  pose proof (valid_input_launch inp Hinp) as Hvl.
  rewrite (valid_entry_sv48 _ _ _ Hva) in Hen.
  destruct Hen as (Hsp & _ & _ & _ & Hlau).
  cbn [must_exit_in_scfg].
  unfold init_config.
  rewrite init_mkst.
  exact (H sp brk0 mbase draw inp Hsp Hvl Hlau).
Qed.

(* ========================================================================= *)
(* 7. Convenience bitvector, UBSan, and exit-closing helpers for Tasks 1–3   *)
(* ========================================================================= *)

(** Sign-extending a 32-bit loaded word [v_lw x] preserves its signed 32-bit
    value inside 64-bit signed arithmetic. *)
Lemma lab3_v_lw_signed : forall x : word,
  bv_signed (v_lw x) = bv_swrap 32 (bv_unsigned x).
Proof.
  intro x. unfold v_lw.
  rewrite Z_to_bv_signed.
  pose proof (bv_swrap_in_range 32 (bv_unsigned x) ltac:(discriminate)) as Hr.
  apply bv_swrap_small.
  unfold bv_half_modulus, bv_modulus in *. cbn in *. lia.
Qed.

(** 32-bit sign extension ([sext.w] / [v_lw]) is idempotent. *)
Lemma lab3_v_lw_idemp : forall x : word,
  v_lw (v_lw x) = v_lw x.
Proof.
  intro x. apply bv_eq_signed.
  rewrite !lab3_v_lw_signed. unfold v_lw.
  rewrite Z_to_bv_unsigned, <- bv_swrap_wrap', (bv_wrap_bv_wrap 32 64) by lia.
  rewrite bv_swrap_wrap'.
  apply bv_swrap_small, bv_swrap_in_range. discriminate.
Qed.

(** Bitwise NOT ([xori x, -1]) satisfies [~x = 2^64 - 1 - x] (used for
    Task 2's UBSan pointer-overflow check [bltu ~(sp+0xc), 4*v]). *)
Lemma lab3_u_xor_m1 : forall x : word,
  bv_unsigned (v_xor x (Z_to_bv 64 (-1))) = (2 ^ 64 - 1 - bv_unsigned x)%Z.
Proof.
  intro x.
  pose proof (bv_unsigned_in_range 64 x) as Hx.
  change (bv_modulus 64) with (2 ^ 64)%Z in Hx.
  unfold v_xor.
  replace (bv_unsigned (Z_to_bv 64 (-1))) with (Z.ones 64)
    by (vm_compute; reflexivity).
  set (u := bv_unsigned x) in *.
  set (c := Z.lxor u (Z.ones 64)).
  assert (Hdisj : Z.land u c = 0%Z).
  { apply Z.bits_inj'. intros i Hi.
    rewrite Z.land_spec, Z.bits_0. subst c. rewrite Z.lxor_spec.
    destruct (Z_lt_dec i 64) as [Hlt | Hge].
    - rewrite Z.ones_spec_low by lia.
      destruct (Z.testbit u i); reflexivity.
    - assert (Hu0 : Z.testbit u i = false).
      { destruct (Z.eq_dec u 0) as [-> | Hnz]; [apply Z.bits_0|].
        apply Z.bits_above_log2; [lia|].
        pose proof (proj1 (Z.log2_lt_pow2 u 64 ltac:(lia)) (proj2 Hx)). lia. }
      rewrite Hu0. reflexivity. }
  assert (Hsum : (u + c = Z.ones 64)%Z).
  { rewrite Z.add_nocarry_lxor by exact Hdisj.
    subst c. rewrite <- Z.lxor_assoc, Z.lxor_nilpotent, Z.lxor_0_l. reflexivity. }
  assert (Hc : c = (2 ^ 64 - 1 - u)%Z)
    by (change (Z.ones 64) with (2 ^ 64 - 1)%Z in Hsum; lia).
  rewrite Hc, Z_to_bv_unsigned, bv_wrap_small;
    [reflexivity | unfold bv_modulus; cbn; lia].
Qed.

(** Bit-63 argument ruling out Task 3's UBSan pointer-overflow check
    ([xor a5, a2, a3; beq a5, -1]) whenever both operands are [< 2^63]. *)
Lemma lab3_xor_lt_pow63_neq_m1 : forall a b : word,
  (bv_unsigned a < 2 ^ 63)%Z ->
  (bv_unsigned b < 2 ^ 63)%Z ->
  v_xor a b <> Z_to_bv 64 (-1).
Proof.
  intros a b Ha Hb Heq.
  assert (Hvx : v_xor a b = bv_xor a b).
  { apply bv_eq. unfold v_xor. rewrite Z_to_bv_unsigned, bv_xor_unsigned, bv_wrap_small;
      [reflexivity|].
    pose proof (bv_unsigned_in_range 64 (bv_xor a b)) as Hr.
    rewrite bv_xor_unsigned in Hr. exact Hr. }
  rewrite Hvx in Heq.
  apply (f_equal (fun w => Z.testbit (bv_unsigned w) 63)) in Heq.
  rewrite bv_xor_unsigned, Z.lxor_spec in Heq.
  rewrite !Z.testbit_odd, !Z.shiftr_div_pow2, !Z.div_small in Heq
    by (pose proof (bv_unsigned_in_range 64 a);
        pose proof (bv_unsigned_in_range 64 b); lia).
  vm_compute in Heq. discriminate.
Qed.

(** Short-read return value [len_word bs] differs from [N] when [length bs < N]. *)
Lemma lab3_len_word_neq : forall (bs : list byte) (N : nat),
  (Z.of_nat (length bs) < Z.of_nat N)%Z ->
  (Z.of_nat N < 2 ^ 64)%Z ->
  len_word bs <> Z_to_bv 64 (Z.of_nat N).
Proof.
  intros bs N Hlt HN Heq.
  apply (f_equal bv_unsigned) in Heq.
  unfold len_word in Heq.
  rewrite !Z_to_bv_unsigned, !bv_wrap_small in Heq
    by (unfold bv_modulus; cbn; lia).
  lia.
Qed.

(** Universal [SCFlat] obligation for any 1-byte load at offset 0. *)
Lemma lab3_sc_flat_word_0_1 : forall a : word,
  (0 <= bv_unsigned a + 0 /\ bv_unsigned a + 0 < 2 ^ 64 /\ bv_unsigned a + 0 + 1 <= 2 ^ 64)%Z.
Proof.
  intro a. pose proof (bv_unsigned_in_range 64 a).
  unfold bv_modulus in *; cbn in *; lia.
Qed.

(** Innermost-first unsigned normalization for nested [Z_to_bv 64] terms. *)
Ltac lab3_u_norm_deep :=
  repeat match goal with
  | |- context [bv_unsigned (Z_to_bv 64 ?z)] => rewrite (u_Z2bv z) by lia
  end.

(** Close an [exit_group(0)] / [exit_group(2)] [ecall] without bare [vm_compute]
    on an evar [?w], leaving only the [a7 = 94] and [a0 = 0 \/ a0 = 2] goals. *)
Ltac lab3_close_exit :=
  eapply step_ecall_exit_ok_or_refused with (w := (0x00000073 : bv 32));
  [ first [ assumption | reflexivity ]
  | first [ assumption | reflexivity ]
  | vm_refl_bv
  | vm_refl_bv
  | .. ].

(** Signed interpretation of the 64-bit zero word. *)
Lemma lab3_bv_signed_0 : bv_signed (Z_to_bv 64 0) = 0%Z.
Proof. vm_compute. reflexivity. Qed.

(** Zero-equality test bridged to signed integer equality ([beqz] / [bnez]). *)
Lemma lab3_bv_eqb_0 : forall a : word,
  bv_eqb a (Z_to_bv 64 0) = Z.eqb (bv_signed a) 0.
Proof.
  intro a. destruct (Z.eq_dec (bv_signed a) 0) as [H | H].
  - assert (Ha : a = Z_to_bv 64 0) by (apply bv_eq_signed; rewrite lab3_bv_signed_0; exact H).
    subst a. rewrite lab3_bv_signed_0. vm_compute. reflexivity.
  - transitivity false.
    + unfold bv_eqb. apply Z.eqb_neq. intro Hu.
      apply H. rewrite <- lab3_bv_signed_0. f_equal. apply bv_eq. exact Hu.
    + symmetry. apply Z.eqb_neq. exact H.
Qed.

(** Signed comparison against 0: [0 <_s a] ([bgtz] / [blez]). *)
Lemma lab3_bv_lts_0 : forall a : word,
  bv_lts (Z_to_bv 64 0) a = Z.ltb 0 (bv_signed a).
Proof. intro a. unfold bv_lts. rewrite lab3_bv_signed_0. reflexivity. Qed.

(** Signed comparison against 0: [a <_s 0] ([bltz] / [bgez]). *)
Lemma lab3_bv_lts_0_neg : forall a : word,
  bv_lts a (Z_to_bv 64 0) = Z.ltb (bv_signed a) 0.
Proof. intro a. unfold bv_lts. rewrite lab3_bv_signed_0. reflexivity. Qed.

(** Execute one straight-line symbolic block via [SymTac.sym_block_ex] and
    lift its [msteps] directly into [must_exit_in_at_cfg]. *)
Ltac lab3_run_sym segs fuel dirs rds ps pvals rvals R H :=
  lazymatch goal with
  | |- must_exit_in_at_cfg _ (run_segments _ _ _ _) _ (mkCfg ?ms _) =>
      let Hms := fresh "Hms" in
      sym_block_ex segs ms fuel dirs rds ps pvals rvals R H Hms;
      [ ..
      | eapply msteps_segs_must_exit;
        [ solve [ reflexivity | eassumption ]
        | solve [ reflexivity | eassumption ]
        | exact Hms
        | clear Hms ] ]
  end.

(** Step across the initial [read(0, buf, N)] [ecall] from the entry model,
    discharging all 13 boilerplate premises automatically and leaving only the
    short-read and full-read continuation subgoals. *)
Ltac lab3_step_read buf_arg N_arg H1 Hst_run Haok :=
  eapply step_ecall_read_stdin with (w := (0x00000073 : bv 32)) (buf := buf_arg) (N := N_arg);
  [ apply init_model_halted
  | apply init_model_killed
  | apply init_model_lazy
  | apply init_model_fd0
  | lia
  | vm_refl_bv
  | vm_refl_bv
  | sym_regs H1; u_norm; reflexivity
  | sym_regs H1; reflexivity
  | sym_regs H1; first [ reflexivity | sym_close ]
  | sym_regs H1; reflexivity
  | exact Hst_run
  | exact Haok
  | | ].
