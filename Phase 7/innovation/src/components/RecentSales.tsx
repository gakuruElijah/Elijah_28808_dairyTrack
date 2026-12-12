"use client";

import { useEffect, useState } from "react";
import { Receipt } from "lucide-react";

type Sale = {
  TRANSACTION_ID: number;
  CUSTOMER_ID: number;
  TX_DATE: string;
  CHANNEL: string;
  PAYMENT_METHOD: string;
  TOTAL_AMOUNT: number;
  STATUS: string;
};

export default function RecentSales() {
  const [sales, setSales] = useState<Sale[]>([]);

  useEffect(() => {
    fetch("/api/overview")
      .then((r) => r.json())
      .then((data) => setSales(data.recentSales || []));
  }, []);

  return (
    <div className="border border-border bg-card p-6 rounded shadow-sm">
      <div className="flex items-center gap-3 mb-4">
        <div className="p-2 bg-primary/10 rounded">
          <Receipt className="w-5 h-5 text-primary" strokeWidth={1.8} />
        </div>
        <h2 className="text-lg font-semibold text-foreground">Recent Sales</h2>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="border-b border-border">
            <tr className="text-left">
              <th className="pb-2 font-semibold text-muted-foreground">Transaction ID</th>
              <th className="pb-2 font-semibold text-muted-foreground">Customer ID</th>
              <th className="pb-2 font-semibold text-muted-foreground">Date</th>
              <th className="pb-2 font-semibold text-muted-foreground">Channel</th>
              <th className="pb-2 font-semibold text-muted-foreground">Payment</th>
              <th className="pb-2 font-semibold text-muted-foreground">Total (RWF)</th>
              <th className="pb-2 font-semibold text-muted-foreground">Status</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-border">
            {sales.map((sale) => (
              <tr key={sale.TRANSACTION_ID} className="hover:bg-muted/50 transition-colors">
                <td className="py-2 text-foreground">{sale.TRANSACTION_ID}</td>
                <td className="py-2 text-foreground">{sale.CUSTOMER_ID || "—"}</td>
                <td className="py-2 text-muted-foreground">{sale.TX_DATE}</td>
                <td className="py-2 text-foreground">{sale.CHANNEL}</td>
                <td className="py-2 text-foreground">{sale.PAYMENT_METHOD}</td>
                <td className="py-2 text-foreground">{sale.TOTAL_AMOUNT.toLocaleString()}</td>
                <td className="py-2 text-foreground">{sale.STATUS}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
