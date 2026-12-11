/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE FUNCTION fn_get_customer_active_subs (
    p_customer_id IN customers.customer_id%TYPE
) RETURN NUMBER IS
    v_cnt NUMBER := 0;
BEGIN
    IF p_customer_id IS NULL THEN
        RAISE_APPLICATION_ERROR(-20004, 'Customer ID cannot be NULL.');
    END IF;

    SELECT COUNT(*)
    INTO v_cnt
    FROM subscriptions
    WHERE customer_id = p_customer_id
      AND status = 'ACTIVE'
      AND (end_date IS NULL OR end_date >= TRUNC(SYSDATE));

    RETURN v_cnt;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20005, 'Error counting active subscriptions: ' || SQLERRM);
END fn_get_customer_active_subs;
/