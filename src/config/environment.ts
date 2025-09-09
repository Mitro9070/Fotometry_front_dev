// Конфигурация окружения
export interface EnvironmentConfig {
  apiEnvironment: 'local' | 'server';
  apiBaseUrl: string;
  apiTimeout: number;
  apiRetries: number;
}

// Конфигурации для разных окружений
export const ENVIRONMENT_CONFIGS = {
  local: {
    apiEnvironment: 'local' as const,
    apiBaseUrl: 'http://localhost:5000/api/v1',
    apiTimeout: 10000,
    apiRetries: 3
  },
  server: {
    apiEnvironment: 'server' as const,
    apiBaseUrl: 'http://45.12.73.86:5002/api/v1',
    apiTimeout: 15000,
    apiRetries: 2
  }
} as const;

// Определяем текущее окружение
export const getCurrentEnvironment = (): 'local' | 'server' => {
  // Проверяем переменную окружения
  const env = import.meta.env.VITE_API_ENVIRONMENT;
  
  if (env === 'local') {
    return 'local';
  }
  
  // По умолчанию используем сервер
  return 'server';
};

// Асинхронная функция для определения лучшего окружения
export const getBestEnvironment = async (): Promise<'local' | 'server'> => {
  // Если переменная окружения явно задана, используем её
  const env = import.meta.env.VITE_API_ENVIRONMENT;
  if (env === 'local' || env === 'server') {
    return env;
  }
  
  // Иначе используем сервер по умолчанию
  return 'server';
};

// Получаем текущую конфигурацию
export const getCurrentConfig = (): EnvironmentConfig => {
  const environment = getCurrentEnvironment();
  return ENVIRONMENT_CONFIGS[environment];
};

// Экспортируем текущую конфигурацию
export const ENV_CONFIG = getCurrentConfig();

// Логирование текущей конфигурации
console.log(`🌐 API Environment: ${ENV_CONFIG.apiEnvironment}`);
console.log(`🔗 API Base URL: ${ENV_CONFIG.apiBaseUrl}`);
