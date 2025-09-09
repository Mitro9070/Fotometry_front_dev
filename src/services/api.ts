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
  SatelliteDetailDTO
} from '@/types/api';
import { logger } from '@/lib/logger';
import { mockSatellites, mockObservations, getMockObservationData } from '@/lib/mockData';
import { ENV_CONFIG } from '@/config/environment';

const API_BASE_URL = ENV_CONFIG.apiBaseUrl;

class ApiError extends Error {
  constructor(public status: number, message: string) {
    super(message);
    this.name = 'ApiError';
  }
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
  // Загрузка файлов (Ingest)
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

  // Наблюдения - убираем stationCode из параметров
  async getObservations(params: ObservationsListParams = {}): Promise<ObservationsListResponse> {
    const searchParams = new URLSearchParams();
    
    if (params.dateFrom) searchParams.append('dateFrom', params.dateFrom);
    if (params.dateTo) searchParams.append('dateTo', params.dateTo);
    // Убираем stationCode - он может не работать
    // if (params.stationCode) searchParams.append('stationCode', params.stationCode);
    if (params.page) searchParams.append('page', params.page.toString());
    if (params.limit) searchParams.append('limit', params.limit.toString());

    const url = `${API_BASE_URL}/observations${searchParams.toString() ? `?${searchParams.toString()}` : ''}`;
    logger.apiRequest('GET', url, params);

    try {
      const response = await fetch(url);
      if (!response.ok) {
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for observations');
        return { 
          data: mockObservations,
          total: mockObservations.length,
          page: 1,
          limit: 10,
          totalPages: 1
        };
      }
      const result = await handleResponse(response, 'GET', url);
      
      // Дополнительное логирование для отладки
      logger.debug('API', 'Observations response', {
        url,
        params,
        resultCount: result?.data?.length || 0,
        result
      });
      
      return result;
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for observations');
      return { 
        data: mockObservations,
        total: mockObservations.length,
        page: 1,
        limit: 10,
        totalPages: 1
      };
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
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for coordinates');
        const observation = mockObservations.find(obs => obs.id === observationId);
        if (observation) {
          return { coordinates: observation.coordinates };
        }
        return { coordinates: [] };
      }
      return handleResponse(response, 'GET', url);
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for coordinates');
      const observation = mockObservations.find(obs => obs.id === observationId);
      if (observation) {
        return { coordinates: observation.coordinates };
      }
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
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for filters');
        const observation = mockObservations.find(obs => obs.id === observationId);
        if (observation) {
          return observation.filters.map(filter => ({
            code: filter,
            name: `Filter ${filter}`,
            description: `Photometric filter ${filter}`
          }));
        }
        return [];
      }
      return handleResponse(response, 'GET', url);
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for filters');
      const observation = mockObservations.find(obs => obs.id === observationId);
      if (observation) {
        return observation.filters.map(filter => ({
          code: filter,
          name: `Filter ${filter}`,
          description: `Photometric filter ${filter}`
        }));
      }
      return [];
    }
  },

  // Временные ряды (сигналы и величины)
  async getSignals(observationId: number, filter: string): Promise<SignalsResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters/${filter}/series?type=signal`;
    logger.apiRequest('GET', url, { filter });

    try {
      const response = await fetch(url);
      if (!response.ok) {
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for signals');
        const observation = mockObservations.find(obs => obs.id === observationId);
        if (observation) {
          const mockData = getMockObservationData(observation.obsNumber);
          const magnitudes = mockData[filter as keyof typeof mockData] || [];
          // Преобразуем величины в сигналы (обратная зависимость)
          const signals = magnitudes.map(point => ({
            ...point,
            signal: Math.pow(10, -0.4 * point.magnitude) // Примерная формула
          }));
          return { signals };
        }
        return { signals: [] };
      }
      const data = await handleResponse(response, 'GET', url);
      // API возвращает массив напрямую, оборачиваем в объект
      return { signals: data };
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for signals');
      const observation = mockObservations.find(obs => obs.id === observationId);
      if (observation) {
        const mockData = getMockObservationData(observation.obsNumber);
        const magnitudes = mockData[filter as keyof typeof mockData] || [];
        // Преобразуем величины в сигналы (обратная зависимость)
        const signals = magnitudes.map(point => ({
          ...point,
          signal: Math.pow(10, -0.4 * point.magnitude) // Примерная формула
        }));
        return { signals };
      }
      return { signals: [] };
    }
  },

  async getMagnitudes(observationId: number, filter: string): Promise<MagnitudesResponse> {
    const url = `${API_BASE_URL}/observations/${observationId}/filters/${filter}/series?type=magnitude`;
    logger.apiRequest('GET', url, { filter });

    try {
      const response = await fetch(url);
      if (!response.ok) {
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for magnitudes');
        const observation = mockObservations.find(obs => obs.id === observationId);
        if (observation) {
          const mockData = getMockObservationData(observation.obsNumber);
          return { magnitudes: mockData[filter as keyof typeof mockData] || [] };
        }
        return { magnitudes: [] };
      }
      const data = await handleResponse(response, 'GET', url);
      // API возвращает массив напрямую, оборачиваем в объект
      return { magnitudes: data };
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for magnitudes');
      const observation = mockObservations.find(obs => obs.id === observationId);
      if (observation) {
        const mockData = getMockObservationData(observation.obsNumber);
        return { magnitudes: mockData[filter as keyof typeof mockData] || [] };
      }
      return { magnitudes: [] };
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
      const response = await fetch(url);
      if (!response.ok) {
        // Если API недоступен, возвращаем моковые данные
        logger.info('API', 'Using mock data for satellites');
        return { data: mockSatellites };
      }
      return handleResponse(response, 'GET', url);
    } catch (error) {
      logger.info('API', 'API unavailable, using mock data for satellites');
      return { data: mockSatellites };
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
    logger.apiRequest('GET', url);

    const response = await fetch(url);
    return handleResponse(response, 'GET', url);
  },

  // Загрузить данные спутника
  async fetchSatelliteData(noradId: string): Promise<SatelliteDetailDTO> {
    const url = `${API_BASE_URL}/satellites/fetch/${noradId}`;
    logger.apiRequest('POST', url);

    const response = await fetch(url, {
      method: 'POST',
    });
    return handleResponse(response, 'POST', url);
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
