-- Transactional invariants beyond individual CHECK/FK constraints.
-- Every financial command uses a transaction, locks parents in a consistent order,
-- writes its journal and outbox, and retries deadlocks/serialization failures.
BEGIN;

CREATE FUNCTION rw_reject_mutation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION '% is append-only; post a correction instead', TG_TABLE_NAME USING ERRCODE='23514'; END $$;

CREATE FUNCTION rw_touch_updated_at() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at=CURRENT_TIMESTAMP; RETURN NEW; END $$;

CREATE FUNCTION rw_lock_financial_parents() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE r record; p uuid; o uuid; d uuid;
BEGIN
  IF TG_OP='DELETE' THEN r=OLD; ELSE r=NEW; END IF;
  IF TG_TABLE_NAME IN ('payment_allocations','payment_reversals','refunds') THEN p=r.payment_id; END IF;
  IF TG_TABLE_NAME IN ('payment_allocations','obligation_adjustments') THEN o=r.payment_obligation_id; END IF;
  IF TG_TABLE_NAME IN ('deposit_movements','refunds') THEN d=r.deposit_account_id; END IF;
  IF p IS NOT NULL THEN PERFORM 1 FROM payments WHERE id=p FOR UPDATE; END IF;
  IF o IS NOT NULL THEN PERFORM 1 FROM payment_obligations WHERE id=o FOR UPDATE; END IF;
  IF d IS NOT NULL THEN PERFORM 1 FROM deposit_accounts WHERE id=d FOR UPDATE; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;

CREATE FUNCTION rw_validate_payment(p uuid) RETURNS void LANGUAGE plpgsql AS $$
DECLARE cash payments; allocated numeric; reversed_amount numeric; reserved_refunds numeric;
BEGIN
  SELECT * INTO cash FROM payments WHERE id=p;
  IF NOT FOUND THEN RETURN; END IF;
  SELECT COALESCE(SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END),0)
    INTO allocated FROM payment_allocations WHERE payment_id=p;
  SELECT COALESCE(SUM(amount_minor),0) INTO reversed_amount FROM payment_reversals WHERE payment_id=p;
  SELECT COALESCE(SUM(amount_minor),0) INTO reserved_refunds FROM refunds
    WHERE payment_id=p AND status NOT IN ('failed','cancelled');
  IF allocated < 0 OR allocated + reversed_amount + reserved_refunds > cash.amount_minor
     OR (cash.status <> 'confirmed' AND (allocated<>0 OR reversed_amount<>0 OR reserved_refunds<>0)) THEN
    RAISE EXCEPTION 'payment % exceeds confirmed available cash',p USING ERRCODE='23514';
  END IF;
  IF EXISTS (
    SELECT 1 FROM payment_allocations a JOIN payment_obligations o ON o.id=a.payment_obligation_id
    WHERE a.payment_id=p AND a.entry_type='apply'
    AND (cash.tenant_profile_id IS NULL OR cash.tenant_profile_id<>o.tenant_profile_id)) THEN
    RAISE EXCEPTION 'payment % and obligation have different debtors',p USING ERRCODE='23514';
  END IF;
  IF EXISTS(SELECT 1 FROM payment_allocations a JOIN payment_obligations o ON o.id=a.payment_obligation_id
    JOIN invoice_lines l ON l.id=o.invoice_line_id JOIN invoices i ON i.id=l.invoice_id
    JOIN unit_assignments ua ON ua.id=i.unit_assignment_id JOIN units u ON u.id=ua.unit_id
    WHERE a.payment_id=p AND a.entry_type='apply' AND (cash.property_id IS NULL OR
      (cash.property_id<>u.property_id AND NOT EXISTS(SELECT 1 FROM unit_transfers tr
        JOIN unit_assignments oa ON oa.id=tr.old_assignment_id JOIN units ou ON ou.id=oa.unit_id
        JOIN organizations org ON org.id=tr.organization_id
        WHERE tr.id=a.unit_transfer_id AND tr.status='completed' AND tr.approved_by_membership_id IS NOT NULL
        AND oa.lease_id IN (SELECT lease_id FROM lease_parties WHERE tenant_profile_id=cash.tenant_profile_id)
        AND ou.property_id=cash.property_id AND tr.new_assignment_id=ua.id
        AND (org.kind<>'agency' OR ((SELECT COALESCE(SUM(share_basis_points),0)=10000 FROM property_ownerships WHERE property_id=ou.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on)) AND (SELECT COALESCE(SUM(share_basis_points),0)=10000 FROM property_ownerships WHERE property_id=u.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on))
          AND NOT EXISTS((SELECT property_owner_id,share_basis_points FROM property_ownerships WHERE property_id=ou.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on)
                          EXCEPT SELECT property_owner_id,share_basis_points FROM property_ownerships WHERE property_id=u.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on))
                         UNION ALL
                         (SELECT property_owner_id,share_basis_points FROM property_ownerships WHERE property_id=u.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on)
                          EXCEPT SELECT property_owner_id,share_basis_points FROM property_ownerships WHERE property_id=ou.property_id AND starts_on<=tr.effective_on AND (ends_on IS NULL OR ends_on>tr.effective_on))))))))) THEN
    RAISE EXCEPTION 'allocation crosses a property beneficiary without an approved same-owner transfer' USING ERRCODE='23514';
  END IF;
END $$;

