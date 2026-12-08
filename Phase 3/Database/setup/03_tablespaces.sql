/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

ALTER SESSION SET CONTAINER = c_28808_elijah_dairytrack_db;
SHOW CON_NAME;

-- 1. Data tablespace: 100M, AUTOEXTEND ON NEXT 10M MAXSIZE 1G
CREATE TABLESPACE dairytrack_data
  DATAFILE 'C:\APP\ELIJAH\ORADATA\ORCL\c_28808_elijah_dairytrack_db\dairytrack_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- 2. Index tablespace: 50M, AUTOEXTEND ON NEXT 10M MAXSIZE 500M
CREATE TABLESPACE dairytrack_idx
  DATAFILE 'C:\APP\ELIJAH\ORADATA\ORCL\c_28808_elijah_dairytrack_db\dairytrack_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- 3. Temporary tablespace: 50M, AUTOEXTEND ON NEXT 10M MAXSIZE 500M
CREATE TEMPORARY TABLESPACE dairytrack_temp
  TEMPFILE 'C:\APP\ELIJAH\ORADATA\ORCL\c_28808_elijah_dairytrack_db\dairytrack_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL;

-- Assign default & temporary tablespaces and unlimited quotas on data & index tablespaces
ALTER USER elijah_admin
  DEFAULT TABLESPACE dairytrack_data
  TEMPORARY TABLESPACE dairytrack_temp;

ALTER USER elijah_admin QUOTA UNLIMITED ON dairytrack_data;
ALTER USER elijah_admin QUOTA UNLIMITED ON dairytrack_idx;