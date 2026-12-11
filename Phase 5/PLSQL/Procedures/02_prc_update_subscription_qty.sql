/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE PROCEDURE prc_update_subscription_qty (
    p_subscription_id IN     subscriptions.subscription_id%TYPE,
    p_new_daily_qty   IN OUT subscriptions.daily_qty%TYPE,
    p_prev_daily_qty  OUT    subscriptions.daily_qty%TYPE,
    p_status_msg      OUT    VARCHAR2
) IS
    ex_bad_qty EXCEPTION;
BEGIN
    IF p_new_daily_qty IS NULL OR p_new_daily_qty <= 0 THEN
        RAISE ex_bad_qty;
    END IF;

    SELECT daily_qty
    INTO p_prev_daily_qty
    FROM subscriptions
    WHERE subscription_id = p_subscription_id
    FOR UPDATE;

    UPDATE subscriptions
    SET daily_qty = p_new_daily_qty
    WHERE subscription_id = p_subscription_id;

    COMMIT;
    p_status_msg := 'UPDATED subscription ' || p_subscription_id || ' from ' || p_prev_daily_qty || ' to ' || p_new_daily_qty;
EXCEPTION
    WHEN ex_bad_qty THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20012, 'Subscription daily quantity must be greater than zero.');
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20013, 'Subscription ID not found: ' || p_subscription_id);
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20014, 'Subscription update error: ' || SQLERRM);
END prc_update_subscription_qty;
/