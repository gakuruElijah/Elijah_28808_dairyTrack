"use client";

import { useState } from "react";
import { ShoppingCart } from "lucide-react";

export default function RecordSaleForm() {
  const [channel, setChannel] = useState("SHOP");
  const [paymentMethod, setPaymentMethod] = useState("CASH");
  const [batchId, setBatchId] = useState("");
  const [quantity, setQuantity] = useState("");
  const [unitPrice, setUnitPrice] = useState("");
  const [result, setResult] = useState<any>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setResult(null);
    setError(null);

    try {
      const res = await fetch("/api/sales", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          channel,
          paymentMethod,
          batchId: batchId ? parseInt(batchId) : null,
          quantity: parseFloat(quantity),
          unitPrice: parseFloat(unitPrice),
        }),
      });

      const data = await res.json();

      if (!res.ok) {
        setError(data.message || "Failed to record sale");
      } else {
        setResult(data);
        setBatchId("");
        setQuantity("");
        setUnitPrice("");
      }
    } catch (err: any) {
      setError(err.message || "Network error");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="border border-border bg-card p-6 rounded shadow-sm">
      <div className="flex items-center gap-3 mb-4">
        <div className="p-2 bg-primary/10 rounded">
          <ShoppingCart className="w-5 h-5 text-primary" strokeWidth={1.8} />
        </div>
        <h2 className="text-lg font-semibold text-foreground">Record Sale</h2>
      </div>

      <form onSubmit={handleSubmit} className="space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-sm font-medium mb-1.5 text-foreground">Channel</label>
            <select
              value={channel}
              onChange={(e) => setChannel(e.target.value)}
              className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
            >
              <option value="SHOP">SHOP</option>
              <option value="HOME_DELIVERY">HOME_DELIVERY</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium mb-1.5 text-foreground">Payment Method</label>
            <select
              value={paymentMethod}
              onChange={(e) => setPaymentMethod(e.target.value)}
              className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
            >
              <option value="CASH">CASH</option>
              <option value="MOBILE_MONEY">MOBILE_MONEY</option>
              <option value="CARD">CARD</option>
            </select>
          </div>

          <div>
            <label className="block text-sm font-medium mb-1.5 text-foreground">Batch ID</label>
            <input
              type="number"
              value={batchId}
              onChange={(e) => setBatchId(e.target.value)}
              placeholder="Optional"
              className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1.5 text-foreground">Quantity</label>
            <input
              type="number"
              step="0.01"
              value={quantity}
              onChange={(e) => setQuantity(e.target.value)}
              required
              className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
            />
          </div>

          <div>
            <label className="block text-sm font-medium mb-1.5 text-foreground">Unit Price (RWF)</label>
            <input
              type="number"
              step="0.01"
              value={unitPrice}
              onChange={(e) => setUnitPrice(e.target.value)}
              required
              className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
            />
          </div>
        </div>

        <button
          type="submit"
          disabled={loading}
          className="bg-primary text-primary-foreground px-6 py-2 rounded hover:bg-primary/90 disabled:opacity-50 font-medium shadow-sm"
        >
          {loading ? "Recording..." : "Record Sale"}
        </button>
      </form>

      {result && (
        <div className="mt-4 p-4 bg-primary/10 border border-primary/40 rounded">
          <div className="font-semibold mb-2 text-primary">Sale Recorded Successfully</div>
          <div className="text-sm space-y-1 text-foreground">
            <div>Transaction ID: {result.transactionId}</div>
            <div>Line Total: {result.lineTotal} RWF</div>
            <div>Batch ID: {result.batchId || "N/A"}</div>
            <div className="text-muted-foreground">{result.statusMsg}</div>
          </div>
        </div>
      )}

      {error && (
        <div className="mt-4 p-4 bg-orange-50 border border-orange-200 rounded">
          <div className="font-semibold mb-1 text-orange-900">Operation Blocked</div>
          <div className="text-sm text-orange-700">{error}</div>
        </div>
      )}
    </div>
  );
}
