/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE PACKAGE pkg_dairytrack_ops AS
    FUNCTION calc_order_value (
        p_qty   IN NUMBER,
        p_price IN NUMBER
    ) RETURN NUMBER;

    PROCEDURE restock_batch (
        p_batch_id    IN  daily_inventory.batch_id%TYPE,
        p_add_qty     IN  daily_inventory.opening_qty%TYPE,
        p_new_avail   OUT daily_inventory.available_qty%TYPE,
        p_result_msg  OUT VARCHAR2
    );
END pkg_dairytrack_ops;
/

CREATE OR REPLACE PACKAGE BODY pkg_dairytrack_ops AS

    -- Private helper function hidden from external callers
    FUNCTION fn_is_positive (p_val IN NUMBER) RETURN BOOLEAN IS
    BEGIN
        RETURN p_val IS NOT NULL AND p_val > 0;
    END fn_is_positive;

    FUNCTION calc_order_value (
        p_qty   IN NUMBER,
        p_price IN NUMBER
    ) RETURN NUMBER IS
    BEGIN
        IF NOT fn_is_positive(p_qty) OR NOT fn_is_positive(p_price) THEN
            RAISE_APPLICATION_ERROR(-20020, 'Order quantity and price must be positive.');
        END IF;
        RETURN ROUND(p_qty * p_price, 2);
    END calc_order_value;

    PROCEDURE restock_batch (
        p_batch_id    IN  daily_inventory.batch_id%TYPE,
        p_add_qty     IN  daily_inventory.opening_qty%TYPE,
        p_new_avail   OUT daily_inventory.available_qty%TYPE,
        p_result_msg  OUT VARCHAR2
    ) IS
    BEGIN
        IF NOT fn_is_positive(p_add_qty) THEN
            RAISE_APPLICATION_ERROR(-20021, 'Restock quantity must be positive.');
        END IF;

        UPDATE daily_inventory
        SET opening_qty   = opening_qty + p_add_qty,
            available_qty = available_qty + p_add_qty
        WHERE batch_id = p_batch_id
        RETURNING available_qty INTO p_new_avail;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20022, 'Batch not found: ' || p_batch_id);
        END IF;

        COMMIT;
        p_result_msg := 'Batch ' || p_batch_id || ' restocked; available qty = ' || p_new_avail;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END restock_batch;

END pkg_dairytrack_ops;
/