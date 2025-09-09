import { useState, useEffect } from "react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { ScrollArea } from "@/components/ui/scroll-area";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { 
  FileText, 
  Download, 
  Trash2, 
  RefreshCw,
  AlertTriangle,
  Info,
  Bug,
  XCircle,
  CheckCircle
} from "lucide-react";
import { logger, LogLevel, LogEntry } from "@/lib/logger";

export function LogViewer() {
  const [logs, setLogs] = useState<LogEntry[]>([]);
  const [filterLevel, setFilterLevel] = useState<LogLevel | 'ALL'>('ALL');
  const [filterCategory, setFilterCategory] = useState<string>('ALL');
  const [stats, setStats] = useState(logger.getStats());

  const refreshLogs = () => {
    const filteredLogs = logger.getLogs(
      filterLevel === 'ALL' ? undefined : filterLevel,
      filterCategory === 'ALL' ? undefined : filterCategory,
      500
    );
    setLogs(filteredLogs);
    setStats(logger.getStats());
  };

  useEffect(() => {
    refreshLogs();
    const interval = setInterval(refreshLogs, 5000); // Обновляем каждые 5 секунд
    return () => clearInterval(interval);
  }, [filterLevel, filterCategory]);

  const clearLogs = () => {
    logger.clearLogs();
    refreshLogs();
  };

  const exportLogs = () => {
    const dataStr = logger.exportLogs();
    const dataBlob = new Blob([dataStr], { type: 'application/json' });
    const url = URL.createObjectURL(dataBlob);
    const link = document.createElement('a');
    link.href = url;
    link.download = `app-logs-${new Date().toISOString().split('T')[0]}.json`;
    link.click();
    URL.revokeObjectURL(url);
  };

  const getLevelIcon = (level: LogLevel) => {
    switch (level) {
      case LogLevel.DEBUG: return <Bug className="h-4 w-4 text-blue-500" />;
      case LogLevel.INFO: return <Info className="h-4 w-4 text-green-500" />;
      case LogLevel.WARN: return <AlertTriangle className="h-4 w-4 text-yellow-500" />;
      case LogLevel.ERROR: return <XCircle className="h-4 w-4 text-red-500" />;
      case LogLevel.FATAL: return <XCircle className="h-4 w-4 text-red-600" />;
      default: return <Info className="h-4 w-4" />;
    }
  };

  const getLevelBadge = (level: LogLevel) => {
    const levelNames = ['DEBUG', 'INFO', 'WARN', 'ERROR', 'FATAL'];
    const colors = {
      [LogLevel.DEBUG]: 'bg-blue-500/20 text-blue-400 border-blue-500/30',
      [LogLevel.INFO]: 'bg-green-500/20 text-green-400 border-green-500/30',
      [LogLevel.WARN]: 'bg-yellow-500/20 text-yellow-400 border-yellow-500/30',
      [LogLevel.ERROR]: 'bg-red-500/20 text-red-400 border-red-500/30',
      [LogLevel.FATAL]: 'bg-red-600/20 text-red-300 border-red-600/30',
    };

    return (
      <Badge className={colors[level]}>
        {levelNames[level]}
      </Badge>
    );
  };

  const formatTimestamp = (timestamp: string) => {
    return new Date(timestamp).toLocaleString('ru-RU');
  };

  return (
    <div className="space-y-4">
      {/* Заголовок и действия */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2">
          <FileText className="h-5 w-5 text-primary" />
          <h3 className="font-semibold">Логи приложения</h3>
        </div>
        <div className="flex items-center gap-2">
          <Button variant="outline" size="sm" onClick={refreshLogs}>
            <RefreshCw className="h-4 w-4 mr-1" />
            Обновить
          </Button>
          <Button variant="outline" size="sm" onClick={exportLogs}>
            <Download className="h-4 w-4 mr-1" />
            Экспорт
          </Button>
          <Button variant="outline" size="sm" onClick={clearLogs}>
            <Trash2 className="h-4 w-4 mr-1" />
            Очистить
          </Button>
        </div>
      </div>

      <Tabs defaultValue="logs" className="w-full">
        <TabsList className="grid w-full grid-cols-2">
          <TabsTrigger value="logs">Логи</TabsTrigger>
          <TabsTrigger value="stats">Статистика</TabsTrigger>
        </TabsList>

        <TabsContent value="logs" className="space-y-4">
          {/* Фильтры */}
          <Card className="p-4">
            <div className="flex items-center gap-4">
              <div className="flex items-center gap-2">
                <span className="text-sm font-medium">Уровень:</span>
                <Select value={filterLevel} onValueChange={(value) => setFilterLevel(value as LogLevel | 'ALL')}>
                  <SelectTrigger className="w-32">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="ALL">Все</SelectItem>
                    <SelectItem value={LogLevel.DEBUG}>DEBUG</SelectItem>
                    <SelectItem value={LogLevel.INFO}>INFO</SelectItem>
                    <SelectItem value={LogLevel.WARN}>WARN</SelectItem>
                    <SelectItem value={LogLevel.ERROR}>ERROR</SelectItem>
                    <SelectItem value={LogLevel.FATAL}>FATAL</SelectItem>
                  </SelectContent>
                </Select>
              </div>

              <div className="flex items-center gap-2">
                <span className="text-sm font-medium">Категория:</span>
                <Select value={filterCategory} onValueChange={setFilterCategory}>
                  <SelectTrigger className="w-40">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="ALL">Все</SelectItem>
                    {Object.keys(stats.byCategory).map(category => (
                      <SelectItem key={category} value={category}>
                        {category} ({stats.byCategory[category]})
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <div className="text-sm text-muted-foreground">
                Показано: {logs.length} логов
              </div>
            </div>
          </Card>

          {/* Список логов */}
          <Card>
            <ScrollArea className="h-96">
              <div className="p-4 space-y-2">
                {logs.length === 0 ? (
                  <div className="text-center text-muted-foreground py-8">
                    <FileText className="h-8 w-8 mx-auto mb-2 opacity-50" />
                    <p>Логи не найдены</p>
                  </div>
                ) : (
                  logs.map((log, index) => (
                    <div key={index} className="border rounded-lg p-3 space-y-2">
                      <div className="flex items-center justify-between">
                        <div className="flex items-center gap-2">
                          {getLevelIcon(log.level)}
                          {getLevelBadge(log.level)}
                          <Badge variant="outline">{log.category}</Badge>
                        </div>
                        <span className="text-xs text-muted-foreground">
                          {formatTimestamp(log.timestamp)}
                        </span>
                      </div>
                      
                      <div className="text-sm font-medium">{log.message}</div>
                      
                      {log.data && (
                        <div className="text-xs text-muted-foreground">
                          <details>
                            <summary className="cursor-pointer">Данные</summary>
                            <pre className="mt-1 p-2 bg-muted rounded text-xs overflow-x-auto">
                              {JSON.stringify(log.data, null, 2)}
                            </pre>
                          </details>
                        </div>
                      )}
                      
                      {log.error && (
                        <div className="text-xs text-red-500">
                          <details>
                            <summary className="cursor-pointer">Ошибка</summary>
                            <div className="mt-1 p-2 bg-red-50 rounded">
                              <div className="font-medium">{log.error.name}: {log.error.message}</div>
                              {log.error.stack && (
                                <pre className="mt-1 text-xs overflow-x-auto">
                                  {log.error.stack}
                                </pre>
                              )}
                            </div>
                          </details>
                        </div>
                      )}
                    </div>
                  ))
                )}
              </div>
            </ScrollArea>
          </Card>
        </TabsContent>

        <TabsContent value="stats" className="space-y-4">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            {/* Общая статистика */}
            <Card className="p-4">
              <h4 className="font-medium mb-3">Общая статистика</h4>
              <div className="space-y-2">
                <div className="flex justify-between">
                  <span>Всего логов:</span>
                  <span className="font-medium">{stats.total}</span>
                </div>
                <div className="flex justify-between">
                  <span>Ошибок:</span>
                  <span className="font-medium text-red-500">
                    {stats.byLevel['ERROR'] || 0 + stats.byLevel['FATAL'] || 0}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span>Предупреждений:</span>
                  <span className="font-medium text-yellow-500">
                    {stats.byLevel['WARN'] || 0}
                  </span>
                </div>
              </div>
            </Card>

            {/* По уровням */}
            <Card className="p-4">
              <h4 className="font-medium mb-3">По уровням</h4>
              <div className="space-y-2">
                {Object.entries(stats.byLevel).map(([level, count]) => (
                  <div key={level} className="flex justify-between">
                    <span>{level}:</span>
                    <span className="font-medium">{count}</span>
                  </div>
                ))}
              </div>
            </Card>

            {/* По категориям */}
            <Card className="p-4">
              <h4 className="font-medium mb-3">По категориям</h4>
              <div className="space-y-2">
                {Object.entries(stats.byCategory).map(([category, count]) => (
                  <div key={category} className="flex justify-between">
                    <span>{category}:</span>
                    <span className="font-medium">{count}</span>
                  </div>
                ))}
              </div>
            </Card>
          </div>

          {/* Последние ошибки */}
          {stats.recentErrors.length > 0 && (
            <Card className="p-4">
              <h4 className="font-medium mb-3">Последние ошибки</h4>
              <div className="space-y-2">
                {stats.recentErrors.map((log, index) => (
                  <div key={index} className="border rounded p-2">
                    <div className="flex items-center gap-2 mb-1">
                      {getLevelIcon(log.level)}
                      <span className="text-sm font-medium">{log.message}</span>
                    </div>
                    <div className="text-xs text-muted-foreground">
                      {log.category} • {formatTimestamp(log.timestamp)}
                    </div>
                  </div>
                ))}
              </div>
            </Card>
          )}
        </TabsContent>
      </Tabs>
    </div>
  );
}


