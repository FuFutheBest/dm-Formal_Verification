(** The statements: on every valid input and every entry, every execution of
    the build exits with status 0 or 2.  In the plain build a failed ASSERT
    executes [unimp]; in the UBSan build so does a failed UBSan check (here:
    the signed-overflow checks on [a + 3] and [a * b]), and [unimp] is an
    error in LPS.  So [ubsan_halts] says that neither the assertion nor any
    UBSan check fails. *)
From OSSVerify.Core Require Import Shapes.
From Demo Require Images.

Definition plain_halts : Prop :=
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused Images.plain.

Definition ubsan_halts : Prop :=
  halts_within_budget Budgets.Standard.lim_source Exits.ok_or_refused Images.ubsan.
