import { LogViewer } from "@/components/LogViewer";
import { FileText } from "lucide-react";

const Logs = () => {
  return (
    <div className="min-h-screen bg-cosmic">
      {/* Header */}
      <header className="border-b border-border bg-card/50 backdrop-blur-sm">
        <div className="container mx-auto px-6 py-4">
          <div className="flex items-center gap-3">
            <FileText className="h-8 w-8 text-primary" />
            <div>
              <h1 className="text-2xl font-bold text-foreground">
                Логи приложения
              </h1>
              <p className="text-muted-foreground">
                Просмотр и анализ логов системы
              </p>
            </div>
          </div>
        </div>
      </header>

      <div className="container mx-auto px-6 py-6">
        <LogViewer />
      </div>
    </div>
  );
};

export default Logs;


