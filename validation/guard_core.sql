-- Контроль фиксированного учебного набора. При нарушении запуск прекращается.
DO $$
BEGIN
 IF (SELECT count(*) FROM course_core.claims) < 1000 THEN
  RAISE EXCEPTION 'Недостаточно заявок';
 END IF;
 IF EXISTS (SELECT 1 FROM course_core.v_claim_summary
            WHERE paid_amount > COALESCE(approved_amount,0)) THEN
  RAISE EXCEPTION 'Оплата без согласования или сверх согласованного';
 END IF;
 IF EXISTS (SELECT 1 FROM course_core.claims c JOIN course_core.incidents i USING(incident_id)
            WHERE c.approved_on < i.incident_on OR c.approved_on > DATE '2026-12-03')
 OR EXISTS (SELECT 1 FROM course_core.incidents WHERE incident_on > DATE '2026-12-03')
 OR EXISTS (SELECT 1 FROM course_core.payments p JOIN course_core.claims c USING(claim_id)
            WHERE c.approved_on IS NULL OR p.paid_on < c.approved_on OR p.paid_on > DATE '2026-12-03')
 OR EXISTS (SELECT 1 FROM course_core.documents d JOIN course_core.claims c USING(claim_id)
            JOIN course_core.incidents i USING(incident_id)
            WHERE d.received_on < i.incident_on OR d.received_on > DATE '2026-12-03') THEN
  RAISE EXCEPTION 'Нарушена хронология или дата среза';
 END IF;
END;
$$;