CREATE FUNCTION rw_validate_obligation(o uuid) RETURNS void LANGUAGE plpgsql AS $$
DECLARE due numeric; allocated numeric;
BEGIN
  SELECT amount_minor + COALESCE((SELECT SUM(signed_amount_minor) FROM obligation_adjustments WHERE payment_obligation_id=o),0)
    INTO due FROM payment_obligations WHERE id=o;
  IF NOT FOUND THEN RETURN; END IF;
  SELECT COALESCE(SUM(CASE WHEN entry_type='apply' THEN amount_minor ELSE -amount_minor END),0)
    INTO allocated FROM payment_allocations WHERE payment_obligation_id=o;
  IF due < 0 OR allocated < 0 OR allocated > due THEN
    RAISE EXCEPTION 'obligation % has invalid adjusted charge/allocation',o USING ERRCODE='23514';
  END IF;
END $$;

CREATE FUNCTION rw_check_finance() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE r record; source payment_allocations; released numeric;
BEGIN
  IF TG_OP='DELETE' THEN r=OLD; ELSE r=NEW; END IF;
  IF TG_TABLE_NAME='payments' THEN PERFORM rw_validate_payment(r.id);
  ELSE
    IF TG_TABLE_NAME IN ('payment_allocations','payment_reversals','refunds') THEN
      IF r.payment_id IS NOT NULL THEN PERFORM rw_validate_payment(r.payment_id); END IF;
    END IF;
    IF TG_TABLE_NAME IN ('payment_allocations','obligation_adjustments') THEN PERFORM rw_validate_obligation(r.payment_obligation_id); END IF;
    IF TG_TABLE_NAME='payment_allocations' THEN
     IF r.entry_type='release' THEN
      SELECT * INTO source FROM payment_allocations WHERE id=r.reverses_allocation_id;
      SELECT SUM(amount_minor) INTO released FROM payment_allocations WHERE reverses_allocation_id=source.id;
      IF source.entry_type<>'apply' OR source.payment_id<>r.payment_id OR source.payment_obligation_id<>r.payment_obligation_id
        OR released>source.amount_minor THEN RAISE EXCEPTION 'invalid allocation release' USING ERRCODE='23514'; END IF;
     END IF;
    END IF;
  END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_check_billing() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE inv invoices; line invoice_lines; ob payment_obligations; term lease_terms; line_id uuid; total numeric;
BEGIN
  IF TG_TABLE_NAME='invoices' THEN
    SELECT * INTO inv FROM invoices WHERE id=NEW.id;
    SELECT * INTO term FROM lease_terms WHERE id=inv.lease_term_id;
    IF term.lease_id<>inv.lease_id THEN RAISE EXCEPTION 'invoice term belongs to a different lease' USING ERRCODE='23514'; END IF;
    IF NOT EXISTS(SELECT 1 FROM unit_assignments a WHERE a.id=inv.unit_assignment_id AND a.lease_id=inv.lease_id
       AND a.starts_on<=inv.period_start AND (a.ends_on IS NULL OR inv.period_end<=a.ends_on)) THEN
      RAISE EXCEPTION 'invoice period must belong to its dated lease assignment' USING ERRCODE='23514'; END IF;
    IF inv.status='issued' AND NOT EXISTS(SELECT 1 FROM lease_parties WHERE lease_id=inv.lease_id AND tenant_profile_id=inv.tenant_profile_id AND rent_share_basis_points>0) THEN
      RAISE EXCEPTION 'invoice debtor must be a liable lease party' USING ERRCODE='23514';
    END IF;
    FOR line IN SELECT * FROM invoice_lines WHERE invoice_id=inv.id LOOP
      SELECT COALESCE(SUM(amount_minor),0) INTO total FROM payment_obligations WHERE invoice_line_id=line.id AND status='active';
      IF inv.status='issued' AND total<>line.subtotal_minor+line.tax_minor THEN
        RAISE EXCEPTION 'issued invoice line obligations do not sum to its charge' USING ERRCODE='23514';
      END IF;
    END LOOP;
    IF inv.status='void' AND EXISTS(SELECT 1 FROM invoice_lines l JOIN payment_obligations o ON o.invoice_line_id=l.id
       JOIN payment_allocations a ON a.payment_obligation_id=o.id WHERE l.invoice_id=inv.id) THEN
      RAISE EXCEPTION 'use credit notes rather than voiding an allocated invoice' USING ERRCODE='23514';
    END IF;
  ELSIF TG_TABLE_NAME='payment_obligations' THEN
    SELECT * INTO ob FROM payment_obligations WHERE id=NEW.id;
    SELECT * INTO line FROM invoice_lines WHERE id=ob.invoice_line_id;
    SELECT * INTO inv FROM invoices WHERE id=line.invoice_id;
    IF ob.tenant_profile_id<>inv.tenant_profile_id OR (ob.credit_eligible AND line.charge_kind<>'rent') THEN
      RAISE EXCEPTION 'obligation debtor/type does not match invoice' USING ERRCODE='23514';
    END IF;
    PERFORM rw_validate_obligation(ob.id);
  END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_freeze_issued_invoice() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE parent_id uuid; parent_status text;
