// Конфигурация API
export interface ApiConfig {
  baseUrl: string;
  timeout: number;
  retries: number;
}

// Конфигурации для разных окружений
export const API_CONFIGS = {
  // Локальная разработка
  local: {
    baseUrl: 'http://localhost:4001/api/v1',
    timeout: 10000,
    retries: 3
  },
  // Серверная разработка
  server: {
    baseUrl: 'http://45.12.73.86:5002/api/v1',
    timeout: 15000,
    retries: 2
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

// Получаем текущую конфигурацию API
export const getCurrentApiConfig = (): ApiConfig => {
  const environment = getCurrentEnvironment();
  return API_CONFIGS[environment];
};

// Экспортируем текущую конфигурацию
export const API_CONFIG = getCurrentApiConfig();

// Логирование текущей конфигурации
console.log(`🌐 API Environment: ${getCurrentEnvironment()}`);
console.log(`🔗 API Base URL: ${API_CONFIG.baseUrl}`);

