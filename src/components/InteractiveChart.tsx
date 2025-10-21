import { useState, useEffect, useMemo, useCallback, useRef } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { 
  LineChart, 
  Line, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip, 
  Legend, 
  ResponsiveContainer,
  ReferenceArea,
  ReferenceLine,
  ReferenceDot
} from 'recharts';
import { 
  RotateCcw,
  MousePointer,
  Ruler,
  X,
  MapPin,
  ZoomIn
} from "lucide-react";

type ChartMode = 'view' | 'zoom' | 'measure' | 'points';

interface ChartPoint {
  id: string;
  x: number;
  y: number;
  filter: string;
  label: string;
}

interface Measurement {
  id: string;
  point1: ChartPoint;
  point2: ChartPoint;
  distanceX: number;
  distanceY: number;
  distanceTotal: number;
}

interface InteractiveChartProps {
  data: any[];
  visibleFilters: Set<string>;
  timeMode: string;
  yAxisMode: string;
  showPoints?: boolean;
  filterColors: Record<string, string>;
  onFilterToggle: (filter: string) => void;
  onDataChange?: (newData: any[]) => void; // Callback для обновления данных
}

export function InteractiveChart({ 
  data, 
  visibleFilters, 
  timeMode, 
  yAxisMode, 
  filterColors,
  onFilterToggle,
  onDataChange,
  showPoints = true
}: InteractiveChartProps) {
  // Интерактивные функции
  const [chartMode, setChartMode] = useState<ChartMode>('view');
  const [zoomArea, setZoomArea] = useState<{ left: number; right: number; top: number; bottom: number } | null>(null);
  const [originalData, setOriginalData] = useState<any[]>([]);
  const [currentData, setCurrentData] = useState<any[]>([]);
  const [points, setPoints] = useState<ChartPoint[]>([]);
  const [measurements, setMeasurements] = useState<Measurement[]>([]);
  const [isSelecting, setIsSelecting] = useState(false);
  const [selectionStart, setSelectionStart] = useState<{ x: number; y: number } | null>(null);
  const [selectionEnd, setSelectionEnd] = useState<{ x: number; y: number } | null>(null);
  const [pointCounter, setPointCounter] = useState(1);
  const chartRef = useRef<any>(null);

  // Сохраняем оригинальные данные при первой загрузке
  useEffect(() => {
    if (data.length > 0 && originalData.length === 0) {
      setOriginalData(data);
      setCurrentData(data);
    }
  }, [data, originalData.length]);

  // Обновляем текущие данные при изменении входных данных
  useEffect(() => {
    setCurrentData(data);
  }, [data]);

  // Функции управления графиком
  const resetZoom = useCallback(() => {
    setZoomArea(null);
    setCurrentData(originalData);
    if (onDataChange) {
      onDataChange(originalData);
    }
  }, [originalData, onDataChange]);



  const addPoint = useCallback((event: any) => {
    if (chartMode === 'points' && event && event.activePayload) {
      const payload = event.activePayload[0];
      const newPoint: ChartPoint = {
        id: `point_${pointCounter}`,
        x: payload.payload.time,
        y: payload.value,
        filter: payload.dataKey.replace('_signal', '').replace('_mag', ''),
        label: `Точка ${pointCounter}`
      };
      
      setPoints(prev => [...prev, newPoint]);
      setPointCounter(prev => prev + 1);
    }
  }, [chartMode, pointCounter]);

  const removePoint = useCallback((pointId: string) => {
    setPoints(prev => prev.filter(p => p.id !== pointId));
    setMeasurements(prev => prev.filter(m => m.point1.id !== pointId && m.point2.id !== pointId));
  }, []);

  const clearPoints = useCallback(() => {
    setPoints([]);
    setMeasurements([]);
    setPointCounter(1);
  }, []);

  const measureDistance = useCallback((point1: ChartPoint, point2: ChartPoint) => {
    const distanceX = Math.abs(point2.x - point1.x);
    const distanceY = Math.abs(point2.y - point1.y);
    const distanceTotal = Math.sqrt(distanceX * distanceX + distanceY * distanceY);
    
    const measurement: Measurement = {
      id: `measure_${measurements.length + 1}`,
      point1,
      point2,
      distanceX,
      distanceY,
      distanceTotal
    };
    
    setMeasurements(prev => [...prev, measurement]);
  }, [measurements.length]);

  const handleChartClick = useCallback((event: any) => {
    if (chartMode === 'points') {
      addPoint(event);
    } else if (chartMode === 'measure' && points.length >= 2) {
      // Автоматически измеряем расстояние между последними двумя точками
      const lastTwoPoints = points.slice(-2);
      if (lastTwoPoints.length === 2) {
        measureDistance(lastTwoPoints[0], lastTwoPoints[1]);
      }
    }
  }, [chartMode, points, addPoint, measureDistance]);

  const handleMouseDown = useCallback((event: any) => {
    if (chartMode === 'zoom' && event) {
      event.preventDefault();
      event.stopPropagation();
      
      // Получаем координаты относительно контейнера графика
      const chartContainer = event.currentTarget?.closest('.recharts-wrapper');
      if (chartContainer) {
        const rect = chartContainer.getBoundingClientRect();
        const x = event.clientX - rect.left;
        const y = event.clientY - rect.top;
        setIsSelecting(true);
        setSelectionStart({ x, y });
        setSelectionEnd({ x, y });
      }
    }
  }, [chartMode]);

  const handleMouseMove = useCallback((event: any) => {
    if (chartMode === 'zoom' && isSelecting && event) {
      event.preventDefault();
      event.stopPropagation();
      
      // Получаем координаты относительно контейнера графика
      const chartContainer = event.currentTarget?.closest('.recharts-wrapper');
      if (chartContainer) {
        const rect = chartContainer.getBoundingClientRect();
        const x = event.clientX - rect.left;
        const y = event.clientY - rect.top;
        setSelectionEnd({ x, y });
      }
    }
  }, [chartMode, isSelecting]);

  const handleMouseUp = useCallback((event: any) => {
    if (chartMode === 'zoom' && isSelecting && selectionStart && selectionEnd) {
      event?.preventDefault();
      event?.stopPropagation();
      
      const left = Math.min(selectionStart.x, selectionEnd.x);
      const right = Math.max(selectionStart.x, selectionEnd.x);
      const top = Math.max(selectionStart.y, selectionEnd.y);
      const bottom = Math.min(selectionStart.y, selectionEnd.y);
      
      // Получаем ключ данных для оси X
      const xDataKey = getXAxisDataKey();
      
      // Находим минимальные и максимальные значения в данных
      const xValues = currentData.map(point => point[xDataKey]).filter(val => val !== undefined);
      const xMin = Math.min(...xValues);
      const xMax = Math.max(...xValues);
      
      // Получаем реальные размеры графика
      const chartContainer = chartRef.current?.container;
      const chartWidth = chartContainer?.clientWidth || 800;
      const chartHeight = chartContainer?.clientHeight || 400;
      
      // Преобразуем координаты мыши в координаты данных
      const dataLeft = xMin + (left / chartWidth) * (xMax - xMin);
      const dataRight = xMin + (right / chartWidth) * (xMax - xMin);
      
      // Фильтруем данные по выбранной области
      const filteredData = currentData.filter(point => {
        const x = point[xDataKey];
        return x >= dataLeft && x <= dataRight;
      });
      
      if (filteredData.length > 0) {
        setCurrentData(filteredData);
        setZoomArea({ left: dataLeft, right: dataRight, top, bottom });
        if (onDataChange) {
          onDataChange(filteredData);
        }
      }
      
      setIsSelecting(false);
      setSelectionStart(null);
      setSelectionEnd(null);
    }
  }, [chartMode, isSelecting, selectionStart, selectionEnd, currentData, onDataChange]);

  // Добавляем глобальные обработчики событий мыши
  useEffect(() => {
    if (chartMode === 'zoom') {
      const handleGlobalMouseMove = (event: MouseEvent) => {
        if (isSelecting) {
          const chartContainer = document.querySelector('.recharts-wrapper');
          if (chartContainer) {
            const rect = chartContainer.getBoundingClientRect();
            const x = event.clientX - rect.left;
            const y = event.clientY - rect.top;
            setSelectionEnd({ x, y });
          }
        }
      };

      const handleGlobalMouseUp = (event: MouseEvent) => {
        if (isSelecting && selectionStart && selectionEnd) {
          const left = Math.min(selectionStart.x, selectionEnd.x);
          const right = Math.max(selectionStart.x, selectionEnd.x);
          
          // Получаем ключ данных для оси X
          const xDataKey = getXAxisDataKey();
          
          // Находим минимальные и максимальные значения в данных
          const xValues = currentData.map(point => point[xDataKey]).filter(val => val !== undefined);
          const xMin = Math.min(...xValues);
          const xMax = Math.max(...xValues);
          
          // Получаем реальные размеры графика
          const chartContainer = document.querySelector('.recharts-wrapper');
          const chartWidth = chartContainer?.clientWidth || 800;
          
          // Преобразуем координаты мыши в координаты данных
          const dataLeft = xMin + (left / chartWidth) * (xMax - xMin);
          const dataRight = xMin + (right / chartWidth) * (xMax - xMin);
          
          // Фильтруем данные по выбранной области
          const filteredData = currentData.filter(point => {
            const x = point[xDataKey];
            return x >= dataLeft && x <= dataRight;
          });
          
          if (filteredData.length > 0) {
            setCurrentData(filteredData);
            setZoomArea({ left: dataLeft, right: dataRight, top: 0, bottom: 0 });
            if (onDataChange) {
              onDataChange(filteredData);
            }
          }
          
          setIsSelecting(false);
          setSelectionStart(null);
          setSelectionEnd(null);
        }
      };

      document.addEventListener('mousemove', handleGlobalMouseMove);
      document.addEventListener('mouseup', handleGlobalMouseUp);

      return () => {
        document.removeEventListener('mousemove', handleGlobalMouseMove);
        document.removeEventListener('mouseup', handleGlobalMouseUp);
      };
    }
  }, [chartMode, isSelecting, selectionStart, selectionEnd, currentData, onDataChange]);

  // Функция для получения ключа данных
  const getDataKey = (filter: string) => {
    return yAxisMode === 'signal' ? `${filter}_signal` : `${filter}_mag`;
  };

  // Функция для получения метки оси X
  const getXAxisLabel = () => {
    switch (timeMode) {
      case 'local': return 'Время (часы местное)';
      case 'utc': return 'Время (часы UTC)';
      case 'phase': return 'Фаза (0-1)';
      default: return 'Время (часы)';
    }
  };

  // Функция для получения метки оси Y
  const getYAxisLabel = () => {
    return yAxisMode === 'signal' ? 'Интенсивность (инструментальные единицы)' : 'Звездная величина';
  };

  // Функция для получения ключа данных по оси X
  const getXAxisDataKey = () => {
    switch (timeMode) {
      case 'local': return 'timeLocal';
      case 'utc': return 'timeUTC';
      case 'phase': return 'phase';
      default: return 'time';
    }
  };

  // Функция для форматирования времени в формат 12h12m12s
  const formatTime = (decimalHours: number) => {
    if (decimalHours === undefined || decimalHours === null) return '';
    
    const totalSeconds = Math.floor(decimalHours * 3600);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;
    
    return `${hours}h${minutes}m${seconds}s`;
  };

  return (
    <div className="space-y-4">
      {/* Интерактивные элементы управления */}
      <div className="flex flex-wrap gap-2 items-center">
        {/* Режимы графика */}
        <div className="flex items-center gap-2">
          <span className="text-sm font-medium">Режим:</span>
          <Button
            variant={chartMode === 'view' ? "default" : "outline"}
            size="sm"
            onClick={() => setChartMode('view')}
          >
            <MousePointer className="h-3 w-3 mr-1" />
            Просмотр
          </Button>
                     <Button
             variant={chartMode === 'zoom' ? "default" : "outline"}
             size="sm"
             onClick={() => setChartMode('zoom')}
           >
             <ZoomIn className="h-3 w-3 mr-1" />
             Масштаб
           </Button>
          <Button
            variant={chartMode === 'points' ? "default" : "outline"}
            size="sm"
            onClick={() => setChartMode('points')}
          >
            <MapPin className="h-3 w-3 mr-1" />
            Точки
          </Button>
          <Button
            variant={chartMode === 'measure' ? "default" : "outline"}
            size="sm"
            onClick={() => setChartMode('measure')}
          >
            <Ruler className="h-3 w-3 mr-1" />
            Измерения
          </Button>
        </div>

        {/* Управление масштабом */}
        <div className="flex items-center gap-2">
          <Button variant="outline" size="sm" onClick={resetZoom}>
            <RotateCcw className="h-3 w-3 mr-1" />
            Сброс
          </Button>
          {zoomArea && (
            <Badge variant="secondary" className="text-xs">
              Масштабировано
            </Badge>
          )}
        </div>

        {/* Управление точками */}
        {chartMode === 'points' && (
          <div className="flex items-center gap-2">
            <Button variant="outline" size="sm" onClick={clearPoints}>
              <X className="h-3 w-3 mr-1" />
              Очистить точки
            </Button>
          </div>
        )}
      </div>

      {/* Инструкции для пользователя */}
      {chartMode === 'zoom' && (
        <div className="text-sm text-muted-foreground bg-muted p-2 rounded">
          💡 <strong>Режим масштабирования:</strong> Нажмите левую кнопку мыши и перетащите для выделения области. Выделенная область будет увеличена на весь график.
        </div>
      )}

      {/* Chart */}
      <div className={`h-[420px] relative ${chartMode === 'zoom' ? 'cursor-crosshair' : ''}`}>
        <ResponsiveContainer width="100%" height="100%">
          <LineChart 
            data={currentData}
            onClick={handleChartClick}
            onMouseDown={handleMouseDown}
            onMouseMove={handleMouseMove}
            onMouseUp={handleMouseUp}
            ref={chartRef}
          >
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis 
              dataKey={getXAxisDataKey()}
              label={{ value: getXAxisLabel(), position: 'insideBottom', offset: -15 }}
              tickFormatter={(value) => timeMode === 'phase' ? value.toFixed(3) : formatTime(value)}
            />
            <YAxis 
              label={{ 
                value: getYAxisLabel(), 
                angle: -90, 
                position: 'insideLeft',
                offset: 10,
                style: { textAnchor: 'middle' }
              }}
            />
            <Tooltip 
              contentStyle={{ 
                backgroundColor: 'hsl(var(--background))',
                border: '1px solid hsl(var(--border))',
                borderRadius: '6px'
              }}
              labelFormatter={(value) => {
                if (timeMode === 'phase') return `Фаза: ${value.toFixed(3)}`;
                return `Время: ${formatTime(value)}`;
              }}
            />
            
            {/* Область выделения */}
            {isSelecting && selectionStart && selectionEnd && (
              <div
                style={{
                  position: 'absolute',
                  top: 0,
                  left: 0,
                  width: '100%',
                  height: '100%',
                  pointerEvents: 'none',
                  zIndex: 10
                }}
              >
                <div
                  style={{
                    position: 'absolute',
                    left: Math.min(selectionStart.x, selectionEnd.x),
                    top: Math.min(selectionStart.y, selectionEnd.y),
                    width: Math.abs(selectionEnd.x - selectionStart.x),
                    height: Math.abs(selectionEnd.y - selectionStart.y),
                    backgroundColor: 'rgba(0, 0, 255, 0.1)',
                    border: '2px dashed blue',
                    borderRadius: '2px'
                  }}
                />
              </div>
            )}

            {/* Точки на графике */}
            {points.map((point) => (
              <ReferenceDot
                key={point.id}
                x={point.x}
                y={point.y}
                r={6}
                fill="red"
                stroke="white"
                strokeWidth={2}
              />
            ))}

            {/* Линии измерений */}
            {measurements.map((measurement) => (
              <ReferenceLine
                key={measurement.id}
                x1={measurement.point1.x}
                x2={measurement.point2.x}
                y1={measurement.point1.y}
                y2={measurement.point2.y}
                stroke="red"
                strokeDasharray="5 5"
              />
            ))}
            
            {Array.from(visibleFilters).map((filter) => {
              const dataKey = getDataKey(filter);
              const color = filterColors[filter] || "#8884d8";
              
              return (
                <Line
                  key={filter}
                  type="monotone"
                  dataKey={dataKey}
                  stroke={color}
                  strokeWidth={2}
                  dot={showPoints ? { r: 3 } : false}
                  name={filter}
                />
              );
            })}
          </LineChart>
        </ResponsiveContainer>
      </div>

      {/* Информация о точках и измерениях */}
      {(points.length > 0 || measurements.length > 0) && (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {/* Точки */}
          {points.length > 0 && (
            <div className="space-y-2">
              <h4 className="font-medium text-sm">Точки на графике:</h4>
              <div className="space-y-1">
                {points.map((point) => (
                  <div key={point.id} className="flex items-center justify-between text-xs">
                    <span>{point.label}: ({point.x.toFixed(3)}, {point.y.toFixed(3)})</span>
                    <Button
                      variant="ghost"
                      size="sm"
                      onClick={() => removePoint(point.id)}
                      className="h-6 w-6 p-0"
                    >
                      <X className="h-3 w-3" />
                    </Button>
                  </div>
                ))}
              </div>
            </div>
          )}

          {/* Измерения */}
          {measurements.length > 0 && (
            <div className="space-y-2">
              <h4 className="font-medium text-sm">Измерения:</h4>
              <div className="space-y-1">
                {measurements.map((measurement) => (
                  <div key={measurement.id} className="text-xs">
                    <div>ΔX: {measurement.distanceX.toFixed(3)}</div>
                    <div>ΔY: {measurement.distanceY.toFixed(3)}</div>
                    <div>Общее: {measurement.distanceTotal.toFixed(3)}</div>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}

      {/* Summary */}
      <div className="text-xs text-muted-foreground">
        Всего точек данных: {currentData.length}
        {visibleFilters.size > 0 && (
          <span> • Активных фильтров: {visibleFilters.size}</span>
        )}
        {points.length > 0 && (
          <span> • Точок: {points.length}</span>
        )}
        {measurements.length > 0 && (
          <span> • Измерений: {measurements.length}</span>
        )}
        {zoomArea && (
          <span> • Масштабировано</span>
        )}
      </div>
    </div>
  );
}