BEGIN
  IF TG_TABLE_NAME='invoices' THEN
    IF TG_OP='DELETE' AND OLD.status<>'draft' THEN RAISE EXCEPTION 'issued invoice is permanent' USING ERRCODE='23514'; END IF;
    IF TG_OP='UPDATE' AND OLD.status<>'draft' AND
       (to_jsonb(NEW)-'status'-'updated_at')<>(to_jsonb(OLD)-'status'-'updated_at') THEN
      RAISE EXCEPTION 'issued invoice financial snapshot is immutable' USING ERRCODE='23514';
    END IF;
    IF TG_OP='UPDATE' AND OLD.status<>'draft' AND NEW.status='draft' THEN RAISE EXCEPTION 'cannot reopen issued invoice as draft' USING ERRCODE='23514'; END IF;
  ELSE
    IF TG_TABLE_NAME='invoice_lines' THEN
      parent_id=CASE WHEN TG_OP='DELETE' THEN OLD.invoice_id ELSE NEW.invoice_id END;
    ELSE
      SELECT invoice_id INTO parent_id FROM invoice_lines WHERE id=CASE WHEN TG_OP='DELETE' THEN OLD.invoice_line_id ELSE NEW.invoice_line_id END;
    END IF;
    SELECT status INTO parent_status FROM invoices WHERE id=parent_id FOR UPDATE;
    IF parent_status<>'draft' THEN RAISE EXCEPTION 'issued lines/deadlines are permanent; use a correction' USING ERRCODE='23514'; END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;

CREATE FUNCTION rw_lock_journal() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE j uuid; state text;
BEGIN
  j=CASE WHEN TG_OP='DELETE' THEN OLD.journal_entry_id ELSE NEW.journal_entry_id END;
  SELECT status INTO state FROM journal_entries WHERE id=j FOR UPDATE;
  IF state='posted' THEN RAISE EXCEPTION 'posted journal lines are immutable' USING ERRCODE='23514'; END IF;
  IF TG_OP='UPDATE' AND NEW.journal_entry_id<>OLD.journal_entry_id THEN RAISE EXCEPTION 'cannot move a journal posting' USING ERRCODE='23514'; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE FUNCTION rw_freeze_journal() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.status='posted' THEN RAISE EXCEPTION 'posted journal is immutable; post a reversal' USING ERRCODE='23514'; END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE FUNCTION rw_check_journal() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE j uuid; state text; net numeric; cnt bigint;
BEGIN
  IF TG_TABLE_NAME='journal_entries' THEN j=CASE WHEN TG_OP='DELETE' THEN OLD.id ELSE NEW.id END;
  ELSE j=CASE WHEN TG_OP='DELETE' THEN OLD.journal_entry_id ELSE NEW.journal_entry_id END; END IF;
  SELECT status INTO state FROM journal_entries WHERE id=j;
  IF state='posted' THEN
    SELECT COUNT(*),COALESCE(SUM(CASE WHEN side='debit' THEN amount_minor ELSE -amount_minor END),0) INTO cnt,net FROM journal_postings WHERE journal_entry_id=j;
    IF cnt<2 OR net<>0 THEN RAISE EXCEPTION 'posted journal % is not balanced',j USING ERRCODE='23514'; END IF;
  END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_check_deposit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE d uuid; balance numeric; reserved numeric; r refunds; x numeric; a payment_allocations; kind text;
BEGIN
  d=CASE WHEN TG_TABLE_NAME='deposit_accounts' THEN NEW.id ELSE NEW.deposit_account_id END;
  IF d IS NULL THEN RETURN NULL; END IF;
  SELECT COALESCE(SUM(signed_amount_minor),0) INTO balance FROM deposit_movements WHERE deposit_account_id=d;
  SELECT COALESCE(SUM(amount_minor),0) INTO reserved FROM refunds WHERE deposit_account_id=d AND status IN ('requested','approved','processing');
  IF balance<reserved THEN RAISE EXCEPTION 'deposit liability cannot be negative or over-reserved' USING ERRCODE='23514'; END IF;
  FOR r IN SELECT * FROM refunds WHERE deposit_account_id=d AND status='succeeded' LOOP
    SELECT COALESCE(-SUM(signed_amount_minor),0) INTO x FROM deposit_movements WHERE refund_id=r.id AND movement_kind='refund';
    IF x<>r.amount_minor THEN RAISE EXCEPTION 'deposit refund must have matching liability movement' USING ERRCODE='23514'; END IF;
  END LOOP;
  IF TG_TABLE_NAME='deposit_movements' THEN
    IF NEW.source_allocation_id IS NOT NULL THEN
      SELECT * INTO a FROM payment_allocations WHERE id=NEW.source_allocation_id;
      SELECT l.charge_kind INTO kind FROM payment_obligations o JOIN invoice_lines l ON l.id=o.invoice_line_id WHERE o.id=a.payment_obligation_id;
      IF a.entry_type<>'apply' OR kind<>'deposit' OR NEW.signed_amount_minor<=0 OR NEW.signed_amount_minor>a.amount_minor THEN
        RAISE EXCEPTION 'deposit funding must reference a valid deposit allocation' USING ERRCODE='23514';
      END IF;
    END IF;
    IF NOT EXISTS(SELECT 1 FROM journal_entries WHERE id=NEW.journal_entry_id AND status='posted') THEN
      RAISE EXCEPTION 'deposit movement requires a posted journal' USING ERRCODE='23514';
    END IF;
    IF NEW.unit_transfer_id IS NOT NULL AND NEW.movement_kind IN ('transfer_in','transfer_out') THEN
      SELECT COALESCE(SUM(signed_amount_minor),0) INTO x FROM deposit_movements WHERE unit_transfer_id=NEW.unit_transfer_id AND movement_kind IN ('transfer_in','transfer_out');
      IF x<>0 THEN RAISE EXCEPTION 'deposit transfer must balance across old/new liability accounts' USING ERRCODE='23514'; END IF;
    END IF;
  END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_check_transfer() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE tr unit_transfers; old_a unit_assignments; new_a unit_assignments; q transfer_quotes;
