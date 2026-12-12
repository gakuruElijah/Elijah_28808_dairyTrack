"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { BarChart3, Database, FileText, Activity } from "lucide-react";
import Image from "next/image";

const navItems = [
  { title: "Overview", url: "/", icon: BarChart3 },
  { title: "Sales", url: "#sales", icon: Activity },
  { title: "Inventory", url: "#inventory", icon: Database },
  { title: "Audit Log", url: "#audit", icon: FileText },
];

export default function Sidebar() {
  const pathname = usePathname();

  return (
    <aside className="flex h-screen w-64 shrink-0 flex-col border-r border-border bg-card text-foreground shadow-sm">
      <div className="flex h-16 items-center px-4 border-b border-border">
        <Link href="/" className="flex items-center gap-3 select-none focus-visible:outline-none">
          <Image src="/logo.png" alt="dairyTrack Logo" width={32} height={32} className="h-8 w-auto" />
          <span className="text-lg font-bold tracking-tight text-foreground leading-none">
            DAIRYTRACK
          </span>
        </Link>
      </div>

      <div className="no-scrollbar flex min-h-0 flex-1 flex-col overflow-auto">
        <div className="relative flex w-full min-w-0 flex-col p-2">
          <div className="flex h-8 shrink-0 items-center px-2 text-xs font-semibold uppercase tracking-wider text-muted-foreground">
            Navigation
          </div>
          <ul className="flex w-full min-w-0 flex-col gap-0.5 text-sm">
            {navItems.map((item) => {
              const Icon = item.icon;
              const isActive = pathname === item.url || (item.url !== "/" && pathname.includes(item.url));
              return (
                <li key={item.title} className="relative">
                  <a
                    href={item.url}
                    data-active={isActive}
                    className="flex w-full items-center gap-2 overflow-hidden p-2 text-left text-sm outline-none hover:bg-muted hover:text-foreground [&_svg]:size-4 [&_svg]:shrink-0 relative h-10 rounded transition-colors data-[active=true]:bg-primary/10 data-[active=true]:font-semibold data-[active=true]:text-primary data-[active=true]:before:absolute data-[active=true]:before:inset-y-0 data-[active=true]:before:left-0 data-[active=true]:before:w-0.5 data-[active=true]:before:bg-primary"
                  >
                    <Icon strokeWidth={1.8} />
                    <span>{item.title}</span>
                  </a>
                </li>
              );
            })}
          </ul>
        </div>
      </div>

      <div className="p-2">
        <div className="h-px bg-border" />
        <div className="mt-2 p-3 bg-muted rounded text-xs text-muted-foreground border border-border">
          <div className="font-semibold mb-1 text-foreground">Phase VII Innovation</div>
          <div>Oracle Database Live Demo</div>
        </div>
      </div>
    </aside>
  );
}
