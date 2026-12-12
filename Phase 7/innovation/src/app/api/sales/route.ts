import { NextResponse } from "next/server";
import { executeProcedure, cleanOracleError } from "@/lib/oracle";
import oracledb from "oracledb";

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const { channel, paymentMethod, batchId, quantity, unitPrice } = body;

    // Basic validation
    if (!channel || !paymentMethod || !quantity || !unitPrice) {
      return NextResponse.json(
        { message: "Missing required fields" },
        { status: 400 }
      );
    }

    const binds = {
      p_customer_id: { val: null, type: oracledb.NUMBER, dir: oracledb.BIND_IN },
      p_subscription_id: { val: null, type: oracledb.NUMBER, dir: oracledb.BIND_IN },
      p_channel: { val: channel, type: oracledb.STRING, dir: oracledb.BIND_IN },
      p_payment_method: { val: paymentMethod, type: oracledb.STRING, dir: oracledb.BIND_IN },
      p_quantity: { val: quantity, type: oracledb.NUMBER, dir: oracledb.BIND_IN },
      p_unit_price: { val: unitPrice, type: oracledb.NUMBER, dir: oracledb.BIND_IN },
      p_batch_id: { val: batchId || null, type: oracledb.NUMBER, dir: oracledb.BIND_INOUT },
      p_transaction_id: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
      p_line_total: { type: oracledb.NUMBER, dir: oracledb.BIND_OUT },
      p_status_msg: { type: oracledb.STRING, maxSize: 500, dir: oracledb.BIND_OUT },
    };

    const result = await executeProcedure(
      `BEGIN prc_record_sale(
        :p_customer_id, :p_subscription_id, :p_channel, :p_payment_method,
        :p_quantity, :p_unit_price, :p_batch_id, :p_transaction_id,
        :p_line_total, :p_status_msg
      ); END;`,
      binds
    );

    return NextResponse.json({
      transactionId: result.p_transaction_id,
      lineTotal: result.p_line_total,
      batchId: result.p_batch_id,
      statusMsg: result.p_status_msg,
    });
  } catch (error: any) {
    const cleanMsg = cleanOracleError(error);
    return NextResponse.json({ message: cleanMsg }, { status: 409 });
  }
}
