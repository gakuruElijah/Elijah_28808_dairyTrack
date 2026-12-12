"use client";

import { useEffect, useState } from "react";
import { FileText, RefreshCw } from "lucide-react";

type AuditEntry = {
  AUDIT_ID: number;
  DB_USER: string;
  EVENT_TS: string;
  TABLE_NAME: string;
  OPERATION: string;
  STATUS: string;
  REASON: string;
};

export default function AuditLog() {
  const [logs, setLogs] = useState<AuditEntry[]>([]);
  const [filter, setFilter] = useState("ALL");
  const [loading, setLoading] = useState(false);

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const res = await fetch(`/api/audit-log?status=${filter}`);
      const data = await res.json();
      setLogs(data.logs || []);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchLogs();
  }, [filter]);

  return (
    <div className="border border-border bg-card p-6 rounded shadow-sm">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-3">
          <div className="p-2 bg-primary/10 rounded">
            <FileText className="w-5 h-5 text-primary" strokeWidth={1.8} />
          </div>
          <h2 className="text-lg font-semibold text-foreground">Audit Log</h2>
        </div>
        <button
          onClick={fetchLogs}
          disabled={loading}
          className="flex items-center gap-2 border border-border bg-muted text-foreground px-4 py-2 rounded hover:bg-muted/80 disabled:opacity-50 shadow-sm"
        >
          <RefreshCw className={`w-4 h-4 ${loading ? "animate-spin" : ""}`} strokeWidth={1.8} />
          Refresh
        </button>
      </div>

      <div className="flex gap-2 mb-4">
        {["ALL", "ALLOWED", "DENIED"].map((f) => (
          <button
            key={f}
            onClick={() => setFilter(f)}
            className={`px-4 py-2 rounded text-sm font-medium shadow-sm ${
              filter === f
                ? "bg-primary text-primary-foreground"
                : "border border-border bg-background text-foreground hover:bg-muted"
            }`}
          >
            {f}
          </button>
        ))}
      </div>

      <div className="overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="border-b border-border">
            <tr className="text-left">
              <th className="pb-2 font-semibold text-muted-foreground">Audit ID</th>
              <th className="pb-2 font-semibold text-muted-foreground">DB User</th>
              <th className="pb-2 font-semibold text-muted-foreground">Event Time</th>
              <th className="pb-2 font-semibold text-muted-foreground">Table</th>
              <th className="pb-2 font-semibold text-muted-foreground">Operation</th>
              <th className="pb-2 font-semibold text-muted-foreground">Status</th>
              <th className="pb-2 font-semibold text-muted-foreground">Reason</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-border">
            {logs.map((log) => (
              <tr key={log.AUDIT_ID} className="hover:bg-muted/50 transition-colors">
                <td className="py-2 text-foreground">{log.AUDIT_ID}</td>
                <td className="py-2 text-foreground">{log.DB_USER}</td>
                <td className="py-2 text-muted-foreground">{log.EVENT_TS}</td>
                <td className="py-2 text-foreground">{log.TABLE_NAME}</td>
                <td className="py-2 text-foreground">{log.OPERATION}</td>
                <td className="py-2">
                  <span
                    className={`inline-block px-2 py-1 rounded text-xs font-medium ${
                      log.STATUS === "ALLOWED"
                        ? "bg-primary/20 text-primary border border-primary/30"
                        : "bg-orange-100 text-orange-800 border border-orange-200"
                    }`}
                  >
                    {log.STATUS}
                  </span>
                </td>
                <td className="py-2 text-xs text-muted-foreground">{log.REASON}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
