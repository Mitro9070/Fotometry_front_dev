// Конфигурация окружения
export interface EnvironmentConfig {
  apiBaseUrl: string;
  apiTimeout: number;
  apiRetries: number;
}

// Получаем API URL из переменных окружения или используем дефолтное значение
const getApiBaseUrl = (): string => {
  // Приоритет: переменная окружения > дефолтное значение (localhost)
  return import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000/api/v1';
};

const getApiTimeout = (): number => {
  const timeout = import.meta.env.VITE_API_TIMEOUT;
  return timeout ? parseInt(timeout, 10) : 10000;
};

const getApiRetries = (): number => {
  const retries = import.meta.env.VITE_API_RETRIES;
  return retries ? parseInt(retries, 10) : 3;
};

// Получаем текущую конфигурацию
export const getCurrentConfig = (): EnvironmentConfig => {
  return {
    apiBaseUrl: getApiBaseUrl(),
    apiTimeout: getApiTimeout(),
    apiRetries: getApiRetries()
  };
};

// Экспортируем текущую конфигурацию
export const ENV_CONFIG = getCurrentConfig();

// Логирование текущей конфигурации
console.log(`🔗 API Base URL: ${ENV_CONFIG.apiBaseUrl}`);
