/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE PROCEDURE prc_bulk_generate_deliveries (
    p_tx_date       IN     DATE,
    p_processed_cnt IN OUT NUMBER,
    p_summary_msg   OUT    VARCHAR2
) IS
    CURSOR cur_active_subs IS
        SELECT s.subscription_id,
               s.customer_id,
               s.product_id,
               s.daily_qty,
               p.unit_price
        FROM subscriptions s
        JOIN products p ON p.product_id = s.product_id
        WHERE s.status = 'ACTIVE'
          AND p.is_active = 'Y'
          AND (s.end_date IS NULL OR s.end_date >= TRUNC(p_tx_date));

    TYPE t_sub_tab IS TABLE OF cur_active_subs%ROWTYPE;
    v_subs t_sub_tab;
BEGIN
    SAVEPOINT sp_bulk_start;
    p_processed_cnt := NVL(p_processed_cnt, 0);

    OPEN cur_active_subs;
    FETCH cur_active_subs BULK COLLECT INTO v_subs;
    CLOSE cur_active_subs;

    IF v_subs.COUNT > 0 THEN
        FORALL i IN 1 .. v_subs.COUNT
            INSERT INTO sales_transactions (
                customer_id, subscription_id, tx_date, channel, payment_method, total_amount, status
            ) VALUES (
                v_subs(i).customer_id,
                v_subs(i).subscription_id,
                TRUNC(p_tx_date),
                'HOME_DELIVERY',
                'MOBILE_MONEY',
                ROUND(v_subs(i).daily_qty * v_subs(i).unit_price, 2),
                'PENDING'
            );

        p_processed_cnt := p_processed_cnt + v_subs.COUNT;
    END IF;

    COMMIT;
    p_summary_msg := 'Bulk generated ' || v_subs.COUNT || ' home-delivery orders for ' || TO_CHAR(TRUNC(p_tx_date), 'YYYY-MM-DD');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO sp_bulk_start;
        RAISE_APPLICATION_ERROR(-20015, 'Bulk delivery generation failed: ' || SQLERRM);
END prc_bulk_generate_deliveries;
/