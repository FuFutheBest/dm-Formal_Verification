(** The statements to prove: on every valid Linux input and every valid kernel
    launch within the standard memory budget, every execution of [demo.plain]
    and [demo.ubsan] terminates via [exit_group] with status 0 or 2 (no crash,
    no hang, no failed ASSERT, no failed UBSan trap, no unmodeled step). *)
From OSSVerify.Core Require Import Shapes.
From Task2 Require Images.

Definition plain_halts : Prop :=
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused Images.plain.

Definition ubsan_halts : Prop :=
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused Images.ubsan.
