import { useQuery } from '@tanstack/react-query';
import apiService from '@/services/api';

// Ключи для кэширования
export const analyticsKeys = {
  all: ['analytics'] as const,
  filters: () => [...analyticsKeys.all, 'filters'] as const,
  spectralPeaks: (filter?: string) => [...analyticsKeys.all, 'spectralPeaks', filter] as const,
  stats: () => [...analyticsKeys.all, 'stats'] as const,
  magnitudes: (filter?: string) => [...analyticsKeys.all, 'magnitudes', filter] as const,
};

// Хук для получения статистики по фильтрам
export function useAnalyticsFilters() {
  return useQuery({
    queryKey: analyticsKeys.filters(),
    queryFn: () => apiService.getAnalyticsFilters(),
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}

// Хук для получения спектральных пиков
export function useAnalyticsSpectralPeaks(filter?: string) {
  return useQuery({
    queryKey: analyticsKeys.spectralPeaks(filter),
    queryFn: () => apiService.getAnalyticsSpectralPeaks(filter),
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}

// Хук для получения общей статистики
export function useAnalyticsStats() {
  return useQuery({
    queryKey: analyticsKeys.stats(),
    queryFn: () => apiService.getAnalyticsStats(),
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}

// Хук для получения статистики звездных величин
export function useAnalyticsMagnitudes(filter?: string) {
  return useQuery({
    queryKey: analyticsKeys.magnitudes(filter),
    queryFn: () => apiService.getAnalyticsMagnitudes(filter),
    staleTime: 10 * 60 * 1000, // 10 минут
  });
}
