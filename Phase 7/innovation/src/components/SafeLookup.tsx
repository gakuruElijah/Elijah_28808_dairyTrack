"use client";

import { useState } from "react";
import { Search } from "lucide-react";

export default function SafeLookup() {
  const [phone, setPhone] = useState("");
  const [result, setResult] = useState<any>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleLookup = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setResult(null);
    setError(null);

    try {
      const res = await fetch(`/api/customers/lookup?phone=${encodeURIComponent(phone)}`);
      const data = await res.json();

      if (!res.ok) {
        setError(data.message || "Customer not found");
      } else {
        setResult(data);
      }
    } catch (err: any) {
      setError(err.message || "Network error");
    } finally {
      setLoading(false);
    }
  };

  const testInjection = () => {
    setPhone("' OR '1'='1");
  };

  return (
    <div className="border border-border bg-card p-6 rounded shadow-sm">
      <div className="flex items-center gap-3 mb-4">
        <div className="p-2 bg-primary/10 rounded">
          <Search className="w-5 h-5 text-primary" strokeWidth={1.8} />
        </div>
        <h2 className="text-lg font-semibold text-foreground">Safe Customer Lookup</h2>
      </div>

      <form onSubmit={handleLookup} className="space-y-4">
        <div>
          <label className="block text-sm font-medium mb-1.5 text-foreground">Phone Number</label>
          <input
            type="text"
            value={phone}
            onChange={(e) => setPhone(e.target.value)}
            placeholder="Enter phone or test injection"
            required
            className="w-full border border-border bg-background text-foreground px-3 py-2 rounded focus:outline-none focus:ring-2 focus:ring-primary/50"
          />
        </div>

        <div className="flex gap-3">
          <button
            type="submit"
            disabled={loading}
            className="bg-primary text-primary-foreground px-6 py-2 rounded hover:bg-primary/90 disabled:opacity-50 font-medium shadow-sm"
          >
            {loading ? "Looking up..." : "Lookup"}
          </button>
          <button
            type="button"
            onClick={testInjection}
            className="border border-border bg-muted text-foreground px-6 py-2 rounded hover:bg-muted/80"
          >
            Test SQL Injection
          </button>
        </div>
      </form>

      {result && (
        <div className="mt-4 p-4 bg-primary/10 border border-primary/40 rounded">
          <div className="font-semibold mb-2 text-primary">Customer Found</div>
          <div className="text-sm space-y-1 text-foreground">
            <div>Name: {result.fullName}</div>
            <div>Type: {result.customerType}</div>
          </div>
        </div>
      )}

      {error && (
        <div className="mt-4 p-4 bg-orange-50 border border-orange-200 rounded">
          <div className="text-sm text-orange-700">{error}</div>
        </div>
      )}
    </div>
  );
}
