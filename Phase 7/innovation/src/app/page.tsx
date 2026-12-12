import Sidebar from "@/components/layout/Sidebar";
import Header from "@/components/layout/Header";
import RuleBanner from "@/components/RuleBanner";
import KPIStrip from "@/components/KPIStrip";
import RecordSaleForm from "@/components/RecordSaleForm";
import SafeLookup from "@/components/SafeLookup";
import InventoryTable from "@/components/InventoryTable";
import RecentSales from "@/components/RecentSales";
import AuditLog from "@/components/AuditLog";

export default function HomePage() {
  return (
    <div className="flex min-h-screen w-full bg-muted/30">
      <Sidebar />
      <div className="flex min-w-0 flex-1 flex-col bg-muted/30">
        <Header />
        <div className="mx-auto w-full max-w-[1344px] flex-1 px-2 py-6 sm:px-6 lg:px-8 lg:py-8">
          <div className="flex flex-col gap-6">
            <RuleBanner />
            
            <KPIStrip />

            <section id="sales">
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                <RecordSaleForm />
                <SafeLookup />
              </div>
            </section>

            <section id="inventory">
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                <InventoryTable />
                <RecentSales />
              </div>
            </section>

            <section id="audit">
              <AuditLog />
            </section>
          </div>
        </div>
      </div>
    </div>
  );
}
