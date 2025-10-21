import {
  ObservationDTO,
  ObservationResponseDTO,
  ObservationsListResponse,
  ObservationsListParams,
  SignalsResponse,
  MagnitudesResponse,
  CoordinatesResponse,
  SpectralPeaksResponse,
  AnalyticsFiltersResponse,
  FileUploadDTO,
  SatellitesResponseDTO,
  SatelliteDetailDTO,
  SatelliteSearchResponse,
  SatelliteSearchResult,
  SatelliteUploadData,
  SatellitePosition
} from '@/types/api';
import { logger } from '@/lib/logger';
// import { mockSatellites, mockObservations, getMockObservationData } from '@/lib/mockData';
import { ENV_CONFIG } from '@/config/environment';

const API_BASE_URL = ENV_CONFIG.apiBaseUrl;

class ApiError extends Error {
  constructor(public status: number, message: string) {
    super(message);
    this.name = 'ApiError';
  }
}

// Функция повторных попыток подключения к бэкенду
async function fetchWithRetry(
  url: string,
  options: RequestInit = {},
  maxRetries: number = 3,
  retryDelay: number = 1000
): Promise<Response> {
  let lastError: Error | null = null;

  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      const response = await fetch(url, {
        ...options,
        headers: {
          'Content-Type': 'application/json',
          ...options.headers,
        },
      });
      return response;
    } catch (error) {
      lastError = error as Error;
      
      if (attempt < maxRetries) {
        logger.warn('API', `Попытка ${attempt}/${maxRetries} не удалась, повтор через ${retryDelay}ms...`, {
          url,
          error: lastError.message
        });
        await new Promise(resolve => setTimeout(resolve, retryDelay * attempt));
      }
    }
  }

  throw new Error(`Не удалось подключиться к бэкенду после ${maxRetries} попыток: ${lastError?.message || 'Unknown error'}`);
}

async function handleResponse<T>(response: Response, method: string, url: string): Promise<T> {
  if (!response.ok) {
    const errorText = await response.text();
    const error = new ApiError(response.status, errorText || `HTTP error! status: ${response.status}`);
    
    logger.apiError(method, url, error, {
      status: response.status,
      statusText: response.statusText,
      headers: Object.fromEntries(response.headers.entries())
    });
    
    throw error;
  }
  
  // Проверяем, есть ли контент в ответе
  const contentType = response.headers.get('content-type');
  if (contentType && contentType.includes('application/json')) {
    const data = await response.json();
    logger.apiResponse(method, url, response.status, data);
    return data;
  }
  
  logger.apiResponse(method, url, response.status);
  return {} as T;
}

// Методы для работы со спутниками
export const satelliteKeys = {
  all: ['satellites'] as const,
  lists: () => [...satelliteKeys.all, 'list'] as const,
  list: (filters: string) => [...satelliteKeys.lists(), { filters }] as const,
  details: () => [...satelliteKeys.all, 'detail'] as const,
  detail: (id: number) => [...satelliteKeys.details(), id] as const,
  byNoradId: (noradId: string) => [...satelliteKeys.all, 'norad', noradId] as const,
};

