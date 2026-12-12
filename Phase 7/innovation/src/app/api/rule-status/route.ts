import { NextResponse } from "next/server";
import { executeQuery } from "@/lib/oracle";

export async function GET() {
  try {
    const rows = await executeQuery<{ STATUS: string }>(
      `SELECT fn_is_restricted_day(SYSDATE) AS status FROM DUAL`
    );
    const status = rows[0]?.STATUS || "UNKNOWN";
    return NextResponse.json({
      status,
      allowed: status === "ALLOWED_DAY",
    });
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
