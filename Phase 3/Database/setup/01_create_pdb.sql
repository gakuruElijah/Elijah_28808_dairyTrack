/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME;

CREATE PLUGGABLE DATABASE c_28808_elijah_dairytrack_db
  ADMIN USER elijah_admin IDENTIFIED BY elijah
  ROLES = (DBA)
  FILE_NAME_CONVERT = (
    'C:\APP\ELIJAH\ORADATA\ORCL\PDBSEED\',
    'C:\APP\ELIJAH\ORADATA\ORCL\c_28808_elijah_dairytrack_db\'
  );

ALTER PLUGGABLE DATABASE c_28808_elijah_dairytrack_db OPEN;
ALTER PLUGGABLE DATABASE c_28808_elijah_dairytrack_db SAVE STATE;

SELECT name, open_mode
FROM v$pdbs
WHERE name = 'C_28808_ELIJAH_DAIRYTRACK_DB';