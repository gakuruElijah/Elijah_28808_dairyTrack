/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME;

SELECT con_id, name, open_mode
FROM v$pdbs
WHERE name = 'C_28808_ELIJAH_DAIRYTRACK_DB';

SELECT log_mode FROM v$database;

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'ELIJAH_ADMIN';

SELECT tablespace_name,
       ROUND(bytes / 1024 / 1024) AS size_mb,
       autoextensible,
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter WHERE name = 'db_block_size') / 1024 / 1024) AS next_mb,
       ROUND(maxbytes / 1024 / 1024) AS maxsize_mb
FROM dba_data_files
WHERE tablespace_name IN ('DAIRYTRACK_DATA', 'DAIRYTRACK_IDX')
UNION ALL
SELECT tablespace_name,
       ROUND(bytes / 1024 / 1024) AS size_mb,
       autoextensible,
       ROUND(increment_by * (SELECT TO_NUMBER(value) FROM v$parameter WHERE name = 'db_block_size') / 1024 / 1024) AS next_mb,
       ROUND(maxbytes / 1024 / 1024) AS maxsize_mb
FROM dba_temp_files
WHERE tablespace_name = 'DAIRYTRACK_TEMP';