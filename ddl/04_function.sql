CREATE OR REPLACE FUNCTION course_core.payment_percent(p_approved numeric, p_paid numeric)
RETURNS numeric LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
 IF p_approved IS NULL OR p_paid IS NULL OR p_approved <= 0
    OR p_paid < 0 OR p_paid > p_approved THEN
   RETURN NULL;
 END IF;
 RETURN ROUND(100 * p_paid / p_approved, 2);
END;
$$;
SELECT course_core.payment_percent(100000,50000) AS normal_50,
       course_core.payment_percent(100000,100000) AS full_100,
       course_core.payment_percent(100000,0) AS zero_paid,
       course_core.payment_percent(0,0) AS zero_base_null,
       course_core.payment_percent(NULL,500) AS unknown_null,
       course_core.payment_percent(100,101) AS invalid_null,
       course_core.payment_percent(100,-1) AS negative_null;
