import { useState } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { 
  Info, 
  MapPin, 
  Clock, 
  Filter, 
  BarChart3, 
  Satellite,
  Calendar,
  Thermometer,
  Timer
} from "lucide-react";
import { cn } from "@/lib/utils";
import { logger } from "@/lib/logger";
import { ObservationListItemDTO } from "@/types/api";
import { useCoordinates, useFilters, useSpectralPeaks } from "@/hooks/useObservations";

interface InfoPanelProps {
  observation: ObservationListItemDTO | null;
}

export function InfoPanel({ observation }: InfoPanelProps) {
  const [activeTab, setActiveTab] = useState("general");

  // Получаем дополнительные данные
  const { data: coordinates } = useCoordinates(observation?.id || null);
  const { data: filters } = useFilters(observation?.id || null);
  const { data: spectralPeaks } = useSpectralPeaks(observation?.id || null, filters?.[0]?.code || '');

  if (!observation) {
    return (
      <Card>
        <CardHeader>
          <CardTitle className="flex items-center gap-2">
            <Info className="h-5 w-5" />
            Информация о партиции
          </CardTitle>
        </CardHeader>
        <CardContent>
          <div className="text-center text-muted-foreground py-8">
            <Info className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Выберите партицию для просмотра информации</p>
          </div>
        </CardContent>
      </Card>
    );
  }

  return (
    <Card>
      <CardHeader>
        <CardTitle className="flex items-center gap-2">
          <Info className="h-5 w-5" />
          Информация о партиции
        </CardTitle>
      </CardHeader>
      <CardContent>
        <Tabs value={activeTab} onValueChange={setActiveTab}>
          <TabsList className="grid w-full grid-cols-4">
            <TabsTrigger value="general">Общая</TabsTrigger>
            <TabsTrigger value="coordinates">Координаты</TabsTrigger>
            <TabsTrigger value="filters">Фильтры</TabsTrigger>
            <TabsTrigger value="spectra">Спектры</TabsTrigger>
          </TabsList>

          {/* Общая информация */}
          <TabsContent value="general" className="space-y-4">
            <div className="grid grid-cols-2 gap-4">
              <div className="space-y-2">
                <div className="flex items-center gap-2">
                  <BarChart3 className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">Наблюдение:</span>
                  <Badge variant="outline">{observation.obsNumber}</Badge>
                </div>
                <div className="flex items-center gap-2">
                  <Calendar className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">Дата:</span>
                  <span className="text-sm">{observation.obsDate}</span>
                </div>
                <div className="flex items-center gap-2">
                  <Clock className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">UTC:</span>
                  <span className="text-sm">+{observation.utcOffsetHours} ч</span>
                </div>
              </div>
              <div className="space-y-2">
                <div className="flex items-center gap-2">
                  <MapPin className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">Станция:</span>
                  <Badge variant="outline">{observation.station?.code}</Badge>
                </div>
                <div className="flex items-center gap-2">
                  <Thermometer className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">Координаты:</span>
                  <span className="text-sm">{observation.station?.latitudeDeg}°, {observation.station?.longitudeDeg}°</span>
                </div>
                <div className="flex items-center gap-2">
                  <Filter className="h-4 w-4 text-muted-foreground" />
                  <span className="text-sm font-medium">Фильтры:</span>
                  <span className="text-sm">{observation.filters?.join(', ')}</span>
                </div>
              </div>
            </div>

            {/* Эталонные данные */}
            <div className="space-y-2">
              <h4 className="font-medium text-sm">Эталонные данные</h4>
              <div className="grid grid-cols-2 gap-2 text-xs">
                <div className="space-y-1">
                  <div className="text-muted-foreground">Сигнал за 10.0 сек:</div>
                  <div className="font-medium">2441.0</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Длительность эталона:</div>
                  <div className="font-medium">10.0 сек</div>
                </div>
              </div>
              
              {/* Таблица эталонных данных */}
              <div className="mt-2">
                <div className="text-xs text-muted-foreground mb-1">Фильтр | Зв_вел | А─ekst | В─ekst | ekst | сигма</div>
                <div className="space-y-1 text-xs">
                  <div className="flex justify-between">
                    <span className="w-8">B</span>
                    <span className="w-12">12.52</span>
                    <span className="w-12">0.868</span>
                    <span className="w-12">-0.0843</span>
                    <span className="w-12">0.425</span>
                    <span className="w-12">0.037</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="w-8">V</span>
                    <span className="w-12">12.33</span>
                    <span className="w-12">0.647</span>
                    <span className="w-12">-0.0772</span>
                    <span className="w-12">0.240</span>
                    <span className="w-12">0.026</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="w-8">R</span>
                    <span className="w-12">11.37</span>
                    <span className="w-12">0.668</span>
                    <span className="w-12">-0.1000</span>
                    <span className="w-12">0.139</span>
                    <span className="w-12">0.030</span>
                  </div>
                </div>
              </div>
            </div>

            {/* Параметры наблюдения */}
            <div className="space-y-2">
              <h4 className="font-medium text-sm">Параметры наблюдения</h4>
              <div className="grid grid-cols-2 gap-2 text-xs">
                <div className="space-y-1">
                  <div className="text-muted-foreground">Начало B:</div>
                  <div className="font-medium">2.0457</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Начало V:</div>
                  <div className="font-medium">2.0859</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Начало R:</div>
                  <div className="font-medium">2.1301</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Интервал:</div>
                  <div className="font-medium">4.00 мин</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Шаг:</div>
                  <div className="font-medium">0.500 сек</div>
                </div>
                <div className="space-y-1">
                  <div className="text-muted-foreground">Отсчетов:</div>
                  <div className="font-medium">480</div>
                </div>
              </div>
            </div>
          </TabsContent>

          {/* Координаты */}
          <TabsContent value="coordinates">
            {coordinates && coordinates.length > 0 ? (
              <div className="space-y-2">
                <div className="flex items-center justify-between">
                  <h4 className="text-sm font-medium">Координаты ({coordinates.length} точек)</h4>
                  <Badge variant="outline">{coordinates.length} точек</Badge>
                </div>
                <div className="max-h-60 overflow-y-auto space-y-1">
                  {coordinates.map((coord, index) => (
                    <div key={index} className="flex items-center justify-between text-sm p-2 bg-muted/50 rounded">
                      <span>Точка {index + 1}</span>
                      <div className="flex gap-4">
                        <span>HA: {coord.hourAngle?.toFixed(4)}</span>
                        <span>δ: {coord.deltaDeg?.toFixed(4)}°</span>
                        {coord.timeLocalDecHours && (
                          <span>Время: {coord.timeLocalDecHours.toFixed(2)} ч</span>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            ) : (
              <div className="text-center text-muted-foreground py-8">
                <MapPin className="h-8 w-8 mx-auto mb-2 opacity-50" />
                <p>Нет данных о координатах</p>
              </div>
            )}
          </TabsContent>

          {/* Фильтры */}
          <TabsContent value="filters">
            {filters && filters.length > 0 ? (
              <div className="space-y-2">
                <div className="flex items-center justify-between">
                  <h4 className="text-sm font-medium">Фильтры</h4>
                  <Badge variant="outline">{filters.length} фильтров</Badge>
                </div>
                <div className="grid gap-2">
                  {filters.map((filter, index) => (
                    <div key={index} className="flex items-center justify-between p-2 bg-muted/50 rounded">
                      <div className="flex items-center gap-2">
                        <Filter className="h-4 w-4" />
                        <Badge variant="secondary">{filter.code}</Badge>
                      </div>
                      {filter.magnitude && (
                        <span className="text-sm">m = {filter.magnitude}</span>
                      )}
                    </div>
                  ))}
                </div>
              </div>
            ) : (
              <div className="text-center text-muted-foreground py-8">
                <Filter className="h-8 w-8 mx-auto mb-2 opacity-50" />
                <p>Нет данных о фильтрах</p>
              </div>
            )}
          </TabsContent>

          {/* Спектральные пики */}
          <TabsContent value="spectra">
            {spectralPeaks && spectralPeaks.length > 0 ? (
              <div className="space-y-2">
                <div className="flex items-center justify-between">
                  <h4 className="text-sm font-medium">Спектральные пики</h4>
                  <Badge variant="outline">{spectralPeaks.length} пиков</Badge>
                </div>
                <div className="max-h-60 overflow-y-auto space-y-1">
                  {spectralPeaks.slice(0, 10).map((peak, index) => (
                    <div key={index} className="flex items-center justify-between text-sm p-2 bg-muted/50 rounded">
                      <span>Пик {index + 1}</span>
                      <div className="flex gap-4">
                        <span>Амплитуда: {peak.amplitude?.toFixed(2)}</span>
                        <span>Период: {peak.periodSec?.toFixed(2)} сек</span>
                        <span>Ранг: {peak.rank}</span>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            ) : (
              <div className="text-center text-muted-foreground py-8">
                <BarChart3 className="h-8 w-8 mx-auto mb-2 opacity-50" />
                <p>Нет данных о спектральных пиках</p>
              </div>
            )}
          </TabsContent>
        </Tabs>
      </CardContent>
    </Card>
  );
}