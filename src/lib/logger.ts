// Система логирования для фронтенда
export enum LogLevel {
  DEBUG = 0,
  INFO = 1,
  WARN = 2,
  ERROR = 3,
  FATAL = 4
}

export interface LogEntry {
  timestamp: string;
  level: LogLevel;
  category: string;
  message: string;
  data?: any;
  error?: Error;
}

class Logger {
  private logs: LogEntry[] = [];
  private maxLogs = 1000;
  private logLevel = LogLevel.INFO;
  private enabled = true;

  constructor() {
    this.loadFromStorage();
    // Логируем инициализацию
    this.info('System', 'Logger initialized');
  }

  private getTimestamp(): string {
    return new Date().toISOString();
  }

  private shouldLog(level: LogLevel): boolean {
    return this.enabled && level >= this.logLevel;
  }

  private addLog(level: LogLevel, category: string, message: string, data?: any, error?: Error) {
    if (!this.shouldLog(level)) return;

    const entry: LogEntry = {
      timestamp: this.getTimestamp(),
      level,
      category,
      message,
      data,
      error
    };

    this.logs.push(entry);

    // Ограничиваем количество логов в памяти
    if (this.logs.length > this.maxLogs) {
      this.logs = this.logs.slice(-this.maxLogs);
    }

    // Сохраняем в localStorage
    this.saveToStorage();

    // Записываем в файл через API
    this.writeToFile(entry);

    // Выводим в консоль
    const levelNames = ['DEBUG', 'INFO', 'WARN', 'ERROR', 'FATAL'];
    const levelName = levelNames[level];
    const prefix = `[${levelName}] [${category}]`;
    
    if (error) {
      console.error(prefix, message, data, error);
    } else if (level >= LogLevel.ERROR) {
      console.error(prefix, message, data);
    } else if (level >= LogLevel.WARN) {
      console.warn(prefix, message, data);
    } else {
      console.log(prefix, message, data);
    }
  }

  private async writeToFile(entry: LogEntry) {
    // Временно отключено для избежания ошибок подключения к API
    // try {
    //   const response = await fetch('http://localhost:5000/api/v1/logs', {
    //     method: 'POST',
    //     headers: {
    //       'Content-Type': 'application/json',
    //     },
    //     body: JSON.stringify({
    //       timestamp: entry.timestamp,
    //       level: LogLevel[entry.level],
    //       category: entry.category,
    //       message: entry.message,
    //       data: entry.data,
    //       error: entry.error ? {
    //         name: entry.error.name,
    //         message: entry.error.message,
    //         stack: entry.error.stack
    //       } : undefined
    //     })
    //   });

    //   if (!response.ok) {
    //     console.warn('Failed to write log to file:', response.status);
    //   }
    // } catch (error) {
    //   // Игнорируем ошибки записи в файл, чтобы не создавать бесконечный цикл
    //   console.warn('Failed to write log to file:', error);
    // }
  }

  private saveToStorage() {
    try {
      localStorage.setItem('app_logs', JSON.stringify(this.logs));
    } catch (error) {
      console.warn('Failed to save logs to localStorage:', error);
    }
  }

  private loadFromStorage() {
    try {
      const stored = localStorage.getItem('app_logs');
      if (stored) {
        this.logs = JSON.parse(stored);
      }
    } catch (error) {
      console.warn('Failed to load logs from localStorage:', error);
    }
  }

  // Основные методы логирования
  debug(category: string, message: string, data?: any) {
    this.addLog(LogLevel.DEBUG, category, message, data);
  }

  info(category: string, message: string, data?: any) {
    this.addLog(LogLevel.INFO, category, message, data);
  }

  warn(category: string, message: string, data?: any) {
    this.addLog(LogLevel.WARN, category, message, data);
  }

  error(category: string, message: string, data?: any, error?: Error) {
    this.addLog(LogLevel.ERROR, category, message, data, error);
  }

  fatal(category: string, message: string, data?: any, error?: Error) {
    this.addLog(LogLevel.FATAL, category, message, data, error);
  }

  // Специализированные методы
  apiRequest(method: string, url: string, data?: any) {
    this.info('API', `${method} ${url}`, data);
  }

  apiResponse(method: string, url: string, status: number, data?: any) {
    this.info('API', `${method} ${url} - ${status}`, data);
  }

  apiError(method: string, url: string, error: Error, context?: any) {
    this.error('API', `${method} ${url} failed`, context, error);
  }

  componentMount(componentName: string, props?: any) {
    this.debug('Component', `${componentName} mounted`, props);
  }

  componentUnmount(componentName: string) {
    this.debug('Component', `${componentName} unmounted`);
  }

  componentError(componentName: string, error: Error, props?: any) {
    this.error('Component', `${componentName} error`, props, error);
  }

  userAction(componentName: string, action: string, data?: any) {
    this.info('User', `${componentName} ${action}`, data);
  }

  // Утилиты
  getLogs(level?: LogLevel, category?: string): LogEntry[] {
    let filtered = this.logs;

    if (level !== undefined) {
      filtered = filtered.filter(log => log.level >= level);
    }

    if (category) {
      filtered = filtered.filter(log => log.category === category);
    }

    return filtered;
  }

  clearLogs() {
    this.logs = [];
    this.saveToStorage();
  }

  exportLogs(): string {
    return JSON.stringify(this.logs, null, 2);
  }

  setLogLevel(level: LogLevel) {
    this.logLevel = level;
  }

  enable() {
    this.enabled = true;
  }

  disable() {
    this.enabled = false;
  }

  getStats() {
    const stats = {
      total: this.logs.length,
      byLevel: {} as Record<string, number>,
      byCategory: {} as Record<string, number>,
      recentErrors: this.logs
        .filter(log => log.level >= LogLevel.ERROR)
        .slice(-10)
        .map(log => ({
          timestamp: log.timestamp,
          category: log.category,
          message: log.message
        }))
    };

    // Подсчет по уровням
    Object.values(LogLevel).forEach(level => {
      if (typeof level === 'string') {
        const count = this.logs.filter(log => LogLevel[log.level] === level).length;
        if (count > 0) {
          stats.byLevel[level] = count;
        }
      }
    });

    // Подсчет по категориям
    const categories = new Set(this.logs.map(log => log.category));
    categories.forEach(category => {
      const count = this.logs.filter(log => log.category === category).length;
      stats.byCategory[category] = count;
    });

    return stats;
  }
}

export const logger = new Logger();