BEGIN
  SELECT * INTO tr FROM unit_transfers WHERE id=NEW.id;
  IF tr.status<>'completed' THEN RETURN NULL; END IF;
  SELECT * INTO old_a FROM unit_assignments WHERE id=tr.old_assignment_id;
  SELECT * INTO new_a FROM unit_assignments WHERE id=tr.new_assignment_id;
  SELECT * INTO q FROM transfer_quotes WHERE id=tr.accepted_quote_id;
  IF tr.completed_at IS NULL OR tr.accepted_by_user_id IS NULL OR tr.approved_by_membership_id IS NULL
    OR tr.new_assignment_id IS NULL OR tr.accepted_quote_id IS NULL
    OR old_a.ends_on IS DISTINCT FROM tr.effective_on OR new_a.starts_on IS DISTINCT FROM tr.effective_on
    OR old_a.status<>'ended' OR new_a.status<>'active' OR new_a.unit_id<>tr.target_unit_id
    OR q.unit_transfer_id<>tr.id OR q.accepted_at IS NULL THEN
    RAISE EXCEPTION 'transfer must atomically end old/start new assignment under accepted quote' USING ERRCODE='23514';
  END IF;
  IF NOT EXISTS(SELECT 1 FROM lease_parties WHERE lease_id=old_a.lease_id AND tenant_profile_id=tr.tenant_profile_id)
    OR NOT EXISTS(SELECT 1 FROM lease_parties WHERE lease_id=new_a.lease_id AND tenant_profile_id=tr.tenant_profile_id) THEN
    RAISE EXCEPTION 'transfer tenant must belong to both lease assignments' USING ERRCODE='23514';
  END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_check_credit_source() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE cycle credit_cycles; identity_id uuid; debtor uuid; kind text; due_month date;
BEGIN
  SELECT * INTO cycle FROM credit_cycles WHERE id=NEW.credit_cycle_id FOR UPDATE;
  SELECT tenant_identity_id INTO identity_id FROM credit_accounts WHERE id=cycle.credit_account_id;
  SELECT tenant_identity_id INTO debtor FROM tenant_profiles WHERE id=NEW.tenant_profile_id;
  SELECT l.charge_kind,date_trunc('month',o.due_at AT TIME ZONE p.timezone)::date INTO kind,due_month
    FROM payment_obligations o JOIN invoice_lines l ON l.id=o.invoice_line_id
    JOIN invoices i ON i.id=l.invoice_id JOIN unit_assignments a ON a.id=i.unit_assignment_id
    JOIN units u ON u.id=a.unit_id JOIN properties p ON p.id=u.property_id
    WHERE o.id=NEW.payment_obligation_id AND o.tenant_profile_id=NEW.tenant_profile_id AND o.credit_eligible;
  IF cycle.status<>'provisional' OR identity_id IS DISTINCT FROM debtor OR kind IS DISTINCT FROM 'rent' OR due_month IS DISTINCT FROM cycle.period_start THEN
    RAISE EXCEPTION 'credit source must be eligible rent for this portable identity, before cycle finalization' USING ERRCODE='23514';
  END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_check_credit_payment_link() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE inp credit_cycle_inputs; a payment_allocations; p payments; cycle credit_cycles;
BEGIN
  SELECT * INTO inp FROM credit_cycle_inputs WHERE id=NEW.credit_cycle_input_id;
  SELECT * INTO a FROM payment_allocations WHERE id=NEW.payment_allocation_id;
  SELECT * INTO p FROM payments WHERE id=a.payment_id;
  SELECT * INTO cycle FROM credit_cycles WHERE id=inp.credit_cycle_id FOR UPDATE;
  IF cycle.status<>'provisional' OR a.entry_type<>'apply' OR a.payment_obligation_id<>inp.payment_obligation_id
     OR NEW.amount_minor>a.amount_minor OR p.status<>'confirmed' OR NEW.funding_source<>p.funding_source
     OR (NEW.effective_paid_at<>p.provider_paid_at AND NOT EXISTS(SELECT 1 FROM verified_payment_date_corrections WHERE payment_id=p.id AND effective_paid_at=NEW.effective_paid_at)) THEN
    RAISE EXCEPTION 'credit payment evidence must link the exact confirmed allocation/date/source' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_check_credit_evidence_totals() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE inp credit_cycle_inputs; ob payment_obligations; input_id uuid; ontime numeric; grace numeric; late numeric; funded numeric;
BEGIN
  IF TG_TABLE_NAME='credit_cycle_inputs' THEN input_id=NEW.id; ELSE input_id=NEW.credit_cycle_input_id; END IF;
  SELECT * INTO inp FROM credit_cycle_inputs WHERE id=input_id;
  SELECT * INTO ob FROM payment_obligations WHERE id=inp.payment_obligation_id;
  SELECT COALESCE(SUM(amount_minor) FILTER(WHERE effective_paid_at<=ob.due_at),0),
         COALESCE(SUM(amount_minor) FILTER(WHERE effective_paid_at>ob.due_at AND effective_paid_at<=ob.grace_ends_at),0),
         COALESCE(SUM(amount_minor) FILTER(WHERE effective_paid_at>ob.grace_ends_at),0),
         COALESCE(SUM(amount_minor) FILTER(WHERE funding_source='lender'),0)
    INTO ontime,grace,late,funded FROM credit_input_payments WHERE credit_cycle_input_id=input_id;
  IF (ontime,grace,late,funded) IS DISTINCT FROM (inp.paid_on_time_minor::numeric,inp.paid_in_grace_minor::numeric,inp.paid_late_minor::numeric,inp.lender_funded_minor::numeric) THEN
    RAISE EXCEPTION 'credit cash buckets must be backed by exact allocation evidence' USING ERRCODE='23514'; END IF;
  RETURN NULL;
