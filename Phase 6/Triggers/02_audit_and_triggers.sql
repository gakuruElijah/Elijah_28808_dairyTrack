/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;
SHOW USER;

-- Autonomous logger so DENIED entries persist even when DML is rolled back
CREATE OR REPLACE PROCEDURE prc_write_audit_log (
    p_table_name IN audit_log.table_name%TYPE,
    p_operation  IN audit_log.operation%TYPE,
    p_status     IN audit_log.status%TYPE,
    p_reason     IN audit_log.reason%TYPE
) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO audit_log (db_user, event_ts, table_name, operation, status, reason)
    VALUES (USER, SYSTIMESTAMP, p_table_name, p_operation, p_status, p_reason);
    COMMIT;
END prc_write_audit_log;
/

-- Simple statement-level trigger on SALES_TRANSACTIONS: blocks weekday/upcoming-holiday changes
CREATE OR REPLACE TRIGGER trg_sales_tx_guard_stmt
BEFORE INSERT OR UPDATE OR DELETE ON sales_transactions
DECLARE
    v_op     VARCHAR2(15);
    v_reason VARCHAR2(200);
BEGIN
    IF INSERTING THEN
        v_op := 'INSERT';
    ELSIF UPDATING THEN
        v_op := 'UPDATE';
    ELSE
        v_op := 'DELETE';
    END IF;

    v_reason := fn_is_restricted_day(SYSDATE);
    IF v_reason != 'ALLOWED_DAY' THEN
        prc_write_audit_log(
            'SALES_TRANSACTIONS',
            v_op,
            'DENIED',
            'Blocked by simple trigger: ' || v_reason || ' on ' || TO_CHAR(SYSDATE, 'YYYY-MM-DD')
        );
        RAISE_APPLICATION_ERROR(
            -20101,
            'Operation ' || v_op || ' on SALES_TRANSACTIONS is not allowed on weekdays (Mon-Fri) or public holidays of the upcoming month.'
        );
    END IF;
END trg_sales_tx_guard_stmt;
/

-- Compound trigger on TRANSACTION_ITEMS: enforces rule and logs ALLOWED / DENIED attempts
CREATE OR REPLACE TRIGGER trg_tx_items_compound
FOR INSERT OR UPDATE OR DELETE ON transaction_items
COMPOUND TRIGGER

    v_op         VARCHAR2(15);
    v_day_check  VARCHAR2(30);
    v_row_cnt    NUMBER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            v_op := 'INSERT';
        ELSIF UPDATING THEN
            v_op := 'UPDATE';
        ELSE
            v_op := 'DELETE';
        END IF;

        v_day_check := fn_is_restricted_day(SYSDATE);
        IF v_day_check != 'ALLOWED_DAY' THEN
            prc_write_audit_log(
                'TRANSACTION_ITEMS',
                v_op,
                'DENIED',
                'Blocked by compound trigger: ' || v_day_check
            );
            RAISE_APPLICATION_ERROR(
                -20102,
                'Operation ' || v_op || ' on TRANSACTION_ITEMS is denied on weekdays (Mon-Fri) or upcoming-month holidays.'
            );
        END IF;
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        v_row_cnt := v_row_cnt + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        prc_write_audit_log(
            'TRANSACTION_ITEMS',
            v_op,
            'ALLOWED',
            'Permitted on weekend/non-restricted day; rows affected: ' || v_row_cnt
        );
    END AFTER STATEMENT;

END trg_tx_items_compound;
/