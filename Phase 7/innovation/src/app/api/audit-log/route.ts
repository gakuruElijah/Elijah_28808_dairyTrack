import { NextResponse } from "next/server";
import { executeQuery } from "@/lib/oracle";

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url);
  const statusFilter = searchParams.get("status") || "ALL";

  try {
    let sql = `
      SELECT audit_id, db_user, TO_CHAR(event_ts, 'YYYY-MM-DD HH24:MI:SS.FF2') AS event_ts,
             table_name, operation, status, reason
      FROM audit_log
    `;

    if (statusFilter !== "ALL") {
      sql += ` WHERE status = :status`;
    }

    sql += ` ORDER BY audit_id DESC FETCH FIRST 30 ROWS ONLY`;

    const binds = statusFilter !== "ALL" ? { status: statusFilter } : {};

    const rows = await executeQuery<{
      AUDIT_ID: number;
      DB_USER: string;
      EVENT_TS: string;
      TABLE_NAME: string;
      OPERATION: string;
      STATUS: string;
      REASON: string;
    }>(sql, binds);

    return NextResponse.json({ logs: rows });
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