END $$;

CREATE FUNCTION rw_finalize_credit_cycle() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=public,pg_temp AS $$
DECLARE rule score_rules; policy score_policy_versions;
BEGIN
  IF OLD.status='final' AND (to_jsonb(OLD)-'superseded_at'-'updated_at')<>(to_jsonb(NEW)-'superseded_at'-'updated_at') THEN
    RAISE EXCEPTION 'final credit cycle requires a new revision, not an edit' USING ERRCODE='23514'; END IF;
  IF NEW.status='final' AND EXISTS(SELECT 1 FROM credit_accounts ca JOIN tenant_profiles tp ON tp.tenant_identity_id=ca.tenant_identity_id JOIN lease_parties lp ON lp.tenant_profile_id=tp.id AND lp.organization_id=tp.organization_id JOIN leases l ON l.id=lp.lease_id JOIN properties p ON p.id=l.property_id JOIN collection_blocks b ON b.property_id=p.id AND b.organization_id=p.organization_id WHERE ca.id=NEW.credit_account_id AND b.starts_at < (NEW.period_end::timestamp AT TIME ZONE p.timezone) AND (b.ends_at IS NULL OR b.ends_at > (NEW.period_start::timestamp AT TIME ZONE p.timezone)) AND lp.starts_on<NEW.period_end AND (lp.ends_on IS NULL OR lp.ends_on>NEW.period_start)) THEN
   RAISE EXCEPTION 'Administrative payment block: exclude or review this month; no tenant score penalty' USING ERRCODE='23514';END IF;
  IF NEW.status='final' THEN
    SELECT * INTO rule FROM score_rules WHERE id=NEW.outcome_rule_id;
    SELECT * INTO policy FROM score_policy_versions WHERE id=NEW.score_policy_version_id;
    IF NEW.outcome_rule_id IS NULL OR rule.score_policy_version_id<>NEW.score_policy_version_id
      OR NOT EXISTS(SELECT 1 FROM credit_cycle_inputs WHERE credit_cycle_id=NEW.id) THEN
      RAISE EXCEPTION 'final monthly cycle requires real source obligations and matching policy outcome' USING ERRCODE='23514'; END IF;
    IF rule.points_delta>0 AND NOT policy.lender_funded_positive_points AND EXISTS(SELECT 1 FROM credit_cycle_inputs WHERE credit_cycle_id=NEW.id AND lender_funded_minor>0) THEN
      RAISE EXCEPTION 'lender-funded cash cannot manufacture positive score points' USING ERRCODE='23514'; END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_freeze_policy() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE state text;
BEGIN
  IF TG_TABLE_NAME='score_policy_versions' THEN
    IF TG_OP='DELETE' AND OLD.status<>'draft' THEN RAISE EXCEPTION 'published policy is permanent' USING ERRCODE='23514'; END IF;
    IF TG_OP='UPDATE' AND OLD.status<>'draft' AND
      ((to_jsonb(OLD)-'status'-'updated_at')<>(to_jsonb(NEW)-'status'-'updated_at') OR NEW.status='draft') THEN
      RAISE EXCEPTION 'publish a new policy version rather than editing history' USING ERRCODE='23514'; END IF;
  ELSE
    SELECT status INTO state FROM score_policy_versions WHERE id=CASE WHEN TG_OP='DELETE' THEN OLD.score_policy_version_id ELSE NEW.score_policy_version_id END FOR UPDATE;
    IF state<>'draft' THEN RAISE EXCEPTION 'published score rules/market thresholds are immutable' USING ERRCODE='23514'; END IF;
  END IF;
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;

CREATE FUNCTION rw_validate_score_event() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE run credit_recalculation_runs; policy score_policy_versions; rule score_rules; cyc credit_cycles; prev integer; seq integer; expected integer;
BEGIN
  SELECT * INTO run FROM credit_recalculation_runs WHERE id=NEW.recalculation_run_id FOR UPDATE;
  SELECT * INTO policy FROM score_policy_versions WHERE id=run.score_policy_version_id;
  SELECT * INTO rule FROM score_rules WHERE id=NEW.score_rule_id;
  IF run.status<>'running' OR run.credit_account_id<>NEW.credit_account_id OR rule.score_policy_version_id<>policy.id THEN
    RAISE EXCEPTION 'score event must match running account/policy' USING ERRCODE='23514'; END IF;
  SELECT sequence,result_score INTO seq,prev FROM credit_score_events WHERE recalculation_run_id=run.id ORDER BY sequence DESC LIMIT 1;
  IF NOT FOUND THEN seq=0;prev=policy.baseline_score; END IF;
  IF NEW.sequence<>seq+1 OR NEW.previous_score<>prev THEN RAISE EXCEPTION 'score stream must be contiguous and deterministic' USING ERRCODE='23514'; END IF;
  IF NEW.event_kind='cycle_result' THEN
    SELECT * INTO cyc FROM credit_cycles WHERE id=NEW.credit_cycle_id;
    IF cyc.credit_account_id<>NEW.credit_account_id OR cyc.status<>'final' OR cyc.superseded_at IS NOT NULL OR cyc.outcome_rule_id IS DISTINCT FROM rule.id
       OR NEW.computed_delta<>rule.points_delta OR (rule.points_delta>0 AND NOT cyc.verified_month) THEN
      RAISE EXCEPTION 'monthly score result lacks finalized verified evidence/rule' USING ERRCODE='23514'; END IF;
  ELSE
    IF rule.rule_code<>'inactivity' OR policy.decay_step_points IS NULL OR policy.decay_interval_days IS NULL THEN
      RAISE EXCEPTION 'inactivity decay must have an approved configured rate' USING ERRCODE='23514'; END IF;
    expected=CASE WHEN prev>policy.baseline_score THEN -LEAST(policy.decay_step_points,prev-policy.baseline_score)
      WHEN prev<policy.baseline_score AND policy.decay_direction='toward_baseline' THEN LEAST(policy.decay_step_points,policy.baseline_score-prev) ELSE 0 END;
    IF NEW.computed_delta<>expected THEN RAISE EXCEPTION 'incorrect inactivity delta' USING ERRCODE='23514'; END IF;
  END IF;
  expected=LEAST(policy.ceiling_score,GREATEST(policy.floor_score,prev+NEW.computed_delta));
  IF NEW.result_score<>expected THEN RAISE EXCEPTION 'score must be clamped to the versioned scale' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_check_score_snapshot() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE s score_snapshots; run credit_recalculation_runs; evt credit_score_events; policy score_policy_versions;
