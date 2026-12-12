import oracledb from "oracledb";

oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
oracledb.fetchAsString = [oracledb.DATE, oracledb.CLOB];

let pool: oracledb.Pool | null = null;

export async function getPool(): Promise<oracledb.Pool> {
  if (!pool) {
    pool = await oracledb.createPool({
      user: process.env.ORACLE_USER,
      password: process.env.ORACLE_PASSWORD,
      connectionString: process.env.ORACLE_CONNECT_STRING,
      poolMin: 2,
      poolMax: 10,
      poolIncrement: 1,
    });
  }
  return pool;
}

export async function executeQuery<T = any>(
  sql: string,
  binds: any = {},
  options: oracledb.ExecuteOptions = {}
): Promise<T[]> {
  const pool = await getPool();
  const connection = await pool.getConnection();
  try {
    const result = await connection.execute(sql, binds, options);
    return (result.rows as T[]) || [];
  } finally {
    await connection.close();
  }
}

export async function executeProcedure(
  procedureName: string,
  binds: any,
  options: oracledb.ExecuteOptions = { autoCommit: true }
): Promise<any> {
  const pool = await getPool();
  const connection = await pool.getConnection();
  try {
    const result = await connection.execute(procedureName, binds, options);
    return result.outBinds;
  } finally {
    await connection.close();
  }
}

export function cleanOracleError(error: any): string {
  const message = error?.message || String(error);
  // Strip ORA-xxxxx: prefix and return clean PL/SQL message
  const match = message.match(/ORA-\d+:\s*(.+)/);
  if (match) {
    return match[1].trim();
  }
  return message;
}
