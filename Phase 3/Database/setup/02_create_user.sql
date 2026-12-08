/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;

-- Create or update PDB admin user per lab convention
CREATE USER elijah_admin IDENTIFIED BY elijah
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP;

ALTER USER elijah_admin IDENTIFIED BY elijah;
GRANT DBA TO elijah_admin;

SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'ELIJAH_ADMIN';