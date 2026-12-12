"use client";

import { useEffect, useState } from "react";
import { DollarSign, Users, Package } from "lucide-react";

type KPI = {
  TOTAL_REVENUE: number;
  ACTIVE_SUBS: number;
  TOTAL_STOCK: number;
};

export default function KPIStrip() {
  const [kpi, setKpi] = useState<KPI | null>(null);

  useEffect(() => {
    fetch("/api/overview")
      .then((r) => r.json())
      .then((data) => setKpi(data.kpi));
  }, []);

  if (!kpi) return <div className="text-center py-4 text-muted-foreground">Loading KPIs...</div>;

  return (
    <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
      <div className="border border-border bg-card p-6 rounded shadow-sm">
        <div className="flex items-center gap-3 mb-2">
          <div className="p-2 bg-primary/10 rounded">
            <DollarSign className="w-5 h-5 text-primary" strokeWidth={1.8} />
          </div>
          <span className="text-xs uppercase tracking-wider font-semibold text-muted-foreground">Total Revenue</span>
        </div>
        <div className="text-2xl font-bold text-foreground">{kpi.TOTAL_REVENUE.toLocaleString()} RWF</div>
      </div>

      <div className="border border-border bg-card p-6 rounded shadow-sm">
        <div className="flex items-center gap-3 mb-2">
          <div className="p-2 bg-primary/10 rounded">
            <Users className="w-5 h-5 text-primary" strokeWidth={1.8} />
          </div>
          <span className="text-xs uppercase tracking-wider font-semibold text-muted-foreground">Active Subscriptions</span>
        </div>
        <div className="text-2xl font-bold text-foreground">{kpi.ACTIVE_SUBS}</div>
      </div>

      <div className="border border-border bg-card p-6 rounded shadow-sm">
        <div className="flex items-center gap-3 mb-2">
          <div className="p-2 bg-primary/10 rounded">
            <Package className="w-5 h-5 text-primary" strokeWidth={1.8} />
          </div>
          <span className="text-xs uppercase tracking-wider font-semibold text-muted-foreground">Available Stock</span>
        </div>
        <div className="text-2xl font-bold text-foreground">{kpi.TOTAL_STOCK.toLocaleString()} L</div>
      </div>
    </div>
  );
}
