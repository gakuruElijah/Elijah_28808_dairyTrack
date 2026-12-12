"use client";

import { useEffect, useState } from "react";
import { Package } from "lucide-react";

type Inventory = {
  BATCH_ID: number;
  PRODUCT_ID: number;
  INTAKE_DATE: string;
  OPENING_QTY: number;
  AVAILABLE_QTY: number;
  QUALITY_STATUS: string;
};

export default function InventoryTable() {
  const [inventory, setInventory] = useState<Inventory[]>([]);

  useEffect(() => {
    fetch("/api/overview")
      .then((r) => r.json())
      .then((data) => setInventory(data.inventory || []));
  }, []);

  return (
    <div className="border border-border bg-card p-6 rounded shadow-sm">
      <div className="flex items-center gap-3 mb-4">
        <div className="p-2 bg-primary/10 rounded">
          <Package className="w-5 h-5 text-primary" strokeWidth={1.8} />
        </div>
        <h2 className="text-lg font-semibold text-foreground">Daily Inventory</h2>
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="border-b border-border">
            <tr className="text-left">
              <th className="pb-2 font-semibold text-muted-foreground">Batch ID</th>
              <th className="pb-2 font-semibold text-muted-foreground">Product ID</th>
              <th className="pb-2 font-semibold text-muted-foreground">Intake Date</th>
              <th className="pb-2 font-semibold text-muted-foreground">Opening Qty</th>
              <th className="pb-2 font-semibold text-muted-foreground">Available Qty</th>
              <th className="pb-2 font-semibold text-muted-foreground">Quality</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-border">
            {inventory.map((item) => (
              <tr key={item.BATCH_ID} className="hover:bg-muted/50 transition-colors">
                <td className="py-2 text-foreground">{item.BATCH_ID}</td>
                <td className="py-2 text-foreground">{item.PRODUCT_ID}</td>
                <td className="py-2 text-muted-foreground">{item.INTAKE_DATE}</td>
                <td className="py-2 text-foreground">{item.OPENING_QTY}</td>
                <td className="py-2 text-foreground">{item.AVAILABLE_QTY}</td>
                <td className="py-2 text-foreground">{item.QUALITY_STATUS}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
