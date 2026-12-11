/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE PROCEDURE prc_record_sale (
    p_customer_id     IN     sales_transactions.customer_id%TYPE,
    p_subscription_id IN     sales_transactions.subscription_id%TYPE,
    p_channel         IN     sales_transactions.channel%TYPE,
    p_payment_method  IN     sales_transactions.payment_method%TYPE,
    p_quantity        IN     transaction_items.quantity%TYPE,
    p_unit_price      IN     transaction_items.unit_price%TYPE,
    p_batch_id        IN OUT transaction_items.batch_id%TYPE,
    p_transaction_id  OUT    sales_transactions.transaction_id%TYPE,
    p_line_total      OUT    sales_transactions.total_amount%TYPE,
    p_status_msg      OUT    VARCHAR2
) IS
    v_stock_status VARCHAR2(30);
    ex_stock_issue EXCEPTION;
BEGIN
    SAVEPOINT sp_start_sale;

    p_line_total := fn_calc_line_total(p_quantity, p_unit_price);

    IF p_batch_id IS NOT NULL THEN
        v_stock_status := fn_validate_batch_stock(p_batch_id, p_quantity);
        IF v_stock_status != 'AVAILABLE' THEN
            RAISE ex_stock_issue;
        END IF;

        UPDATE daily_inventory
        SET available_qty = available_qty - p_quantity
        WHERE batch_id = p_batch_id;
    END IF;

    INSERT INTO sales_transactions (
        customer_id, subscription_id, tx_date, channel, payment_method, total_amount, status
    ) VALUES (
        p_customer_id, p_subscription_id, SYSDATE, p_channel, p_payment_method, p_line_total, 'COMPLETED'
    ) RETURNING transaction_id INTO p_transaction_id;

    INSERT INTO transaction_items (
        transaction_id, batch_id, quantity, unit_price
    ) VALUES (
        p_transaction_id, p_batch_id, p_quantity, p_unit_price
    );

    COMMIT;
    p_status_msg := 'SUCCESS: Sale ' || p_transaction_id || ' recorded.';
EXCEPTION
    WHEN ex_stock_issue THEN
        ROLLBACK TO sp_start_sale;
        p_status_msg := 'FAILED: Batch stock check returned ' || v_stock_status;
        RAISE_APPLICATION_ERROR(-20010, p_status_msg);
    WHEN OTHERS THEN
        ROLLBACK TO sp_start_sale;
        p_status_msg := 'FAILED: ' || SQLERRM;
        RAISE_APPLICATION_ERROR(-20011, 'Could not complete sale: ' || SQLERRM);
END prc_record_sale;
/