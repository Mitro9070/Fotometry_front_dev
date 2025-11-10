# Конфигурация окружения

## Настройка API

Приложение использует переменные окружения для настройки подключения к API.

### Способ 1: Переменные окружения Vite (рекомендуется)

1. Скопируйте файл `env.example` в `.env`:
   ```bash
   cp env.example .env
   ```

2. Отредактируйте `.env` файл:
   ```env
   VITE_API_BASE_URL=http://localhost:4001/api/v1
   VITE_API_TIMEOUT=10000
   VITE_API_RETRIES=3
   ```

3. Перезапустите dev-сервер:
   ```bash
   npm run dev
   ```

### Способ 2: Переменные окружения в командной строке

Для быстрого переключения между окружениями используйте переменные окружения напрямую:

**Windows (PowerShell):**
```powershell
$env:VITE_API_BASE_URL="http://localhost:4001/api/v1"; npm run dev
```

**Windows (CMD):**
```cmd
set VITE_API_BASE_URL=http://localhost:4001/api/v1 && npm run dev
```

**Linux/Mac:**
```bash
VITE_API_BASE_URL=http://localhost:4001/api/v1 npm run dev
```

### Доступные переменные

| Переменная | Описание | Значение по умолчанию |
|-----------|----------|----------------------|
| `VITE_API_BASE_URL` | Базовый URL API | `http://localhost:4001/api/v1` |
| `VITE_API_TIMEOUT` | Таймаут запросов (мс) | `10000` |
| `VITE_API_RETRIES` | Кол-во повторных попыток | `3` |

### Примеры конфигураций

#### Локальная разработка
```env
VITE_API_BASE_URL=http://localhost:4001/api/v1
```

#### Удаленный сервер
```env
VITE_API_BASE_URL=http://45.12.73.86:5002/api/v1
VITE_API_TIMEOUT=15000
VITE_API_RETRIES=2
```

## Проверка текущей конфигурации

Откройте консоль браузера (F12) и проверьте лог при запуске приложения:
```
🔗 API Base URL: http://localhost:4001/api/v1
```

## Важно

- ❌ **НЕ** коммитьте файл `.env` в git
- ✅ Файл `.env.example` можно коммитить как пример
- ✅ Все изменения применяются только после перезапуска dev-сервера
- ✅ Переменные окружения с префиксом `VITE_` доступны в браузере