BEGIN
  IF TG_TABLE_NAME='credit_accounts' THEN
    IF NEW.current_snapshot_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM score_snapshots WHERE id=NEW.current_snapshot_id AND credit_account_id=NEW.id) THEN
      RAISE EXCEPTION 'snapshot belongs to another credit account' USING ERRCODE='23514'; END IF;
  ELSE
    s=NEW;
    SELECT * INTO run FROM credit_recalculation_runs WHERE id=s.recalculation_run_id;
    SELECT * INTO policy FROM score_policy_versions WHERE id=s.score_policy_version_id;
    IF run.credit_account_id<>s.credit_account_id OR run.score_policy_version_id<>s.score_policy_version_id OR run.status<>'completed' OR run.completed_at IS NULL THEN
      RAISE EXCEPTION 'snapshot run/account/policy mismatch' USING ERRCODE='23514'; END IF;
    IF s.last_event_id IS NULL THEN
      IF s.score<>policy.baseline_score OR EXISTS(SELECT 1 FROM credit_score_events WHERE recalculation_run_id=run.id) THEN
        RAISE EXCEPTION 'baseline snapshot must have no events' USING ERRCODE='23514'; END IF;
    ELSE
      SELECT * INTO evt FROM credit_score_events WHERE id=s.last_event_id;
      IF evt.recalculation_run_id<>run.id OR evt.result_score<>s.score OR EXISTS(SELECT 1 FROM credit_score_events WHERE recalculation_run_id=run.id AND sequence>evt.sequence) THEN
        RAISE EXCEPTION 'snapshot must use the last score event' USING ERRCODE='23514'; END IF;
    END IF;
    IF s.verified_month_count<>(SELECT COUNT(DISTINCT c.period_start) FROM credit_score_events e JOIN credit_cycles c ON c.id=e.credit_cycle_id WHERE e.recalculation_run_id=run.id AND c.verified_month) THEN
      RAISE EXCEPTION 'verified tenure must count evidenced months, not payments or duplicate leases' USING ERRCODE='23514'; END IF;
  END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_check_report_subject() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS(SELECT 1 FROM score_snapshots s JOIN credit_accounts a ON a.id=s.credit_account_id
    WHERE s.id=NEW.score_snapshot_id AND a.tenant_identity_id=NEW.tenant_identity_id) THEN
    RAISE EXCEPTION 'report must belong to the same portable identity as its score' USING ERRCODE='23514'; END IF;
  IF NOT EXISTS(SELECT 1 FROM documents d WHERE d.id=NEW.artifact_document_id AND d.tenant_identity_id=NEW.tenant_identity_id AND d.document_type IN ('credit_report','rent_report')) THEN RAISE EXCEPTION 'Report artifact must be a private rent report for the same tenant' USING ERRCODE='23514';END IF;
  RETURN NEW;
END $$;

CREATE FUNCTION rw_check_consent_subject() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM tenant_identities i JOIN report_recipients r ON r.tenant_identity_id=i.id WHERE i.id=NEW.tenant_identity_id AND i.user_id=NEW.granted_by_user_id AND r.id=NEW.report_recipient_id) THEN RAISE EXCEPTION 'Consent must be granted by the tenant for their own recipient' USING ERRCODE='23514';END IF;
 IF TG_OP='UPDATE' AND (to_jsonb(OLD)-'revoked_at'-'updated_at')<>(to_jsonb(NEW)-'revoked_at'-'updated_at') THEN RAISE EXCEPTION 'Consent scope is immutable; issue new consent' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;
