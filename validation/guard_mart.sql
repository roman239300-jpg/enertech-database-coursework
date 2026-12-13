-- Проверяем отсутствие пересечений всех версий, а не только дат фактов.
DO $$
BEGIN
 IF EXISTS (SELECT 1 FROM course_mart.dim_contractor a
            JOIN course_mart.dim_contractor b ON a.contractor_id=b.contractor_id
              AND a.contractor_key<b.contractor_key
            WHERE (a.valid_to IS NULL OR b.valid_from<a.valid_to)
              AND (b.valid_to IS NULL OR a.valid_from<b.valid_to)) THEN
  RAISE EXCEPTION 'Пересечение версий SCD-2';
 END IF;
 IF EXISTS (SELECT 1 FROM course_core.v_claim_summary s
            LEFT JOIN course_mart.dim_contractor d ON d.contractor_id=s.contractor_id
             AND s.incident_on>=d.valid_from AND (d.valid_to IS NULL OR s.incident_on<d.valid_to)
            GROUP BY s.claim_id HAVING count(d.contractor_key)<>1) THEN
  RAISE EXCEPTION 'Факту должна соответствовать ровно одна версия';
 END IF;
 IF EXISTS (SELECT 1 FROM course_core.v_claim_summary c
            FULL JOIN course_mart.v_claim_summary m USING(claim_id)
            WHERE c.claim_id IS NULL OR m.claim_id IS NULL
              OR ROW(c.project_id,c.project_name,c.type_id,c.type_name,c.contractor_id,c.contractor_name,
                     c.incident_on,c.assessed_amount,c.approved_amount,c.paid_amount,c.outstanding,c.doc_count)
                 IS DISTINCT FROM
                 ROW(m.project_id,m.project_name,m.type_id,m.type_name,m.contractor_id,m.contractor_name,
                     m.incident_on,m.assessed_amount,m.approved_amount,m.paid_amount,m.outstanding,m.doc_count)) THEN
  RAISE EXCEPTION 'Расхождение между основной моделью и витриной';
 END IF;
END;
$$;
