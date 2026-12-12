"use client";

import { useEffect, useState } from "react";
import { AlertCircle, CheckCircle } from "lucide-react";

export default function RuleBanner() {
  const [status, setStatus] = useState<string | null>(null);
  const[allowed, setAllowed] = useState<boolean>(false);

  useEffect(() => {
    fetch("/api/rule-status")
      .then((r) => r.json())
      .then((data) => {
        setStatus(data.status);
        setAllowed(data.allowed);
      });
  }, []);

  if (!status) return null;

  return (
    <div
      className={`px-6 py-4 border rounded shadow-sm ${
        allowed
          ? "bg-primary/10 border-primary/40 text-primary"
          : "bg-orange-50 border-orange-200 text-orange-900"
      }`}
    >
      <div className="flex items-center gap-3">
        {allowed ? (
          <CheckCircle className="w-5 h-5" strokeWidth={1.8} />
        ) : (
          <AlertCircle className="w-5 h-5" strokeWidth={1.8} />
        )}
        <div>
          <span className="font-semibold">
            {allowed ? "Write operations allowed" : "Write operations blocked"}
          </span>
          {!allowed && (
            <span className="ml-2 text-sm opacity-80">
              Reason: {status.replace(/_/g, " ").toLowerCase()}
            </span>
          )}
        </div>
      </div>
    </div>
  );
}