CREATE TRIGGER consent_subject BEFORE INSERT OR UPDATE ON tenant_consents FOR EACH ROW EXECUTE FUNCTION rw_check_consent_subject();
CREATE FUNCTION rw_check_report_grant() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE report credit_reports; consent tenant_consents;
BEGIN
 SELECT * INTO report FROM credit_reports WHERE id=NEW.credit_report_id;
 SELECT * INTO consent FROM tenant_consents WHERE id=NEW.tenant_consent_id;
 IF report.tenant_identity_id<>consent.tenant_identity_id OR consent.report_recipient_id<>NEW.report_recipient_id OR NEW.created_by_user_id<>consent.granted_by_user_id OR consent.purpose NOT IN ('report_sharing','rental_screening','credit_assessment')
 OR consent.revoked_at IS NOT NULL OR consent.granted_at>CURRENT_TIMESTAMP OR (consent.expires_at IS NOT NULL AND NEW.expires_at>consent.expires_at) OR NEW.expires_at>report.valid_until OR NEW.expires_at<=CURRENT_TIMESTAMP THEN
 RAISE EXCEPTION 'Report share must match tenant consent, recipient, purpose and expiry' USING ERRCODE='23514';END IF;
 IF TG_OP='UPDATE' AND (to_jsonb(OLD)-'revoked_at'-'updated_at')<>(to_jsonb(NEW)-'revoked_at'-'updated_at') THEN RAISE EXCEPTION 'Shared report scope is immutable; issue a new share' USING ERRCODE='23514';END IF;RETURN NEW;
END $$;

CREATE FUNCTION rw_freeze_payment() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF OLD.status='confirmed' AND (NEW.status<>OLD.status OR NEW.amount_minor<>OLD.amount_minor
    OR NEW.currency_code<>OLD.currency_code OR NEW.provider_account_id<>OLD.provider_account_id
    OR NEW.provider_reference<>OLD.provider_reference OR NEW.provider_paid_at IS DISTINCT FROM OLD.provider_paid_at
    OR NEW.verified_at IS DISTINCT FROM OLD.verified_at OR NEW.organization_id<>OLD.organization_id) THEN
    RAISE EXCEPTION 'confirmed payment evidence is immutable; record a reversal/date correction' USING ERRCODE='23514';
  END IF;
  IF OLD.tenant_profile_id IS NOT NULL AND NEW.tenant_profile_id IS DISTINCT FROM OLD.tenant_profile_id THEN
    RAISE EXCEPTION 'matched identity cannot be silently reassigned; use audited financial correction' USING ERRCODE='23514';
  END IF;
  IF OLD.property_id IS NOT NULL AND NEW.property_id IS DISTINCT FROM OLD.property_id THEN
    RAISE EXCEPTION 'verified payment beneficiary cannot be silently changed' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE FUNCTION rw_check_receipt() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF NOT EXISTS(SELECT 1 FROM payments WHERE id=NEW.payment_id AND status='confirmed'
    AND tenant_profile_id=NEW.tenant_profile_id AND amount_minor=NEW.amount_minor) THEN
    RAISE EXCEPTION 'receipt requires confirmed matched payment of the same amount' USING ERRCODE='23514'; END IF;
  RETURN NEW;
END $$;
CREATE FUNCTION rw_check_shares() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE parent uuid; point date; total integer; lease leases;
BEGIN
  IF TG_TABLE_NAME='lease_parties' THEN
    parent=CASE WHEN TG_OP='DELETE' THEN OLD.lease_id ELSE NEW.lease_id END;
    SELECT * INTO lease FROM leases WHERE id=parent;
    FOR point IN SELECT lease.starts_on UNION SELECT starts_on FROM lease_parties WHERE lease_id=parent
      UNION SELECT ends_on FROM lease_parties WHERE lease_id=parent AND ends_on IS NOT NULL LOOP
      SELECT COALESCE(SUM(rent_share_basis_points),0) INTO total FROM lease_parties WHERE lease_id=parent
        AND starts_on<=point AND (ends_on IS NULL OR ends_on>point);
      IF total>10000 OR (lease.status IN ('accepted','active') AND point>=lease.starts_on
          AND (lease.ends_on IS NULL OR point<lease.ends_on) AND total<>10000) THEN
        RAISE EXCEPTION 'liable lease shares must total 100%%, without duplicating rent' USING ERRCODE='23514'; END IF;
    END LOOP;
  ELSE
    parent=CASE WHEN TG_OP='DELETE' THEN OLD.property_id ELSE NEW.property_id END;
    FOR point IN SELECT starts_on FROM property_ownerships WHERE property_id=parent
      UNION SELECT ends_on FROM property_ownerships WHERE property_id=parent AND ends_on IS NOT NULL LOOP
      SELECT COALESCE(SUM(share_basis_points),0) INTO total FROM property_ownerships WHERE property_id=parent
        AND starts_on<=point AND (ends_on IS NULL OR ends_on>point);
      IF total>10000 THEN RAISE EXCEPTION 'property ownership exceeds 100%%' USING ERRCODE='23514'; END IF;
    END LOOP;
  END IF;
  RETURN NULL;
END $$;

-- Read at request time, not just when the share link was created. Recipient auth is
-- an additional application check; never expose this helper as a public token oracle.
CREATE FUNCTION rw_share_is_current(grant_id uuid, at_time timestamptz DEFAULT CURRENT_TIMESTAMP)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT EXISTS(SELECT 1 FROM report_share_grants g JOIN credit_reports r ON r.id=g.credit_report_id
 JOIN tenant_consents c ON c.id=g.tenant_consent_id WHERE g.id=grant_id AND g.revoked_at IS NULL
 AND g.expires_at>at_time AND r.valid_until>at_time AND c.revoked_at IS NULL
 AND c.granted_at<=at_time AND (c.expires_at IS NULL OR c.expires_at>at_time)
 AND NOT EXISTS(SELECT 1 FROM credit_reports newer WHERE newer.supersedes_report_id=r.id));
$$;

