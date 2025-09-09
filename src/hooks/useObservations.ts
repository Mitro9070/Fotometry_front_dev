import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import apiService from '@/services/api';
import { ObservationsListParams, ObservationDTO } from '@/types/api';

// Ключи для кэширования
export const observationKeys = {
  all: ['observations'] as const,
  lists: () => [...observationKeys.all, 'list'] as const,
  list: (params: ObservationsListParams) => [...observationKeys.lists(), params] as const,
  details: () => [...observationKeys.all, 'detail'] as const,
  detail: (id: number) => [...observationKeys.details(), id] as const,
  signals: (id: number, filter: string) => [...observationKeys.detail(id), 'signals', filter] as const,
  magnitudes: (id: number, filter: string) => [...observationKeys.detail(id), 'magnitudes', filter] as const,
  coordinates: (id: number) => [...observationKeys.detail(id), 'coordinates'] as const,
  filters: (id: number) => [...observationKeys.detail(id), 'filters'] as const,
  spectralPeaks: (id: number, filter: string) => [...observationKeys.detail(id), 'spectralPeaks', filter] as const,
};

export const satelliteKeys = {
  all: ['satellites'] as const,
  lists: () => [...satelliteKeys.all, 'list'] as const,
  partitions: (satelliteNumber: string) => [...satelliteKeys.all, 'partitions', satelliteNumber] as const,
  detail: (noradId: string) => [...satelliteKeys.all, 'detail', noradId] as const,
};

// Хук для получения списка КА
export function useSatellites() {
  return useQuery({
    queryKey: satelliteKeys.lists(),
    queryFn: () => apiService.getSatellites(),
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}

// Хук для получения данных спутника по NORAD ID
export function useSatelliteByNoradId(noradId: string | null) {
  return useQuery({
    queryKey: satelliteKeys.detail(noradId!),
    queryFn: () => apiService.getSatelliteByNoradId(noradId!),
    enabled: !!noradId,
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}

// Хук для получения списка наблюдений
export function useObservations(params: ObservationsListParams = {}) {
  return useQuery({
    queryKey: observationKeys.list(params),
    queryFn: () => apiService.getObservations(params),
    staleTime: 5 * 60 * 1000, // 5 минут
  });
}

// Хук для получения детальной информации о наблюдении
export function useObservation(id: number | null) {
  return useQuery({
    queryKey: observationKeys.detail(id!),
    queryFn: () => apiService.getObservation(id!),
    enabled: !!id,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения фильтров наблюдения
export function useFilters(observationId: number | null) {
  return useQuery({
    queryKey: observationKeys.filters(observationId!),
    queryFn: () => apiService.getFilters(observationId!),
    enabled: !!observationId,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения сигналов
export function useSignals(observationId: number | null, filter: string) {
  return useQuery({
    queryKey: observationKeys.signals(observationId!, filter),
    queryFn: () => apiService.getSignals(observationId!, filter),
    enabled: !!observationId && !!filter,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения звездных величин
export function useMagnitudes(observationId: number | null, filter: string) {
  return useQuery({
    queryKey: observationKeys.magnitudes(observationId!, filter),
    queryFn: () => apiService.getMagnitudes(observationId!, filter),
    enabled: !!observationId && !!filter,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения координат
export function useCoordinates(observationId: number | null) {
  return useQuery({
    queryKey: observationKeys.coordinates(observationId!),
    queryFn: () => apiService.getCoordinates(observationId!),
    enabled: !!observationId,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для получения спектральных пиков
export function useSpectralPeaks(observationId: number | null, filter: string) {
  return useQuery({
    queryKey: observationKeys.spectralPeaks(observationId!, filter),
    queryFn: () => apiService.getSpectralPeaks(observationId!, filter),
    enabled: !!observationId && !!filter,
    staleTime: 5 * 60 * 1000,
  });
}

// Хук для создания наблюдения
export function useCreateObservation() {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (data: ObservationDTO) => apiService.createObservation(data),
    onSuccess: () => {
      // Инвалидируем кэш списка наблюдений
      queryClient.invalidateQueries({ queryKey: observationKeys.lists() });
    },
  });
}

// Хук для удаления наблюдения
export function useDeleteObservation() {
  const queryClient = useQueryClient();
  
  return useMutation({
    mutationFn: (id: number) => apiService.deleteObservation(id),
    onSuccess: (_, id) => {
      // Инвалидируем кэш списка наблюдений и детальной информации
      queryClient.invalidateQueries({ queryKey: observationKeys.lists() });
      queryClient.removeQueries({ queryKey: observationKeys.detail(id) });
    },
  });
}

export const useSatellitePartitions = (satelliteNumber: string | null) => {
  return useQuery({
    queryKey: satelliteKeys.partitions(satelliteNumber!),
    queryFn: () => apiService.getSatellitePartitions(satelliteNumber!),
    enabled: !!satelliteNumber,
    staleTime: 5 * 60 * 1000,
  });
};
