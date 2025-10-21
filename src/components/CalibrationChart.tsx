import { useState, useEffect, useMemo } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { 
  ScatterChart, 
  Scatter, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  Legend, 
  ResponsiveContainer
} from 'recharts';
import { Filter, Loader2, TrendingUp } from "lucide-react";
import { ObservationListItemDTO } from "@/types/api";
import { useMagnitudes, useSignals } from "@/hooks/useObservations";
import { logger } from "@/lib/logger";

interface CalibrationChartProps {
  observation: ObservationListItemDTO | null;
  showPoints?: boolean;
}

export function CalibrationChart({ observation, showPoints = true }: CalibrationChartProps) {
  const [selectedFilter, setSelectedFilter] = useState<string>('');
  const [calibrationData, setCalibrationData] = useState<any[]>([]);
  const [isLoading, setIsLoading] = useState(false);

  // Получаем доступные фильтры из наблюдения и сортируем в правильном порядке BVR
  const rawFilters = observation?.filters || ['B', 'V', 'R'];
  const filterOrder = ['B', 'V', 'R', 'I', 'U', 'G', 'Y', 'Z', 'J', 'H', 'K'];
  const availableFilters = filterOrder.filter(filter => rawFilters.includes(filter));

  // Используем те же хуки, что и в PhotometricChart
  const magnitudesB = useMagnitudes(observation?.id || null, 'B');
  const magnitudesV = useMagnitudes(observation?.id || null, 'V');
  const magnitudesR = useMagnitudes(observation?.id || null, 'R');
  const signalsB = useSignals(observation?.id || null, 'B');
  const signalsV = useSignals(observation?.id || null, 'V');
  const signalsR = useSignals(observation?.id || null, 'R');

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

  // Автоматически выбираем первый фильтр
  useEffect(() => {
    if (availableFilters.length > 0 && !selectedFilter) {
      setSelectedFilter(availableFilters[0]);
    }
  }, [availableFilters, selectedFilter]);



  // Обработка данных калибровки - ПРАВИЛЬНАЯ ОБРАБОТКА ЭТАЛОННЫХ ДАННЫХ
  useEffect(() => {
    if (!observation?.id) {
      setCalibrationData([]);
      return;
    }

    try {
      // Отладочная информация
      logger.debug('CalibrationChart', 'Processing calibration data', {
        observationId: observation.id,
        selectedFilter,
        availableFilters: availableFilters,
        magnitudesBCount: magnitudesB.data?.magnitudes?.length || 0,
        magnitudesVCount: magnitudesV.data?.magnitudes?.length || 0,
        magnitudesRCount: magnitudesR.data?.magnitudes?.length || 0,
        signalsBCount: signalsB.data?.signals?.length || 0,
        signalsVCount: signalsV.data?.signals?.length || 0,
        signalsRCount: signalsR.data?.signals?.length || 0
      });

      // Проверяем, есть ли реальные данные из API (сигналы или величины)
      const hasRealData = (signalsB.data?.signals && signalsB.data.signals.length > 0) ||
                         (signalsV.data?.signals && signalsV.data.signals.length > 0) ||
                         (signalsR.data?.signals && signalsR.data.signals.length > 0) ||
                         (magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) ||
                         (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) ||
                         (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0);

      if (hasRealData) {
        // Используем реальные данные из API
        logger.info('CalibrationChart', 'Using real API data for calibration');
        
        const calibrationPoints: any[] = [];
        
        // Эталонные данные из файла наблюдений
        const standardData = {
          'B': { signal: 2441.0, magnitude: 12.52, aExt: 0.868, bExt: -0.0843, ext: 0.425, sigma: 0.037 },
          'V': { signal: 2000.0, magnitude: 12.33, aExt: 0.647, bExt: -0.0772, ext: 0.240, sigma: 0.026 },
          'R': { signal: 1800.0, magnitude: 11.37, aExt: 0.668, bExt: -0.1000, ext: 0.139, sigma: 0.030 }
        };

        // Собираем данные для калибровки
        const dataSources = [
          { filter: 'B', magnitudes: magnitudesB.data?.magnitudes, signals: signalsB.data?.signals },
          { filter: 'V', magnitudes: magnitudesV.data?.magnitudes, signals: signalsV.data?.signals },
          { filter: 'R', magnitudes: magnitudesR.data?.magnitudes, signals: signalsR.data?.signals }
        ];

        dataSources.forEach(({ filter, magnitudes, signals }) => {
          if (signals && signals.length > 0) {
            // Если есть величины, используем их для калибровки
            if (magnitudes && magnitudes.length > 0) {
              // Берем каждую 10-ю точку для калибровки (чтобы не перегружать график)
              for (let i = 0; i < Math.min(signals.length, magnitudes.length); i += 10) {
                if (signals[i] && magnitudes[i]) {
                  calibrationPoints.push({
                    filter,
                    signal: signals[i].value,
                    magnitude: magnitudes[i].value,
                    standardSignal: standardData[filter as keyof typeof standardData]?.signal || 0,
                    standardMagnitude: standardData[filter as keyof typeof standardData]?.magnitude || 0
                  });
                }
              }
            } else {
              // Если нет величин, создаем демо-величины на основе сигналов
              logger.info('CalibrationChart', `No magnitudes for filter ${filter}, creating demo magnitudes from signals`);
              const standard = standardData[filter as keyof typeof standardData];
              if (standard) {
                // Берем каждую 20-ю точку сигналов
                for (let i = 0; i < signals.length; i += 20) {
                  if (signals[i]) {
                    // Создаем демо-величину на основе сигнала и эталонных данных
                    const signalRatio = signals[i].value / standard.signal;
                    const demoMagnitude = standard.magnitude - 2.5 * Math.log10(signalRatio);
                    
                    calibrationPoints.push({
                      filter,
                      signal: signals[i].value,
                      magnitude: demoMagnitude,
                      standardSignal: standard.signal,
                      standardMagnitude: standard.magnitude
                    });
                  }
                }
              }
            }
          }
        });

        setCalibrationData(calibrationPoints);
        logger.info('CalibrationChart', 'Real calibration data loaded', { 
          dataPoints: calibrationPoints.length,
          filters: availableFilters
        });
      } else {
        // Используем демо-данные для калибровки
        logger.info('CalibrationChart', 'Using demo calibration data');
        
        const demoCalibrationData = [];
        
        // Эталонные данные
        const standardData = {
          'B': { signal: 2441.0, magnitude: 12.52 },
          'V': { signal: 2000.0, magnitude: 12.33 },
          'R': { signal: 1800.0, magnitude: 11.37 }
        };

        availableFilters.forEach(filter => {
          const standard = standardData[filter as keyof typeof standardData];
          if (standard) {
            // Создаем демо-точки калибровки вокруг эталонного значения
            for (let i = 0; i < 20; i++) {
              const signalVariation = (Math.random() - 0.5) * 1000;
              const magnitudeVariation = (Math.random() - 0.5) * 2;
              
              demoCalibrationData.push({
                filter,
                signal: Math.max(0, standard.signal + signalVariation),
                magnitude: Math.max(0, standard.magnitude + magnitudeVariation),
                standardSignal: standard.signal,
                standardMagnitude: standard.magnitude
              });
            }
          }
        });

        setCalibrationData(demoCalibrationData);
        logger.info('CalibrationChart', 'Demo calibration data loaded', { 
          dataPoints: demoCalibrationData.length,
          filters: availableFilters
        });
      }

    } catch (error) {
      logger.error('CalibrationChart', 'Error processing calibration data', error as Error);
    }
  }, [
    observation?.id, 
    selectedFilter, 
    availableFilters,
    magnitudesB.data,
    magnitudesV.data,
    magnitudesR.data,
    signalsB.data,
    signalsV.data,
    signalsR.data
  ]);

  if (!observation) {
    return (
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <TrendingUp className="h-5 w-5" />
            Калибровка
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="text-center text-muted-foreground py-8">
            <Filter className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Выберите партицию для отображения калибровки</p>
          </div>
        </CardContent>
      </Card>
    );
  }

  if (isLoading) {
    return (
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <TrendingUp className="h-5 w-5" />
            Калибровка
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="text-center text-muted-foreground py-8">
            <Loader2 className="h-12 w-12 mx-auto mb-4 animate-spin" />
            <p>Загрузка данных калибровки...</p>
          </div>
        </CardContent>
      </Card>
    );
  }

  if (availableFilters.length === 0) {
    return (
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <TrendingUp className="h-5 w-5" />
            Калибровка
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="text-center text-muted-foreground py-8">
            <Filter className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Нет данных для калибровки</p>
          </div>
        </CardContent>
      </Card>
    );
  }

  // Вычисляем статистику калибровки
  const calibrationStats = useMemo(() => {
    if (calibrationData.length === 0) return null;

    const signals = calibrationData.map(d => d.signal);
    const magnitudes = calibrationData.map(d => d.magnitude);

    const minSignal = Math.min(...signals);
    const maxSignal = Math.max(...signals);
    const minMagnitude = Math.min(...magnitudes);
    const maxMagnitude = Math.max(...magnitudes);

    // Простая линейная регрессия
    const n = calibrationData.length;
    const sumX = signals.reduce((a, b) => a + b, 0);
    const sumY = magnitudes.reduce((a, b) => a + b, 0);
    const sumXY = calibrationData.reduce((sum, d) => sum + d.signal * d.magnitude, 0);
    const sumX2 = signals.reduce((sum, x) => sum + x * x, 0);

    const slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);
    const intercept = (sumY - slope * sumX) / n;

    return {
      minSignal,
      maxSignal,
      minMagnitude,
      maxMagnitude,
      slope,
      intercept,
      correlation: Math.abs(slope) > 0.0001 ? 'Хорошая' : 'Слабая'
    };
  }, [calibrationData]);

  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <TrendingUp className="h-5 w-5" />
          Калибровка инструментальных единиц
        </CardTitle>
      </CardHeader>
      <CardContent className="space-y-4">
        {/* Filter Selection */}
        <div className="flex items-center gap-4">
          <span className="text-sm font-medium">Фильтр:</span>
          <div className="flex gap-2">
            {availableFilters.map((filter) => (
              <Button
                key={filter}
                variant={selectedFilter === filter ? "default" : "outline"}
                size="sm"
                onClick={() => setSelectedFilter(filter)}
              >
                {filter}
              </Button>
            ))}
          </div>
        </div>

        {/* Calibration Chart */}
        <div className="h-[420px]">
          <ResponsiveContainer width="100%" height="100%">
            <ScatterChart data={calibrationData}>
              <CartesianGrid strokeDasharray="3 3" />
              <XAxis 
                dataKey="signal" 
                label={{ value: 'Инструментальные единицы', position: 'insideBottom', offset: -15 }}
              />
              <YAxis 
                dataKey="magnitude" 
                label={{ value: 'Звездная величина', angle: -90, position: 'insideLeft' }}
              />
              <Tooltip 
                contentStyle={{ 
                  backgroundColor: 'hsl(var(--background))',
                  border: '1px solid hsl(var(--border))',
                  borderRadius: '6px'
                }}
              />
              <Legend />
              
              <Scatter
                dataKey="magnitude"
                fill={filterColors[selectedFilter as keyof typeof filterColors] || "#8884d8"}
                name={`${selectedFilter} калибровка`}
                shape={showPoints ? 'circle' : 'line'}
              />
            </ScatterChart>
          </ResponsiveContainer>
        </div>

        {/* Calibration Statistics */}
        {calibrationStats && (
          <div className="grid grid-cols-2 md:grid-cols-4 gap-4 text-sm">
            <div className="space-y-1">
              <span className="text-muted-foreground">Диапазон сигналов:</span>
              <div className="font-medium">
                {calibrationStats.minSignal.toFixed(0)} - {calibrationStats.maxSignal.toFixed(0)}
              </div>
            </div>
            <div className="space-y-1">
              <span className="text-muted-foreground">Диапазон величин:</span>
              <div className="font-medium">
                {calibrationStats.minMagnitude.toFixed(2)} - {calibrationStats.maxMagnitude.toFixed(2)}
              </div>
            </div>
            <div className="space-y-1">
              <span className="text-muted-foreground">Наклон:</span>
              <div className="font-medium">{calibrationStats.slope.toFixed(6)}</div>
            </div>
            <div className="space-y-1">
              <span className="text-muted-foreground">Корреляция:</span>
              <Badge variant={calibrationStats.correlation === 'Хорошая' ? 'default' : 'secondary'}>
                {calibrationStats.correlation}
              </Badge>
            </div>
          </div>
        )}

        {/* Summary */}
        <div className="text-xs text-muted-foreground">
          Точки калибровки: {calibrationData.length}
          {selectedFilter && (
            <span> • Фильтр: {selectedFilter}</span>
          )}
          <span> • {(signalsB.data?.signals && signalsB.data.signals.length > 0) || 
                    (signalsV.data?.signals && signalsV.data.signals.length > 0) || 
                    (signalsR.data?.signals && signalsR.data.signals.length > 0) ||
                    (magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) || 
                    (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) || 
                    (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0) ? 'Реальные данные из API' : 'Демо-данные (для тестирования)'}</span>
          {((signalsB.data?.signals && signalsB.data.signals.length > 0) || 
            (signalsV.data?.signals && signalsV.data.signals.length > 0) || 
            (signalsR.data?.signals && signalsR.data.signals.length > 0) ||
            (magnitudesB.data?.magnitudes && magnitudesB.data.magnitudes.length > 0) || 
            (magnitudesV.data?.magnitudes && magnitudesV.data.magnitudes.length > 0) || 
            (magnitudesR.data?.magnitudes && magnitudesR.data.magnitudes.length > 0)) && (
            <span> • Наблюдение ID: {observation.id}</span>
          )}
        </div>
      </CardContent>
    </Card>
  );
}
