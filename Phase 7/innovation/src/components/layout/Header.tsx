"use client";

import { ChevronDown } from "lucide-react";

export default function Header() {
  return (
    <header className="sticky top-0 z-30 flex h-16 shrink-0 items-center justify-between gap-3 border-b border-border bg-card px-4 lg:px-6 shadow-sm">
      <div className="flex min-w-0 items-center gap-3" />
      <div className="flex items-center gap-0.5">
        <div className="relative">
          <div className="flex items-center justify-center gap-2">
            <div className="size-8 rounded-full border-2 border-primary bg-primary/10 flex items-center justify-center text-primary font-semibold text-sm">
              EA
            </div>
            <span className="hidden text-sm font-medium text-foreground sm:inline">ELIJAH_ADMIN</span>
            <ChevronDown className="size-4 text-muted-foreground" strokeWidth={1.8} />
          </div>
        </div>
      </div>
    </header>
  );
}
