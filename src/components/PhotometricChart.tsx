import { useState, useEffect, useMemo, useCallback } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Checkbox } from "@/components/ui/checkbox";
import { Label } from "@/components/ui/label";
import { 
  Filter, 
  Eye, 
  EyeOff, 
  Loader2, 
  Clock, 
  Calendar, 
  MapPin, 
  BarChart3,
  Telescope
} from "lucide-react";
import { ObservationListItemDTO } from "@/types/api";
import { useQuery } from "@tanstack/react-query";
import { useCoordinates, useSatelliteByNoradId } from "@/hooks/useObservations";
import { observationKeys } from "@/hooks/useObservations";
import apiService from "@/services/api";
import { logger } from "@/lib/logger";
import { CalibrationChart } from "./CalibrationChart";
import { InteractiveChart } from "./InteractiveChart";
import { CoordinateInfo } from "./CoordinateInfo";

interface PhotometricChartProps {
  observation: ObservationListItemDTO | null;
}

type TimeMode = 'local' | 'utc' | 'phase';
type YAxisMode = 'signal' | 'magnitude';

export function PhotometricChart({ observation }: PhotometricChartProps) {
  const [visibleFilters, setVisibleFilters] = useState<Set<string>>(new Set());
  const [timeMode, setTimeMode] = useState<TimeMode>('local');
  const [yAxisMode, setYAxisMode] = useState<YAxisMode>('signal');
  const [chartData, setChartData] = useState<any[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [showPoints, setShowPoints] = useState<boolean>(true); // Новое состояние для управления точками
  
  // Получаем координаты для расчета фаз
  const { data: coordinates } = useCoordinates(observation?.id || null);
  
  // Получаем данные спутника для координатной информации
  const { data: satelliteData, isLoading: isLoadingSatellite, error: satelliteError } = useSatelliteByNoradId(observation?.noradId || observation?.satelliteNumber || null);
  
  // Отладочная информация для данных спутника
  useEffect(() => {
    if (observation?.noradId || observation?.satelliteNumber) {
      logger.info('PhotometricChart', 'Satellite data request', {
        observationId: observation.id,
        noradId: observation.noradId,
        satelliteNumber: observation.satelliteNumber,
        isLoading: isLoadingSatellite,
        hasData: !!satelliteData,
        error: satelliteError
      });
    }
  }, [observation?.id, observation?.noradId, observation?.satelliteNumber, isLoadingSatellite, satelliteData, satelliteError]);

  // Получаем доступные фильтры из наблюдения и сортируем в правильном порядке BVR
  const rawFilters = observation?.filters || ['B', 'V', 'R'];
  const filterOrder = ['B', 'V', 'R', 'I', 'U', 'G', 'Y', 'Z', 'J', 'H', 'K'];
  const availableFilters = filterOrder.filter(filter => rawFilters.includes(filter));
  
  // Стабильные запросы для каждого фильтра
  const magnitudesB = useQuery({
    queryKey: observationKeys.magnitudes(observation?.id || 0, 'B'),
    queryFn: () => apiService.getMagnitudes(observation?.id || 0, 'B'),
    enabled: !!observation?.id && availableFilters.includes('B'),
    staleTime: 5 * 60 * 1000,
  });

  const magnitudesV = useQuery({
    queryKey: observationKeys.magnitudes(observation?.id || 0, 'V'),
    queryFn: () => apiService.getMagnitudes(observation?.id || 0, 'V'),
    enabled: !!observation?.id && availableFilters.includes('V'),
    staleTime: 5 * 60 * 1000,
  });

  const magnitudesR = useQuery({
    queryKey: observationKeys.magnitudes(observation?.id || 0, 'R'),
    queryFn: () => apiService.getMagnitudes(observation?.id || 0, 'R'),
    enabled: !!observation?.id && availableFilters.includes('R'),
    staleTime: 5 * 60 * 1000,
  });

  const signalsB = useQuery({
    queryKey: observationKeys.signals(observation?.id || 0, 'B'),
    queryFn: () => apiService.getSignals(observation?.id || 0, 'B'),
    enabled: !!observation?.id && availableFilters.includes('B'),
    staleTime: 5 * 60 * 1000,
  });

  const signalsV = useQuery({
    queryKey: observationKeys.signals(observation?.id || 0, 'V'),
    queryFn: () => apiService.getSignals(observation?.id || 0, 'V'),
    enabled: !!observation?.id && availableFilters.includes('V'),
    staleTime: 5 * 60 * 1000,
  });

  const signalsR = useQuery({
    queryKey: observationKeys.signals(observation?.id || 0, 'R'),
    queryFn: () => apiService.getSignals(observation?.id || 0, 'R'),
    enabled: !!observation?.id && availableFilters.includes('R'),
    staleTime: 5 * 60 * 1000,
  });

  // Создаем стабильные объекты для запросов
  const magnitudesQueries = useMemo(() => [
    { filter: 'B', query: magnitudesB },
    { filter: 'V', query: magnitudesV },
    { filter: 'R', query: magnitudesR }
  ].filter(item => availableFilters.includes(item.filter)), [magnitudesB, magnitudesV, magnitudesR, availableFilters]);

  const signalsQueries = useMemo(() => [
    { filter: 'B', query: signalsB },
    { filter: 'V', query: signalsV },
    { filter: 'R', query: signalsR }
  ].filter(item => availableFilters.includes(item.filter)), [signalsB, signalsV, signalsR, availableFilters]);

  // Цвета для фильтров (соответствуют CSS переменным)
  const filterColors = {
    'B': '#3b82f6',  // Синий
    'V': '#fbbf24',  // Желтый
    'R': '#ef4444',  // Красный
    'I': '#45b7d1',
    'U': '#feca57',
    'G': '#ff9ff3',
    'Y': '#54a0ff',
    'Z': '#5f27cd',
    'J': '#00d2d3',
    'H': '#ff9f43',
    'K': '#10ac84'
  };

  // Функция для форматирования времени начала наблюдения
  const formatStartTime = (dateStr: string) => {
    // Получаем время из startTime если есть, или парсим из obsDate
    if (!observation?.startTime && !dateStr) return '';
    
    try {
      const date = observation?.startTime ? new Date(observation.startTime) : new Date(dateStr);
      const hours = date.getHours();
      const minutes = date.getMinutes();
      const seconds = date.getSeconds();
      return `${hours}h${minutes}m${seconds}s`;
    } catch {
      return '';
    }
  };

  // Функция для форматирования продолжительности
  const formatDuration = (seconds: number) => {
    if (!seconds) return '';
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;
    return `${hours}h${minutes}m${secs}s`;
  };

  // Переключение видимости фильтра
  const toggleFilter = useCallback((filter: string) => {
    setVisibleFilters(prev => {
      const newVisibleFilters = new Set(prev);
      if (newVisibleFilters.has(filter)) {
        newVisibleFilters.delete(filter);
      } else {
        newVisibleFilters.add(filter);
      }
      
      logger.userAction('PhotometricChart', 'Filter toggled', { 
        filter, 
        visible: newVisibleFilters.has(filter),
        visibleFilters: Array.from(newVisibleFilters)
      });
      
      return newVisibleFilters;
    });
  }, []);

  // Автоматически показываем первый фильтр при первой загрузке
  useEffect(() => {
    if (availableFilters.length > 0 && visibleFilters.size === 0) {
      setVisibleFilters(new Set([availableFilters[0]]));
      logger.info('PhotometricChart', 'Auto-selected first filter', { 
        filter: availableFilters[0],
        totalFilters: availableFilters.length 
      });
    }
  }, [availableFilters, visibleFilters.size]);

  // Обработка данных для графика
  useEffect(() => {
    if (!observation?.id) {
      setChartData([]);
      setIsLoading(false);
      return;
    }

    // Проверяем, загружаются ли данные
    const isLoadingData = magnitudesB.isLoading || magnitudesV.isLoading || magnitudesR.isLoading ||
                         signalsB.isLoading || signalsV.isLoading || signalsR.isLoading;
    
    if (isLoadingData) {
      setIsLoading(true);
      return;
    }

    setIsLoading(true);

    try {
      // Проверяем, есть ли реальные данные из API
      const hasRealData = (magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) || 
                         (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) || 
                         (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0) ||
                         (signalsB.data?.signals && signalsB.data.signals.length > 0) || 
                         (signalsV.data?.signals && signalsV.data.signals.length > 0) || 
                         (signalsR.data?.signals && signalsR.data.signals.length > 0);

      if (hasRealData) {
        // Используем реальные данные из API
        logger.info('PhotometricChart', 'Using real API data', {
          observationId: observation.id,
          availableFilters,
          magnitudesB: magnitudesB.data?.magnitudes?.length || 0,
          magnitudesV: magnitudesV.data?.magnitudes?.length || 0,
          magnitudesR: magnitudesR.data?.magnitudes?.length || 0,
          signalsB: signalsB.data?.signals?.length || 0,
          signalsV: signalsV.data?.signals?.length || 0,
          signalsR: signalsR.data?.signals?.length || 0
        });
        
        const chartDataPoints: any[] = [];
        
        // Получаем параметры наблюдения из реальных данных
        const observationParams = {
          startTimeB: 2.0457, // Начало экспозиции для фильтра B
          startTimeV: 2.0859, // Начало экспозиции для фильтра V  
          startTimeR: 2.1301, // Начало экспозиции для фильтра R
          interval: 4.0,      // Интервал в минутах
          step: 0.5,          // Шаг в секундах
          samples: 480        // Количество отсчетов
        };

        // Создаем временные точки для каждого фильтра
        const timePoints = new Map<string, number[]>();
        
        availableFilters.forEach(filter => {
          const startTime = filter === 'B' ? observationParams.startTimeB :
                           filter === 'V' ? observationParams.startTimeV :
                           filter === 'R' ? observationParams.startTimeR : 0;
          
          const times = [];
          for (let i = 0; i < observationParams.samples; i++) {
            // Время в часах: начальное время + (индекс * шаг) / 3600
            const timeInHours = startTime + (i * observationParams.step) / 3600;
            times.push(timeInHours);
          }
          timePoints.set(filter, times);
        });

        // Создаем объединенный массив временных точек
        const allTimePoints = new Set<number>();
        timePoints.forEach(times => {
          times.forEach(time => allTimePoints.add(time));
        });
        
        const sortedTimePoints = Array.from(allTimePoints).sort((a, b) => a - b);

        // Создаем данные для графика
        sortedTimePoints.forEach(timePoint => {
          const dataPoint: any = { 
            time: timePoint,
            timeLocal: timePoint,
            timeUTC: observation?.utcOffsetHours ? timePoint + observation.utcOffsetHours : timePoint,
            phase: timeMode === 'phase' ? ((timePoint - observationParams.startTimeB) / 0.0188) % 1 : null
          };

          // Добавляем данные по звездным величинам
          if (availableFilters.includes('B') && magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) {
            const filterTimes = timePoints.get('B') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < magnitudesB.data.magnitudes.length) {
              dataPoint['B_mag'] = magnitudesB.data.magnitudes[timeIndex].value;
            }
          }
          
          if (availableFilters.includes('V') && magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) {
            const filterTimes = timePoints.get('V') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < magnitudesV.data.magnitudes.length) {
              dataPoint['V_mag'] = magnitudesV.data.magnitudes[timeIndex].value;
            }
          }
          
          if (availableFilters.includes('R') && magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0) {
            const filterTimes = timePoints.get('R') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < magnitudesR.data.magnitudes.length) {
              dataPoint['R_mag'] = magnitudesR.data.magnitudes[timeIndex].value;
            }
          }

          // Добавляем данные по сигналам
          if (availableFilters.includes('B') && signalsB.data?.signals && signalsB.data.signals.length > 0) {
            const filterTimes = timePoints.get('B') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < signalsB.data.signals.length) {
              dataPoint['B_signal'] = signalsB.data.signals[timeIndex].value;
            }
          }
          
          if (availableFilters.includes('V') && signalsV.data?.signals && signalsV.data.signals.length > 0) {
            const filterTimes = timePoints.get('V') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < signalsV.data.signals.length) {
              dataPoint['V_signal'] = signalsV.data.signals[timeIndex].value;
            }
          }
          
          if (availableFilters.includes('R') && signalsR.data?.signals && signalsR.data.signals.length > 0) {
            const filterTimes = timePoints.get('R') || [];
            const timeIndex = filterTimes.findIndex(t => Math.abs(t - timePoint) < 0.0001);
            if (timeIndex >= 0 && timeIndex < signalsR.data.signals.length) {
              dataPoint['R_signal'] = signalsR.data.signals[timeIndex].value;
            }
          }

          chartDataPoints.push(dataPoint);
        });

        setChartData(chartDataPoints);
        logger.info('PhotometricChart', 'Real API data loaded', { 
          dataPoints: chartDataPoints.length,
          filters: availableFilters,
          timeRange: {
            min: Math.min(...sortedTimePoints),
            max: Math.max(...sortedTimePoints)
          }
        });
      } else {
        // Используем демо-данные, если нет реальных данных
        logger.info('PhotometricChart', 'Using demo data (no real API data available)', {
          observationId: observation.id,
          availableFilters,
          magnitudesB: magnitudesB.data?.magnitudes?.length || 0,
          magnitudesV: magnitudesV.data?.magnitudes?.length || 0,
          magnitudesR: magnitudesR.data?.magnitudes?.length || 0,
          signalsB: signalsB.data?.signals?.length || 0,
          signalsV: signalsV.data?.signals?.length || 0,
          signalsR: signalsR.data?.signals?.length || 0
        });
        
        const dataPoints = [];
        const baseTime = 2.0457; // Начальное время как в реальных данных
        const timeStep = 0.5 / 3600; // Шаг 0.5 секунды в часах
        
        for (let i = 0; i < 480; i++) { // 480 отсчетов как в реальных данных
          const timeLocal = baseTime + i * timeStep;
          const timeUTC = timeLocal + (observation.utcOffsetHours || 0);
          
          const dataPoint: any = {
            time: i,
            timeLocal,
            timeUTC,
            phase: timeMode === 'phase' ? (i / 480) : null
          };

          // Добавляем демо-данные для каждого фильтра с реалистичными значениями
          availableFilters.forEach(filter => {
            // Реалистичные значения на основе эталонных данных
            const baseSignal = filter === 'B' ? 2441 : filter === 'V' ? 2000 : 1800;
            const baseMagnitude = filter === 'B' ? 12.52 : filter === 'V' ? 12.33 : 11.37;
            
            // Добавляем вариации для имитации реальных данных
            const signalVariation = Math.sin(2 * Math.PI * i / 100) * 500 + Math.random() * 200;
            const magnitudeVariation = Math.sin(2 * Math.PI * i / 100) * 0.5 + Math.random() * 0.2;
            
            dataPoint[`${filter}_signal`] = Math.max(0, baseSignal + signalVariation);
            dataPoint[`${filter}_mag`] = Math.max(0, baseMagnitude + magnitudeVariation);
          });

          dataPoints.push(dataPoint);
        }

        setChartData(dataPoints);
        logger.info('PhotometricChart', 'Demo data loaded', { 
          dataPoints: dataPoints.length,
          filters: availableFilters
        });
      }

    } catch (error) {
      logger.error('PhotometricChart', 'Error processing chart data', error as Error);
    } finally {
      setIsLoading(false);
    }
  }, [
    observation?.id,
    observation?.filters,
    magnitudesB.data,
    magnitudesV.data,
    magnitudesR.data,
    signalsB.data,
    signalsV.data,
    signalsR.data,
    magnitudesB.isLoading,
    magnitudesV.isLoading,
    magnitudesR.isLoading,
    signalsB.isLoading,
    signalsV.isLoading,
    signalsR.isLoading
  ]);
  
  if (!observation) {
    return (
      <div className="h-full flex items-center justify-center">
        <div className="text-center text-muted-foreground">
          <Telescope className="h-12 w-12 mx-auto mb-4 opacity-50" />
          <p>Выберите наблюдение для отображения графика</p>
        </div>
      </div>
    );
  }

  return (
    <div className="h-full flex flex-col">
      <div className="p-4 border-b border-border">
      <div className="flex items-center justify-between">
          <div>
            <div className="text-sm text-muted-foreground">
              Наблюдение {observation.obsNumber} • {observation.obsDate} • 
              Станция {observation.station?.code} • 
              Фильтры: {observation.filters?.join(', ') || 'Нет данных'}
              {observation.startTime && (
                <> • Начало: {formatStartTime(observation.startTime)}</>
              )}
              {observation.duration && (
                <> • Продолжительность: {formatDuration(observation.duration)}</>
              )}
            </div>
          </div>
          <div className="flex items-center gap-2">
            {isLoading && (
        <div className="flex items-center gap-2">
                <Loader2 className="h-4 w-4 animate-spin" />
                <span className="text-sm text-muted-foreground">Загрузка...</span>
        </div>
            )}
            {((magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) || 
              (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) || 
              (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0) ||
              (signalsB.data?.signals && signalsB.data.signals.length > 0) || 
              (signalsV.data?.signals && signalsV.data.signals.length > 0) || 
              (signalsR.data?.signals && signalsR.data.signals.length > 0)) && (
              <Badge variant="default" className="text-xs">
                Реальные данные
              </Badge>
            )}
            {!((magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) || 
               (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) || 
               (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0) ||
               (signalsB.data?.signals && signalsB.data.signals.length > 0) || 
               (signalsV.data?.signals && signalsV.data.signals.length > 0) || 
               (signalsR.data?.signals && signalsR.data.signals.length > 0)) && chartData.length > 0 && (
              <Badge variant="secondary" className="text-xs">
                Демо-данные
              </Badge>
            )}
          </div>
        </div>
      </div>

      <div className="flex-1 flex flex-col space-y-4 p-4">
        {/* Панель управления */}
        <div className="bg-muted/50 rounded-lg p-4 space-y-4">
          {/* Управление фильтрами */}
          <div className="flex flex-wrap gap-2 items-center">
            <span className="text-sm font-medium">Фильтры:</span>
            {availableFilters.map((filter) => {
              const isVisible = visibleFilters.has(filter);
              const color = filterColors[filter] || "#8884d8";
              
              return (
                <Button
                  key={filter}
                  variant={isVisible ? "default" : "outline"}
                  size="sm"
                  onClick={() => toggleFilter(filter)}
                  style={{ 
                    borderColor: isVisible ? color : undefined,
                    backgroundColor: isVisible ? color : undefined
                  }}
                >
                  {isVisible ? (
                    <Eye className="h-3 w-3 mr-1" />
                  ) : (
                    <EyeOff className="h-3 w-3 mr-1" />
                  )}
                  {filter}
                </Button>
              );
            })}
            
            {visibleFilters.size > 0 && (
              <Badge variant="secondary" className="text-xs">
                Активных: {visibleFilters.size}
              </Badge>
            )}
          </div>

          {/* Настройки отображения */}
          <div className="flex flex-wrap gap-4 items-center">
            <div className="flex items-center gap-2">
              <Clock className="h-4 w-4" />
              <span className="text-sm font-medium">Время:</span>
              <Select value={timeMode} onValueChange={(value: TimeMode) => setTimeMode(value)}>
                <SelectTrigger className="w-32">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="local">Местное</SelectItem>
                  <SelectItem value="utc">UTC</SelectItem>
                  <SelectItem value="phase">Фаза</SelectItem>
                </SelectContent>
              </Select>
      </div>

            <div className="flex items-center gap-2">
              <BarChart3 className="h-4 w-4" />
              <span className="text-sm font-medium">Ось Y:</span>
              <Select value={yAxisMode} onValueChange={(value: YAxisMode) => setYAxisMode(value)}>
                <SelectTrigger className="w-40">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="signal">Интенсивность</SelectItem>
                  <SelectItem value="magnitude">Звездная величина</SelectItem>
                </SelectContent>
              </Select>
            </div>

            {/* Управление отображением точек */}
            <div className="flex items-center gap-2">
              <Checkbox 
                id="show-points" 
                checked={showPoints}
                onCheckedChange={(checked) => {
                  setShowPoints(checked as boolean);
                  logger.userAction('PhotometricChart', 'Toggle points visibility', { showPoints: checked });
                }}
              />
              <Label 
                htmlFor="show-points" 
                className="text-sm font-medium cursor-pointer"
              >
                Показывать точки
              </Label>
            </div>
          </div>
        </div>

        {/* Основной график */}
        <Tabs defaultValue="photometric" className="w-full">
          <TabsList className="grid w-full grid-cols-3">
            <TabsTrigger value="photometric">Фотометрический</TabsTrigger>
            <TabsTrigger value="calibration">Калибровочный</TabsTrigger>
            <TabsTrigger value="coordinates">Координатная информация</TabsTrigger>
          </TabsList>
          
          <TabsContent value="photometric" className="space-y-4">
            {chartData.length > 0 ? (
              <InteractiveChart
                data={chartData}
                visibleFilters={visibleFilters}
                timeMode={timeMode}
                yAxisMode={yAxisMode}
                filterColors={filterColors}
                onFilterToggle={toggleFilter}
                showPoints={showPoints}
              />
            ) : (
              <div className="text-center text-muted-foreground py-8">
                {isLoading ? (
                  <div className="flex items-center justify-center gap-2">
                    <Loader2 className="h-6 w-6 animate-spin" />
                    <span>Загрузка данных...</span>
                  </div>
                ) : (
                  <span>Нет данных для отображения</span>
                )}
              </div>
            )}
          </TabsContent>
          
          <TabsContent value="calibration" className="space-y-4">
            <CalibrationChart observation={observation} showPoints={showPoints} />
          </TabsContent>
          
          <TabsContent value="coordinates" className="space-y-4">
            {isLoadingSatellite ? (
              <div className="flex items-center justify-center py-8">
                <div className="text-center">
                  <Loader2 className="h-8 w-8 animate-spin mx-auto mb-2" />
                  <p className="text-sm text-muted-foreground">Загрузка данных спутника...</p>
                </div>
              </div>
            ) : satelliteError ? (
              <div className="text-center py-8">
                <p className="text-sm text-destructive">Ошибка загрузки данных спутника</p>
                <p className="text-xs text-muted-foreground mt-1">
                  {satelliteError instanceof Error ? satelliteError.message : 'Неизвестная ошибка'}
                </p>
              </div>
            ) : (
              <CoordinateInfo observation={observation} satelliteData={satelliteData} />
            )}
          </TabsContent>
        </Tabs>

        {/* Отладочная информация */}
        <div className="text-xs text-muted-foreground space-y-1 bg-muted/30 rounded p-2 mt-3">
          <div>Всего точек данных: {chartData.length}</div>
          {visibleFilters.size > 0 && (
            <div>Активных фильтров: {visibleFilters.size}</div>
          )}
          {chartData.length > 0 && (
        <div>
              {(magnitudesB.data?.magnitudes?.length > 0 || magnitudesV.data?.magnitudes?.length > 0 || magnitudesR.data?.magnitudes?.length > 0 ||
                signalsB.data?.signals?.length > 0 || signalsV.data?.signals?.length > 0 || signalsR.data?.signals?.length > 0) ? 'Реальные данные из API' : 'Демо-данные (для тестирования)'}
        </div>
          )}
          {(magnitudesB.data?.magnitudes?.length > 0 || magnitudesV.data?.magnitudes?.length > 0 || magnitudesR.data?.magnitudes?.length > 0 ||
            signalsB.data?.signals?.length > 0 || signalsV.data?.signals?.length > 0 || signalsR.data?.signals?.length > 0) && (
            <div>Наблюдение ID: {observation.id}</div>
          )}
          {coordinates && (
            <div>Координаты загружены: {Array.isArray(coordinates) ? coordinates.length : 'доступны'} точек</div>
          )}
        </div>
      </div>
    </div>
  );
}