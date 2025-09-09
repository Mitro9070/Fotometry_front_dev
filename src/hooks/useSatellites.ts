import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { apiService, satelliteKeys } from '@/services/api';
import { 
  SatelliteDTO, 
  SatelliteDetailDTO, 
  SatellitePositionResponse, 
  SatelliteVisibilityResponse 
} from '@/types/api';

// Хук для получения всех спутников
export function useSatellites() {
  return useQuery({
    queryKey: satelliteKeys.lists(),
    queryFn: () => apiService.getAllSatellites(),
    staleTime: 5 * 60 * 1000, // 5 минут
  });
}

// Хук для получения спутника по ID
export function useSatelliteById(id: number | null) {
  return useQuery({
    queryKey: satelliteKeys.detail(id || 0),
    queryFn: () => apiService.getSatelliteById(id!),
    enabled: !!id,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения спутника по NORAD ID
export function useSatelliteByNoradId(noradId: string | null) {
  return useQuery({
    queryKey: satelliteKeys.byNoradId(noradId || ''),
    queryFn: () => apiService.getSatelliteByNoradId(noradId!),
    enabled: !!noradId,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для загрузки данных спутника
export function useFetchSatelliteData(noradId: string | null) {
  return useQuery({
    queryKey: [...satelliteKeys.byNoradId(noradId || ''), 'fetch'],
    queryFn: () => apiService.fetchSatelliteData(noradId!),
    enabled: !!noradId,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для обновления TLE данных спутника
export function useUpdateSatelliteTle() {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (id: number) => apiService.updateSatelliteTle(id),
    onSuccess: (data, id) => {
      // Инвалидируем кэш для обновленного спутника
      queryClient.invalidateQueries({ queryKey: satelliteKeys.detail(id) });
      queryClient.invalidateQueries({ queryKey: satelliteKeys.lists() });
    },
  });
}

// Хук для получения положения спутника
export function useSatellitePosition(id: number | null, time?: string) {
  return useQuery({
    queryKey: [...satelliteKeys.detail(id || 0), 'position', time],
    queryFn: () => apiService.getSatellitePosition(id!, time),
    enabled: !!id,
    staleTime: 30 * 1000, // 30 секунд для позиции
  });
}

// Хук для получения видимости спутника
export function useSatelliteVisibility(
  id: number | null, 
  lat: number | null, 
  lon: number | null, 
  alt?: number, 
  time?: string
) {
  return useQuery({
    queryKey: [...satelliteKeys.detail(id || 0), 'visibility', lat, lon, alt, time],
    queryFn: () => apiService.getSatelliteVisibility(id!, lat!, lon!, alt, time),
    enabled: !!(id && lat !== null && lon !== null),
    staleTime: 30 * 1000, // 30 секунд для видимости
  });
}