export const apiService = {
  // Поиск спутников по названию или NORAD ID в каталоге
  async searchSatellites(query: string): Promise<SatelliteSearchResponse> {
    const url = `${API_BASE_URL}/satellites/catalog/search?query=${encodeURIComponent(query)}`;
    logger.apiRequest('GET', url, { query });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Получить детальную информацию о спутнике из каталога по NORAD ID
  async getSatelliteCatalogDetails(noradId: string): Promise<{ success: boolean; satellite: SatelliteSearchData }> {
    const url = `${API_BASE_URL}/satellites/catalog/${noradId}`;
    logger.apiRequest('GET', url, { noradId });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Загрузка файлов с данными спутника (новый API)
  async uploadFileWithSatelliteData(
    file: File, 
    satelliteData: SatelliteUploadData, 
    position?: SatellitePosition, 
    source?: string
  ): Promise<{ id: number; filename: string }> {
    const url = `${API_BASE_URL}/ingest/file`;
    logger.apiRequest('POST', url, { 
      filename: file.name, 
      size: file.size,
      satelliteName: satelliteData.name,
      noradId: satelliteData.noradId
    });

    const formData = new FormData();
    formData.append('file', file);
    formData.append('satelliteData', JSON.stringify(satelliteData));
    
    if (position) {
      formData.append('position', JSON.stringify(position));
    }
    
    if (source) {
      formData.append('source', source);
    }

    const response = await fetch(url, {
      method: 'POST',
      body: formData,
    });

    return handleResponse(response, 'POST', url);
  },

  // Старый метод загрузки файлов (для совместимости)
  async uploadFile(data: FileUploadDTO): Promise<{ id: number; filename: string }> {
    const url = `${API_BASE_URL}/ingest/file`;
    logger.apiRequest('POST', url, { filename: data.file.name, size: data.file.size });

    const formData = new FormData();
    formData.append('file', data.file);

    const response = await fetch(url, {
      method: 'POST',
      body: formData,
    });

    return handleResponse(response, 'POST', url);
  },

  // Получение списка КА
  async getSatellites(): Promise<any[]> {
    const url = `${API_BASE_URL}/ingest/satellites`;
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Получение партиций конкретного КА
  async getSatellitePartitions(satelliteNumber: string): Promise<any[]> {
    const url = `${API_BASE_URL}/ingest/satellite/${satelliteNumber}`;
    logger.apiRequest('GET', url, { satelliteNumber });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Наблюдения - с поддержкой фильтрации по NORAD ID и satelliteId
  async getObservations(params: ObservationsListParams = {}): Promise<ObservationsListResponse> {
    const searchParams = new URLSearchParams();
    
    // ✅ НОВОЕ - Поддержка фильтрации по NORAD ID (рекомендуется)
    if (params.noradId) searchParams.append('noradId', params.noradId);
    // ✅ НОВОЕ - Поддержка фильтрации по satelliteId
    if (params.satelliteId) searchParams.append('satelliteId', params.satelliteId.toString());
    
    if (params.stationCode) searchParams.append('stationCode', params.stationCode);
    if (params.dateFrom) searchParams.append('dateFrom', params.dateFrom);
    if (params.dateTo) searchParams.append('dateTo', params.dateTo);
    if (params.obsNumber) searchParams.append('obsNumber', params.obsNumber);
    if (params.page) searchParams.append('page', params.page.toString());
    if (params.limit) searchParams.append('limit', params.limit.toString());
    if (params.sortBy) searchParams.append('sortBy', params.sortBy);
    if (params.sortOrder) searchParams.append('sortOrder', params.sortOrder);

    const url = `${API_BASE_URL}/observations${searchParams.toString() ? `?${searchParams.toString()}` : ''}`;
    logger.apiRequest('GET', url, params);

    try {
      const response = await fetchWithRetry(url);
      if (!response.ok) {
        logger.info('API', 'Observations API not available', { status: response.status });
        throw new Error('Observations API not available');
      }
      const result = await handleResponse(response, 'GET', url);
      
      // Дополнительное логирование для отладки
      logger.debug('API', 'Observations response', {
        url,
        params,
        resultCount: result?.data?.length || 0,
        totalInDB: result?.pagination?.total || 0,
        result
      });
      
      return result;
    } catch (error) {
      logger.info('API', 'Observations API error', { error: error.message });
      throw error;
    }
  },

  async getObservation(id: number): Promise<ObservationResponseDTO> {
    const url = `${API_BASE_URL}/observations/${id}`;
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  async deleteObservation(id: number): Promise<void> {
    const url = `${API_BASE_URL}/observations/${id}`;
    logger.apiRequest('DELETE', url);

    const response = await fetch(url, {
      method: 'DELETE',
    });

    if (!response.ok) {
      const error = new ApiError(response.status, `Failed to delete observation ${id}`);
      logger.apiError('DELETE', url, error);
      throw error;
    }

    logger.apiResponse('DELETE', url, response.status);
  },

  // Координаты
  async getCoordinates(observationId: number): Promise<CoordinatesResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/coordinates`;
    logger.apiRequest('GET', url);

    try {
      const response = await fetch(url);
      if (!response.ok) {
        logger.info('API', 'Coordinates API not available, returning empty array');
        return { coordinates: [] };
      }
      const data = await handleResponse(response, 'GET', url);
      logger.info('API', 'Coordinates response', { 
        observationId, 
        coordinatesCount: data.coordinates?.length || 0 
      });
      return data;
    } catch (error) {
      logger.info('API', 'Coordinates API error, returning empty array', { error: error.message });
      return { coordinates: [] };
    }
  },

  // Фильтры
  async getFilters(observationId: number): Promise<any[]> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters`;
    logger.apiRequest('GET', url);

    try {
      const response = await fetch(url);
      if (!response.ok) {
        logger.info('API', 'Filters API not available', { observationId, status: response.status });
        throw new Error('Filters API not available');
      }
      return handleResponse(response, 'GET', url);
    } catch (error) {
      logger.info('API', 'Filters API error', { observationId, error: error.message });
      throw error;
    }
  },

  // Временные ряды (сигналы и величины)
  async getSignals(observationId: number, filter: string): Promise<SignalsResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters/${filter}/series?type=signal`;
    logger.apiRequest('GET', url, { filter });

    try {
      const response = await fetch(url);
      if (!response.ok) {
        logger.info('API', 'Signals API not available', { observationId, filter, status: response.status });
        throw new Error('Signals API not available');
      }
      const data = await handleResponse(response, 'GET', url);
      // API возвращает массив напрямую, оборачиваем в объект
      return { signals: data };
    } catch (error) {
      logger.info('API', 'Signals API error', { observationId, filter, error: error.message });
      throw error;
    }
  },

  async getMagnitudes(observationId: number, filter: string): Promise<MagnitudesResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters/${filter}/series?type=magnitude`;
    logger.apiRequest('GET', url, { filter });

    try {
      const response = await fetch(url);
      if (!response.ok) {
        logger.info('API', 'Magnitudes API not available', { observationId, filter, status: response.status });
        throw new Error('Magnitudes API not available');
      }
      const data = await handleResponse(response, 'GET', url);
      // API возвращает массив напрямую, оборачиваем в объект
      return { magnitudes: data };
    } catch (error) {
      logger.info('API', 'Magnitudes API error', { observationId, filter, error: error.message });
      throw error;
    }
  },

  // Спектральные пики
  async getSpectralPeaks(observationId: number, filter: string): Promise<SpectralPeaksResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters/${filter}/spectra`;
    logger.apiRequest('GET', url, { filter });

    const response = await fetch(url);
    const data = await handleResponse(response, 'GET', url);
    // API возвращает массив напрямую, оборачиваем в объект
    return { peaks: data };
  },

  // Аналитика
  async getAnalyticsFilters(): Promise<AnalyticsFiltersResponse[]> {
    const url = `${API_BASE_URL}/analytics/filters`;
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  async getAnalyticsSpectralPeaks(filter?: string): Promise<SpectralPeaksResponse> {
    const url = filter 
      ? `${API_BASE_URL}/analytics/spectra?filterCode=${filter}`
      : `${API_BASE_URL}/analytics/spectra`;
    logger.apiRequest('GET', url, { filter });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  async getAnalyticsStats(): Promise<any> {
    const url = `${API_BASE_URL}/analytics/stats`;
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  async getAnalyticsMagnitudes(filter?: string): Promise<any[]> {
    const url = filter 
      ? `${API_BASE_URL}/analytics/magnitudes?filterCode=${filter}`
      : `${API_BASE_URL}/analytics/magnitudes`;
    logger.apiRequest('GET', url, { filter });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Получить все спутники
  async getAllSatellites(): Promise<SatellitesResponseDTO> {
    const url = `${API_BASE_URL}/satellites`;
    logger.apiRequest('GET', url);

    try {
      const response = await fetchWithRetry(url);
      if (!response.ok) {
        logger.info('API', 'Satellites API not available', { status: response.status });
        throw new Error('Satellites API not available');
      }
      const data = await handleResponse(response, 'GET', url);
      // API возвращает { success: true, data: [...], total: number }
      return {
        data: data.data || [],
        total: data.total || 0
      };
    } catch (error) {
      logger.info('API', 'Satellites API error', { error: error.message });
      throw error;
    }
  },

  // Получить спутник по ID
  async getSatelliteById(id: number): Promise<SatelliteDetailDTO> {
    const url = `${API_BASE_URL}/satellites/${id}`;
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Получить спутник по NORAD ID
  async getSatelliteByNoradId(noradId: string): Promise<SatelliteDetailDTO> {
    const url = `${API_BASE_URL}/satellites/norad/${noradId}`;
    logger.apiRequest('GET', url, { noradId });

    try {
      const response = await fetch(url);
      if (!response.ok) {
        logger.info('API', 'Satellite API not available', { noradId, status: response.status });
        throw new Error(`Satellite with NORAD ID ${noradId} not found`);
      }
      const data = await handleResponse(response, 'GET', url);
      logger.info('API', 'Satellite response', { 
        noradId, 
        satelliteId: data.id,
        hasObservations: data.observations?.length > 0,
        observationsCount: data.observations?.length || 0
      });
      return data;
    } catch (error) {
      logger.info('API', 'Satellite API error', { noradId, error: error.message });
      throw error;
    }
  },


  // Обновить TLE данные спутника
  async updateSatelliteTle(id: number): Promise<SatelliteDetailDTO> {
    const url = `${API_BASE_URL}/satellites/${id}/update-tle`;
    logger.apiRequest('POST', url);

    const response = await fetch(url, {
      method: 'POST',
    });
    return handleResponse(response, 'POST', url);
  },

  // Получить текущее положение спутника
  async getSatellitePosition(id: number, time?: string): Promise<SatellitePositionResponse> {
    const url = time 
      ? `${API_BASE_URL}/satellites/${id}/position?time=${encodeURIComponent(time)}`
      : `${API_BASE_URL}/satellites/${id}/position`;
    logger.apiRequest('GET', url, { time });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Получить видимость спутника с точки наблюдения
  async getSatelliteVisibility(
    id: number, 
    lat: number, 
    lon: number, 
    alt?: number, 
    time?: string
  ): Promise<SatelliteVisibilityResponse> {
    const params = new URLSearchParams({
      lat: lat.toString(),
      lon: lon.toString(),
    });
    
    if (alt !== undefined) {
      params.append('alt', alt.toString());
    }
    
    if (time) {
      params.append('time', time);
    }

    const url = `${API_BASE_URL}/satellites/${id}/visibility?${params.toString()}`;
    logger.apiRequest('GET', url, { lat, lon, alt, time });

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },
};

export default apiService;
