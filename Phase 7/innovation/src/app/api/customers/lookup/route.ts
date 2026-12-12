import { NextResponse } from "next/server";
import { executeProcedure, cleanOracleError } from "@/lib/oracle";
import oracledb from "oracledb";

export async function GET(request: Request) {
  const { searchParams } = new URL(request.url);
  const phone = searchParams.get("phone") || "";

  if (!phone) {
    return NextResponse.json({ message: "Phone required" }, { status: 400 });
  }

  try {
    const binds = {
      p_phone: { val: phone, type: oracledb.STRING, dir: oracledb.BIND_IN },
      p_full_name: { type: oracledb.STRING, maxSize: 120, dir: oracledb.BIND_OUT },
      p_cust_type: { type: oracledb.STRING, maxSize: 20, dir: oracledb.BIND_OUT },
    };

    const result = await executeProcedure(
      `BEGIN prc_safe_find_customer(:p_phone, :p_full_name, :p_cust_type); END;`,
      binds
    );

    return NextResponse.json({
      fullName: result.p_full_name,
      customerType: result.p_cust_type,
    });
  } catch (error: any) {
    const cleanMsg = cleanOracleError(error);
    return NextResponse.json({ message: cleanMsg }, { status: 404 });
  }
}
