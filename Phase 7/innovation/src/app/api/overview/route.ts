import { NextResponse } from "next/server";
import { executeQuery } from "@/lib/oracle";

export async function GET() {
  try {
    // KPIs
    const kpiRows = await executeQuery<{
      TOTAL_REVENUE: number;
      ACTIVE_SUBS: number;
      TOTAL_STOCK: number;
    }>(`
      SELECT
        (SELECT NVL(SUM(total_amount), 0)
         FROM sales_transactions
         WHERE status = 'COMPLETED') AS total_revenue,
        (SELECT COUNT(*)
         FROM subscriptions
         WHERE status = 'ACTIVE') AS active_subs,
        (SELECT NVL(SUM(available_qty), 0)
         FROM daily_inventory) AS total_stock
      FROM DUAL
    `);

    // Recent sales
    const salesRows = await executeQuery<{
      TRANSACTION_ID: number;
      CUSTOMER_ID: number;
      TX_DATE: string;
      CHANNEL: string;
      PAYMENT_METHOD: string;
      TOTAL_AMOUNT: number;
      STATUS: string;
    }>(`
      SELECT transaction_id, customer_id, TO_CHAR(tx_date, 'YYYY-MM-DD HH24:MI') AS tx_date,
             channel, payment_method, total_amount, status
      FROM sales_transactions
      ORDER BY transaction_id DESC
      FETCH FIRST 15 ROWS ONLY
    `);

    // Inventory
    const inventoryRows = await executeQuery<{
      BATCH_ID: number;
      PRODUCT_ID: number;
      INTAKE_DATE: string;
      OPENING_QTY: number;
      AVAILABLE_QTY: number;
      QUALITY_STATUS: string;
    }>(`
      SELECT batch_id, product_id, TO_CHAR(intake_date, 'YYYY-MM-DD') AS intake_date,
             opening_qty, available_qty, quality_status
      FROM daily_inventory
      ORDER BY batch_id DESC
      FETCH FIRST 20 ROWS ONLY
    `);

    return NextResponse.json({
      kpi: kpiRows[0],
      recentSales: salesRows,
      inventory: inventoryRows,
    });
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
