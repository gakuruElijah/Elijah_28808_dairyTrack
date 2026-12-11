/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE FUNCTION fn_validate_batch_stock (
    p_batch_id  IN daily_inventory.batch_id%TYPE,
    p_req_qty   IN transaction_items.quantity%TYPE
) RETURN VARCHAR2 IS
    v_avail_qty daily_inventory.available_qty%TYPE;
    v_quality   daily_inventory.quality_status%TYPE;
BEGIN
    IF p_batch_id IS NULL OR p_req_qty IS NULL OR p_req_qty <= 0 THEN
        RETURN 'INVALID_REQUEST';
    END IF;

    SELECT available_qty, quality_status
    INTO v_avail_qty, v_quality
    FROM daily_inventory
    WHERE batch_id = p_batch_id;

    IF v_quality != 'PASSED' THEN
        RETURN 'QUALITY_HOLD';
    ELSIF v_avail_qty < p_req_qty THEN
        RETURN 'INSUFFICIENT_STOCK';
    ELSE
        RETURN 'AVAILABLE';
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'BATCH_NOT_FOUND';
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20003, 'Batch validation failed: ' || SQLERRM);
END fn_validate_batch_stock;
/