CREATE TRIGGER invoice_snapshot BEFORE UPDATE OR DELETE ON invoices FOR EACH ROW EXECUTE FUNCTION rw_freeze_issued_invoice();
CREATE TRIGGER invoice_line_snapshot BEFORE INSERT OR UPDATE OR DELETE ON invoice_lines FOR EACH ROW EXECUTE FUNCTION rw_freeze_issued_invoice();
CREATE TRIGGER obligation_snapshot BEFORE INSERT OR UPDATE OR DELETE ON payment_obligations FOR EACH ROW EXECUTE FUNCTION rw_freeze_issued_invoice();
CREATE CONSTRAINT TRIGGER billing_invoice AFTER INSERT OR UPDATE ON invoices DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_billing();
CREATE CONSTRAINT TRIGGER billing_obligation AFTER INSERT OR UPDATE ON payment_obligations DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_billing();
CREATE TRIGGER posting_parent_lock BEFORE INSERT OR UPDATE OR DELETE ON journal_postings FOR EACH ROW EXECUTE FUNCTION rw_lock_journal();
CREATE TRIGGER freeze_journal BEFORE UPDATE OR DELETE ON journal_entries FOR EACH ROW EXECUTE FUNCTION rw_freeze_journal();
CREATE CONSTRAINT TRIGGER journal_header_balance AFTER INSERT OR UPDATE ON journal_entries DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_journal();
CREATE CONSTRAINT TRIGGER journal_line_balance AFTER INSERT OR UPDATE OR DELETE ON journal_postings DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_journal();
CREATE CONSTRAINT TRIGGER validate_transfer AFTER INSERT OR UPDATE ON unit_transfers DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_transfer();
CREATE TRIGGER credit_source BEFORE INSERT ON credit_cycle_inputs FOR EACH ROW EXECUTE FUNCTION rw_check_credit_source();
CREATE TRIGGER credit_payment_source BEFORE INSERT ON credit_input_payments FOR EACH ROW EXECUTE FUNCTION rw_check_credit_payment_link();
CREATE CONSTRAINT TRIGGER credit_source_totals AFTER INSERT ON credit_cycle_inputs DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_credit_evidence_totals();
CREATE CONSTRAINT TRIGGER credit_payment_totals AFTER INSERT ON credit_input_payments DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_credit_evidence_totals();
CREATE TRIGGER credit_cycle_final BEFORE INSERT OR UPDATE ON credit_cycles FOR EACH ROW EXECUTE FUNCTION rw_finalize_credit_cycle();
CREATE TRIGGER protect_policy BEFORE UPDATE OR DELETE ON score_policy_versions FOR EACH ROW EXECUTE FUNCTION rw_freeze_policy();
CREATE TRIGGER protect_score_rules BEFORE INSERT OR UPDATE OR DELETE ON score_rules FOR EACH ROW EXECUTE FUNCTION rw_freeze_policy();
CREATE TRIGGER protect_market_rules BEFORE INSERT OR UPDATE OR DELETE ON credit_market_rules FOR EACH ROW EXECUTE FUNCTION rw_freeze_policy();
CREATE TRIGGER credit_event BEFORE INSERT ON credit_score_events FOR EACH ROW EXECUTE FUNCTION rw_validate_score_event();
CREATE TRIGGER account_snapshot BEFORE INSERT OR UPDATE ON credit_accounts FOR EACH ROW EXECUTE FUNCTION rw_check_score_snapshot();
CREATE TRIGGER score_snapshot BEFORE INSERT ON score_snapshots FOR EACH ROW EXECUTE FUNCTION rw_check_score_snapshot();
CREATE TRIGGER report_grant BEFORE INSERT OR UPDATE ON report_share_grants FOR EACH ROW EXECUTE FUNCTION rw_check_report_grant();
CREATE TRIGGER report_subject BEFORE INSERT ON credit_reports FOR EACH ROW EXECUTE FUNCTION rw_check_report_subject();
CREATE TRIGGER protect_confirmed_payment BEFORE UPDATE ON payments FOR EACH ROW EXECUTE FUNCTION rw_freeze_payment();
CREATE TRIGGER confirmed_receipt BEFORE INSERT ON receipts FOR EACH ROW EXECUTE FUNCTION rw_check_receipt();
CREATE CONSTRAINT TRIGGER lease_party_shares AFTER INSERT OR UPDATE OR DELETE ON lease_parties DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_shares();
CREATE CONSTRAINT TRIGGER property_owner_shares AFTER INSERT OR UPDATE OR DELETE ON property_ownerships DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_shares();

DO $$DECLARE t text;BEGIN
  FOREACH t IN ARRAY ARRAY['payment_allocations','payment_reversals','refunds','obligation_adjustments'] LOOP
    EXECUTE format('CREATE TRIGGER parent_lock BEFORE INSERT OR UPDATE OR DELETE ON %I FOR EACH ROW EXECUTE FUNCTION rw_lock_financial_parents()',t);
    EXECUTE format('CREATE CONSTRAINT TRIGGER financial_conservation AFTER INSERT OR UPDATE OR DELETE ON %I DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_finance()',t);
  END LOOP;
  FOREACH t IN ARRAY ARRAY['deposit_movements','refunds'] LOOP
    IF t='deposit_movements' THEN EXECUTE format('CREATE TRIGGER parent_lock BEFORE INSERT ON %I FOR EACH ROW EXECUTE FUNCTION rw_lock_financial_parents()',t); END IF;
    EXECUTE format('CREATE CONSTRAINT TRIGGER deposit_conservation AFTER INSERT OR UPDATE ON %I DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_deposit()',t);
  END LOOP;
END $$;
CREATE CONSTRAINT TRIGGER payment_conservation AFTER INSERT OR UPDATE ON payments DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION rw_check_finance();
