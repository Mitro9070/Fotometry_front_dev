// Конфигурация для разработки
export const DEVELOPMENT_CONFIG = {
  // По умолчанию используем серверное окружение
  defaultApiEnvironment: 'server' as const,
  
  // URL для тестирования подключения к серверу
  serverTestUrl: 'http://45.12.73.86:5002/api/v1/satellites',
  
  // URL для тестирования локального подключения
  localTestUrl: 'http://localhost:5000/api/v1/satellites',
  
  // Настройки логирования
  enableApiLogging: true,
  enableEnvironmentLogging: true,
  
  // Настройки таймаутов
  apiTimeout: 15000,
  retryAttempts: 2,
};

// Функция для тестирования подключения к API
export const testApiConnection = async (url: string): Promise<boolean> => {
  try {
    const response = await fetch(url, {
      method: 'GET',
      signal: AbortSignal.timeout(5000), // 5 секунд таймаут для теста
    });
    return response.ok;
  } catch (error) {
    console.warn(`API connection test failed for ${url}:`, error);
    return false;
  }
};

// Функция для автоматического определения лучшего окружения
export const detectBestEnvironment = async (): Promise<'local' | 'server'> => {
  console.log('🔍 Detecting best API environment...');
  
  // Тестируем локальное подключение
  const localAvailable = await testApiConnection(DEVELOPMENT_CONFIG.localTestUrl);
  console.log(`🏠 Local API (localhost:5000): ${localAvailable ? '✅ Available' : '❌ Unavailable'}`);
  
  // Тестируем серверное подключение
  const serverAvailable = await testApiConnection(DEVELOPMENT_CONFIG.serverTestUrl);
  console.log(`🌐 Server API (45.12.73.86:5002): ${serverAvailable ? '✅ Available' : '❌ Unavailable'}`);
  
  // Выбираем лучшее окружение
  if (localAvailable && !serverAvailable) {
    console.log('🎯 Selected: Local environment (localhost:5000)');
    return 'local';
  } else if (serverAvailable) {
    console.log('🎯 Selected: Server environment (45.12.73.86:5002)');
    return 'server';
  } else {
    console.log('⚠️ No API available, defaulting to server environment');
    return 'server';
  }
};

