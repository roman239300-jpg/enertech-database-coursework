-- Проверка результатов, а не только их визуальный вывод.
DO $$
BEGIN
 IF course_core.payment_percent(100000,50000) IS DISTINCT FROM 50::numeric
 OR course_core.payment_percent(100000,100000) IS DISTINCT FROM 100::numeric
 OR course_core.payment_percent(100000,0) IS DISTINCT FROM 0::numeric
 OR course_core.payment_percent(0,0) IS NOT NULL
 OR course_core.payment_percent(NULL,500) IS NOT NULL
 OR course_core.payment_percent(100,NULL) IS NOT NULL
 OR course_core.payment_percent(100,101) IS NOT NULL
 OR course_core.payment_percent(100,-1) IS NOT NULL THEN
  RAISE EXCEPTION 'Ошибка проверки payment_percent';
 END IF;
END;
$$;
SELECT 'OK' AS function_tests, 8 AS checked_cases;
