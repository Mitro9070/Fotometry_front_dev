import { AnalyticsPanel } from "@/components/AnalyticsPanel";
import { TrendingUp } from "lucide-react";

const Analytics = () => {
  return (
    <div className="min-h-screen bg-cosmic">
      {/* Header */}
      <header className="border-b border-border bg-card/50 backdrop-blur-sm">
        <div className="container mx-auto px-6 py-4">
          <div className="flex items-center gap-3">
            <TrendingUp className="h-8 w-8 text-primary" />
            <div>
              <h1 className="text-2xl font-bold text-foreground">
                Аналитика наблюдений
              </h1>
              <p className="text-muted-foreground">
                Статистика и анализ фотометрических данных
              </p>
            </div>
          </div>
        </div>
      </header>

      <div className="container mx-auto px-6 py-6">
        <AnalyticsPanel />
      </div>
    </div>
  );
};

export default Analytics;


