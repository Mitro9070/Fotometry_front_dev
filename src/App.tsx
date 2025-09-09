import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { TooltipProvider } from "@radix-ui/react-tooltip";
import { Toaster } from "@/components/ui/toaster";
import { useToast } from "@/hooks/use-toast";
import { logger } from "@/lib/logger";
import { Navigation } from "@/components/Navigation";
import { EnvironmentSwitcher } from "@/components/EnvironmentSwitcher";

// Pages
import Index from "@/pages/Index";
import Upload from "@/pages/Upload";
import Analytics from "@/pages/Analytics";
import Logs from "@/pages/Logs";
import NotFound from "@/pages/NotFound";

// Create a client
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});

function App() {
  const { toast } = useToast();

  // Логируем запуск приложения
  logger.info('App', 'Application started');

  return (
    <QueryClientProvider client={queryClient}>
      <TooltipProvider>
        <Router future={{ 
          v7_relativeSplatPath: true,
          v7_startTransition: true 
        }}>
          <div className="min-h-screen bg-background">
            <Navigation />
            <EnvironmentSwitcher />
            <Routes>
              <Route path="/" element={<Index />} />
              <Route path="/upload" element={<Upload />} />
              <Route path="/analytics" element={<Analytics />} />
              <Route path="/logs" element={<Logs />} />
              <Route path="*" element={<NotFound />} />
            </Routes>
          </div>
        </Router>
        <Toaster />
      </TooltipProvider>
    </QueryClientProvider>
  );
}

export default App;
