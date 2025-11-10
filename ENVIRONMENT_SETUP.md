# Настройка окружения API

## Обзор

Приложение поддерживает переключение между двумя окружениями API:

- **Локальное** (`local`): `http://localhost:4001/api/v1`
- **Серверное** (`server`): `http://45.12.73.86:5002/api/v1`

## Настройка

### 1. Переменные окружения

Создайте файл `.env` в корне проекта:

```bash
# API Configuration
VITE_API_ENVIRONMENT=server
```

Возможные значения:
- `local` - для работы с локальным бэкендом
- `server` - для работы с серверным бэкендом (по умолчанию)

### 2. Переключение через UI

В правом верхнем углу приложения есть переключатель окружения (🌐). Нажмите на него для переключения между окружениями.

### 3. Программное переключение

```typescript
import { ENV_CONFIG } from '@/config/environment';

// Получить текущую конфигурацию
console.log(ENV_CONFIG.apiBaseUrl); // http://45.12.73.86:5002/api/v1

// Получить текущее окружение
console.log(ENV_CONFIG.apiEnvironment); // 'server'
```

## Тестирование подключения

### Локальное подключение
```bash
curl http://localhost:4001/api/v1/satellites
```

### Серверное подключение
```bash
curl http://45.12.73.86:5002/api/v1/satellites
```

## CORS настройки

Сервер настроен для работы с:
- `http://localhost:3000` (локальная разработка)
- `http://45.12.73.86:3000` (фронтенд на сервере)
- `http://45.12.73.86:5002` (бэкенд)

## Доступные API endpoints

Все методы остаются теми же, что описаны в Swagger документации:

### Спутники
- `GET /api/v1/satellites` - получить все спутники
- `GET /api/v1/satellites/:id` - получить спутник по ID
- `GET /api/v1/satellites/norad/:noradId` - получить спутник по NORAD ID
- `POST /api/v1/satellites/fetch/:noradId` - загрузить данные спутника
- `POST /api/v1/satellites/:id/update-tle` - обновить TLE данные
- `GET /api/v1/satellites/:id/position` - получить текущее положение
- `GET /api/v1/satellites/:id/visibility` - получить видимость спутника

### Наблюдения
- `GET /api/v1/observations` - получить список наблюдений
- `GET /api/v1/observations/:id` - получить наблюдение по ID
- `DELETE /api/v1/observations/:id` - удалить наблюдение
- `GET /api/v1/observations/:id/coordinates` - получить координаты
- `GET /api/v1/observations/:id/filters` - получить фильтры
- `GET /api/v1/observations/:id/filters/:code/series` - получить временные ряды
- `GET /api/v1/observations/:id/filters/:code/spectra` - получить спектральные данные

### Аналитика
- `GET /api/v1/analytics/filters` - получить фильтры для аналитики
- `GET /api/v1/analytics/spectra` - получить спектральные пики
- `GET /api/v1/analytics/stats` - получить статистику
- `GET /api/v1/analytics/magnitudes` - получить величины

### Загрузка данных
- `POST /api/v1/ingest/file` - загрузить файл
- `POST /api/v1/ingest/json` - загрузить JSON данные
- `GET /api/v1/ingest/satellites` - получить спутники для загрузки
- `GET /api/v1/ingest/satellite/:satelliteNumber` - получить партиции спутника

## Логирование

Приложение логирует все переключения окружения и API запросы:

```typescript
import { logger } from '@/lib/logger';

// Логирование переключения окружения
logger.info('EnvironmentSwitcher', 'Environment changed', {
  from: 'local',
  to: 'server',
  apiUrl: 'http://45.12.73.86:5002/api/v1'
});
```

## Отладка

Для отладки подключения к API используйте консоль браузера:

```javascript
// Тест серверного API
fetch('http://45.12.73.86:5002/api/v1/satellites')
  .then(response => response.json())
  .then(data => console.log('Server API:', data))
  .catch(error => console.error('Server API Error:', error));

// Тест локального API
fetch('http://localhost:4001/api/v1/satellites')
  .then(response => response.json())
  .then(data => console.log('Local API:', data))
  .catch(error => console.error('Local API Error:', error));
```

