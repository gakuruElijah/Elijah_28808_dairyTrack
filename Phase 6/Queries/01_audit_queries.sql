/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;

-- Recent audit attempts (ALLOWED vs DENIED)
SELECT audit_id,
       db_user,
       TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS.FF2') AS event_time,
       table_name,
       operation,
       status,
       reason
FROM audit_log
ORDER BY audit_id DESC;

-- Summary count by status and operation
SELECT status,
       operation,
       COUNT(*) AS attempt_count
FROM audit_log
GROUP BY status, operation
ORDER BY status, operation;