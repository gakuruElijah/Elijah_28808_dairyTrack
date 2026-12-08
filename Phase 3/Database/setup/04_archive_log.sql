/*
 * Name: Gakuru Elijah
 * Student ID: 28808
 * Group: Group C (c)
 * Project Name: dairyTrack
 */

/*
 * Archive log mode applies to the entire Container Database (CDB$ROOT), not an
 * individual PDB, because all PDBs in a CDB share the same online redo log stream
 * and archiver background processes. Enabling ARCHIVELOG mode requires SYSDBA
 * privileges at the CDB level and a database restart.
 */

ALTER SESSION SET CONTAINER = CDB$ROOT;
SHOW CON_NAME;
ARCHIVE LOG LIST;
SELECT log_mode FROM v$database;

-- Local steps to enable ARCHIVELOG mode if your CDB is currently in NOARCHIVELOG:
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- ALTER PLUGGABLE DATABASE ALL SAVE STATE;
-- ARCHIVE LOG LIST;