/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;

CREATE OR REPLACE FUNCTION fn_calc_line_total (
    p_quantity   IN transaction_items.quantity%TYPE,
    p_unit_price IN transaction_items.unit_price%TYPE
) RETURN NUMBER IS
    ex_invalid_input EXCEPTION;
BEGIN
    IF p_quantity IS NULL OR p_unit_price IS NULL OR p_quantity <= 0 OR p_unit_price <= 0 THEN
        RAISE ex_invalid_input;
    END IF;
    RETURN ROUND(p_quantity * p_unit_price, 2);
EXCEPTION
    WHEN ex_invalid_input THEN
        RAISE_APPLICATION_ERROR(-20001, 'Quantity and unit price must be positive numbers.');
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20002, 'Numeric overflow or invalid value while calculating line total.');
END fn_calc_line_total;
/