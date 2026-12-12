import { NextResponse } from "next/server";
import { executeQuery } from "@/lib/oracle";

export async function GET() {
  try {
    const rows = await executeQuery<{ PDB: string }>(
      `SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb FROM DUAL`
    );
    return NextResponse.json({ ok: true, pdb: rows[0]?.PDB || "unknown" });
  } catch (error: any) {
    return NextResponse.json(
      { ok: false, error: error.message },
      { status: 500 }
    );
  }
}
