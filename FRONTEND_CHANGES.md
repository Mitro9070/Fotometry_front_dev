# 📝 Изменения Frontend API - Фильтрация наблюдений по NORAD ID

## ✅ Что изменено

### 1. **Типы данных** (`src/types/api.ts`)

Добавлены новые параметры для фильтрации наблюдений:

```typescript
export interface ObservationsListParams {
  noradId?: string;           // ✅ НОВОЕ - NORAD ID спутника (рекомендуется)
  satelliteId?: number;       // ✅ НОВОЕ - ID спутника в БД
  stationCode?: string;
  dateFrom?: string;
  dateTo?: string;
  obsNumber?: string;
  filterCode?: string;
  limit?: number;
  page?: number;
  offset?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}
```

### 2. **API Service** (`src/services/api.ts`)

Обновлен метод `getObservations` для поддержки новых параметров:

```typescript
async getObservations(params: ObservationsListParams = {}): Promise<ObservationsListResponse> {
  const searchParams = new URLSearchParams();
  
  // ✅ НОВОЕ - Поддержка фильтрации по NORAD ID (рекомендуется)
  if (params.noradId) searchParams.append('noradId', params.noradId);
  // ✅ НОВОЕ - Поддержка фильтрации по satelliteId
  if (params.satelliteId) searchParams.append('satelliteId', params.satelliteId.toString());
  
  // ... остальные параметры ...
  
  const url = `${API_BASE_URL}/observations?${searchParams.toString()}`;
  // ...
}
```

**Пример запроса:**
```
GET /api/v1/observations?noradId=28158&limit=100
```

### 3. **Компонент ObservationsList** (`src/components/ObservationsList.tsx`)

**ДО (❌ клиентская фильтрация):**
```typescript
// Получаем ВСЕ наблюдения
const { data: observationsData } = useObservations();

// Фильтруем на клиенте
const observationsWithFilters = observationsData?.data?.filter(obs => 
  obs.filters && obs.filters.length > 0 && 
  (!spacecraftId || obs.noradId === spacecraftId || obs.satelliteNumber === spacecraftId)
) || [];
```

**ПОСЛЕ (✅ серверная фильтрация):**
```typescript
// Фильтруем на СЕРВЕРЕ по NORAD ID
const { data: observationsData } = useObservations(
  spacecraftId ? { noradId: spacecraftId, limit: 100 } : { limit: 100 }
);

// Фильтруем только по наличию фильтров
const observationsWithFilters = observationsData?.data?.filter(obs => 
  obs.filters && obs.filters.length > 0
) || [];
```

## 🎯 Преимущества

1. **Производительность** - фильтрация на сервере, не грузим лишние данные
2. **Точность** - используем индексы БД для быстрого поиска
3. **Масштабируемость** - работает с любым количеством наблюдений
4. **Пагинация** - можно легко добавить постраничную загрузку

## 📊 Структура ответа API

```json
{
  "data": [
    {
      "id": 69,
      "station": {
        "code": "0021",
        "latitudeDeg": 45.543,
        "longitudeDeg": 73.3619
      },
      "obsDate": "2009-04-30",
      "obsNumber": "001210",
      "filters": ["B", "V", "R"],
      "satelliteId": 41,
      "satelliteNumber": "09043026",
      "noradId": "28158"
    }
  ],
  "pagination": {
    "total": 10,
    "page": 1,
    "pages": 1,
    "limit": 100
  }
}
```

## 🔧 Как использовать

### В компонентах:

```typescript
import { useObservations } from '@/hooks/useObservations';

// Получить все наблюдения спутника по NORAD ID
const { data, isLoading } = useObservations({ 
  noradId: '28158', 
  limit: 100 
});

// С дополнительными фильтрами
const { data, isLoading } = useObservations({ 
  noradId: '28158',
  dateFrom: '2009-04-22',
  dateTo: '2009-04-30',
  stationCode: '0021',
  limit: 50,
  page: 1
});

// Все наблюдения (без фильтра по спутнику)
const { data, isLoading } = useObservations({ limit: 100 });
```

### Напрямую через API:

```typescript
import apiService from '@/services/api';

// По NORAD ID
const result = await apiService.getObservations({ 
  noradId: '28158', 
  limit: 100 
});

console.log('Найдено наблюдений:', result.pagination.total);
console.log('Данные:', result.data);
```

## 🧪 Тестирование

### Через curl:
```bash
# Все наблюдения спутника
curl "http://localhost:5000/api/v1/observations?noradId=28158"

# С пагинацией
curl "http://localhost:5000/api/v1/observations?noradId=28158&page=1&limit=5"

# За период
curl "http://localhost:5000/api/v1/observations?noradId=28158&dateFrom=2009-04-30"
```

### В браузере (DevTools Console):
```javascript
// Открыть http://localhost:3000
// Выбрать спутник с NORAD ID = 28158
// Проверить логи в консоли:

// [INFO] [ObservationsList] Observations loaded from API
// {
//   spacecraftId: '28158',
//   total: 10,
//   loaded: 10,
//   withFilters: 10
// }
```

## 📝 Логирование

Добавлено детальное логирование для отладки:

```typescript
// В ObservationsList.tsx
logger.info('ObservationsList', 'Observations loaded from API', {
  spacecraftId: '28158',
  total: 10,              // Всего в БД
  loaded: 10,             // Загружено
  withFilters: 10         // С фильтрами
});

// В api.ts
logger.debug('API', 'Observations response', {
  url: 'http://localhost:5000/api/v1/observations?noradId=28158',
  params: { noradId: '28158', limit: 100 },
  resultCount: 10,
  totalInDB: 10
});
```

## 🐛 Отладка

Если наблюдения не отображаются:

1. **Проверьте консоль браузера** - должен быть лог `[INFO] [API] GET http://localhost:5000/api/v1/observations?noradId=...`
2. **Проверьте ответ API** - должен быть лог `[INFO] [ObservationsList] Observations loaded from API`
3. **Проверьте NORAD ID** - он должен совпадать с тем, что в БД
4. **Проверьте бэкенд** - `curl "http://localhost:5000/api/v1/observations?noradId=28158"`

## 📚 Swagger документация

Backend API: http://localhost:5000/api/docs

Раздел: **Observations - Наблюдения** → **GET /api/v1/observations**

## ✅ Результаты

- ✅ Фильтрация по NORAD ID работает
- ✅ Пагинация готова к использованию
- ✅ Логирование добавлено
- ✅ Производительность улучшена
- ✅ Совместимость с backend API

---

**Дата обновления:** 2025-10-21  
**Версия Backend API:** v1  
**Порт Backend:** 5000

