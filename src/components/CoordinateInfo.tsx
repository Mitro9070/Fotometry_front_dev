import { useState, useEffect } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Orbit3D } from "./Orbit3D";
import { OrbitVisualization } from "./OrbitVisualization";
import { WebGLDetector } from "./WebGLDetector";
import { Globe, Box, Info, RefreshCw } from "lucide-react";
import { ObservationListItemDTO } from "@/types/api";
import { logger } from "@/lib/logger";
import { useUpdateSatelliteTle } from "@/hooks/useSatellites";
import { useCoordinates } from "@/hooks/useObservations";

interface CoordinateInfoProps {
  observation: ObservationListItemDTO;
  satelliteData?: any;
}

export function CoordinateInfo({ observation, satelliteData }: CoordinateInfoProps) {
  const [viewMode, setViewMode] = useState<"current" | "observation">("current");
  const [showWebGLInfo, setShowWebGLInfo] = useState(false);
  
  const updateTleMutation = useUpdateSatelliteTle();
  
  // Получаем реальные координатные данные
  const { data: coordinatesData, isLoading: isLoadingCoordinates } = useCoordinates(observation.id);

  // Реальные TLE данные из API
  const tleData = satelliteData ? {
    line1: satelliteData.tleLine1 || "TLE данные недоступны",
    line2: satelliteData.tleLine2 || "TLE данные недоступны",
    orbital_elements: {
      inclination: satelliteData.inclinationDeg && !isNaN(Number(satelliteData.inclinationDeg)) ? 
        `${Number(satelliteData.inclinationDeg).toFixed(2)}°` : "Неизвестно",
      raan: satelliteData.raOfAscNode && !isNaN(Number(satelliteData.raOfAscNode)) ? 
        `${Number(satelliteData.raOfAscNode).toFixed(2)}°` : "Неизвестно",
      eccentricity: satelliteData.eccentricity && !isNaN(Number(satelliteData.eccentricity)) ? 
        Number(satelliteData.eccentricity).toFixed(6) : "Неизвестно",
      mean_motion: satelliteData.meanMotion && !isNaN(Number(satelliteData.meanMotion)) ? 
        `${Number(satelliteData.meanMotion).toFixed(2)} об/сут` : "Неизвестно"
    }
  } : {
    line1: "TLE данные недоступны",
    line2: "TLE данные недоступны",
    orbital_elements: {
      inclination: "Неизвестно",
      raan: "Неизвестно",
      eccentricity: "Неизвестно",
      mean_motion: "Неизвестно"
    }
  };

  useEffect(() => {
    logger.info('CoordinateInfo', 'Component rendered', {
      observationId: observation.id,
      viewMode,
      hasSatelliteData: !!satelliteData,
      hasCoordinatesData: !!coordinatesData,
      coordinatesCount: coordinatesData?.coordinates?.length || 0,
      satelliteData: satelliteData ? {
        id: satelliteData.id,
        noradId: satelliteData.noradId,
        hasTleLine1: !!satelliteData.tleLine1,
        hasTleLine2: !!satelliteData.tleLine2,
        inclinationDeg: satelliteData.inclinationDeg,
        raOfAscNode: satelliteData.raOfAscNode,
        eccentricity: satelliteData.eccentricity,
        meanMotion: satelliteData.meanMotion
      } : null,
      coordinatesData: coordinatesData ? {
        coordinatesCount: coordinatesData.coordinates?.length || 0,
        firstCoordinate: coordinatesData.coordinates?.[0],
        lastCoordinate: coordinatesData.coordinates?.[coordinatesData.coordinates.length - 1]
      } : null
    });
  }, [observation.id, viewMode, satelliteData, coordinatesData]);

  return (
    <div className="space-y-4">
      {/* Controls */}
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-2">
          <Button
            variant={viewMode === "current" ? "default" : "outline"}
            size="sm"
            onClick={() => setViewMode("current")}
          >
            Текущее положение
          </Button>
          <Button
            variant={viewMode === "observation" ? "default" : "outline"}
            size="sm"
            onClick={() => setViewMode("observation")}
          >
            На момент наблюдения
          </Button>
        </div>
        
        <Button
          variant="ghost"
          size="sm"
          onClick={() => setShowWebGLInfo(!showWebGLInfo)}
        >
          <Info className="h-4 w-4 mr-2" />
          WebGL Info
        </Button>
      </div>

      {/* Tabs */}
      <Tabs defaultValue="info" className="w-full">
        <TabsList className="grid w-full grid-cols-3">
          <TabsTrigger value="info">Информация</TabsTrigger>
          <TabsTrigger value="2d">Положение КА 2D</TabsTrigger>
          <TabsTrigger value="3d">Положение КА 3D</TabsTrigger>
        </TabsList>
        
        <TabsContent value="info" className="space-y-4">
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Globe className="h-5 w-5" />
                Координатная информация
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              {/* WebGL информация */}
              {showWebGLInfo && (
                <div className="bg-muted/50 rounded-lg p-3">
                  <div className="text-sm font-medium mb-2">Информация о WebGL</div>
                  <WebGLDetector />
                </div>
              )}

              {/* Основные параметры */}
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <div className="text-sm font-medium mb-1">Спутник</div>
                  <div className="text-sm text-muted-foreground">
                    {observation.noradId || observation.satelliteNumber || 'Неизвестно'}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-1">Станция</div>
                  <div className="text-sm text-muted-foreground">
                    {observation.station?.code || 'Неизвестно'}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-1">Дата наблюдения</div>
                  <div className="text-sm text-muted-foreground">
                    {observation.obsDate}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-1">Время UTC</div>
                  <div className="text-sm text-muted-foreground">
                    {observation.obsTime || 'Не указано'}
                  </div>
                </div>
              </div>

              {/* Статус данных */}
              <div className="space-y-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <span className="text-sm font-medium">Статус TLE данных:</span>
                    {satelliteData ? (
                      satelliteData.tleLine1 && satelliteData.tleLine2 ? (
                        <Badge variant="default" className="text-xs">
                          TLE данные доступны
                        </Badge>
                      ) : (
                        <Badge variant="outline" className="text-xs">
                          Данные спутника загружены
                        </Badge>
                      )
                    ) : (
                      <Badge variant="secondary" className="text-xs">
                        Данные не загружены
                      </Badge>
                    )}
                  </div>
                </div>
                
                <div className="flex items-center gap-2">
                  <span className="text-sm font-medium">Статус координат:</span>
                  {isLoadingCoordinates ? (
                    <Badge variant="outline" className="text-xs">
                      Загрузка...
                    </Badge>
                  ) : coordinatesData && coordinatesData.length > 0 ? (
                    <Badge variant="default" className="text-xs">
                      Координаты доступны ({coordinatesData.length} точек)
                    </Badge>
                  ) : (
                    <Badge variant="destructive" className="text-xs">
                      Данных в БД нет
                    </Badge>
                  )}
                </div>
              </div>
              
              {satelliteData && satelliteData.id && !satelliteData.tleLine1 && (
                <div className="flex justify-end">
                  <Button
                    variant="outline"
                    size="sm"
                    onClick={() => updateTleMutation.mutate(satelliteData.id)}
                    disabled={updateTleMutation.isPending}
                    className="text-xs"
                  >
                    <RefreshCw className={`h-3 w-3 mr-1 ${updateTleMutation.isPending ? 'animate-spin' : ''}`} />
                    Обновить TLE
                  </Button>
                </div>
              )}
              
              <div className="space-y-2">
                <div className="text-sm font-medium">TLE Строки</div>
                <div className="bg-muted p-3 rounded-md font-mono text-xs space-y-1">
                  <div>{tleData.line1}</div>
                  <div>{tleData.line2}</div>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-4 pt-2">
                <div>
                  <div className="text-sm font-medium mb-2">Наклонение</div>
                  <div className="text-sm text-muted-foreground">
                    {tleData.orbital_elements.inclination}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-2">RAAN</div>
                  <div className="text-sm text-muted-foreground">
                    {tleData.orbital_elements.raan}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-2">Эксцентриситет</div>
                  <div className="text-sm text-muted-foreground">
                    {tleData.orbital_elements.eccentricity}
                  </div>
                </div>
                <div>
                  <div className="text-sm font-medium mb-2">Среднее движение</div>
                  <div className="text-sm text-muted-foreground">
                    {tleData.orbital_elements.mean_motion}
                  </div>
                </div>
              </div>
              
              {satelliteData?.lastUpdated && (
                <div className="pt-2">
                  <div className="text-sm font-medium mb-1">Последнее обновление TLE</div>
                  <div className="text-sm text-muted-foreground">
                    {new Date(satelliteData.lastUpdated).toLocaleString('ru-RU')}
                  </div>
                </div>
              )}
            </CardContent>
          </Card>
        </TabsContent>
        
        <TabsContent value="2d" className="space-y-4">
          <Card>
            <CardContent className="p-0">
              {!isLoadingCoordinates && (!coordinatesData || coordinatesData.length === 0) ? (
                <div className="flex flex-col items-center justify-center h-64 text-center p-6">
                  <Box className="h-12 w-12 text-muted-foreground mb-4" />
                  <h3 className="text-lg font-semibold mb-2">Данных в БД нет</h3>
                  <p className="text-sm text-muted-foreground mb-4">
                    Координатные данные для этого наблюдения отсутствуют в базе данных
                  </p>
                  <div className="bg-muted/50 rounded-lg p-3 w-full max-w-md">
                    <div className="text-sm font-medium mb-2">Тестовая орбита</div>
                    <p className="text-xs text-muted-foreground">
                      Отображается тестовая орбита на основе TLE данных спутника
                    </p>
                  </div>
                </div>
              ) : (
                <OrbitVisualization 
                  observation={observation}
                  viewMode={viewMode}
                  satelliteData={satelliteData}
                  coordinatesData={coordinatesData}
                />
              )}
            </CardContent>
          </Card>
        </TabsContent>
        
        <TabsContent value="3d" className="space-y-4">
          <Card>
            <CardContent className="p-0">
              {!isLoadingCoordinates && (!coordinatesData || coordinatesData.length === 0) ? (
                <div className="flex flex-col items-center justify-center h-64 text-center p-6">
                  <Box className="h-12 w-12 text-muted-foreground mb-4" />
                  <h3 className="text-lg font-semibold mb-2">Данных в БД нет</h3>
                  <p className="text-sm text-muted-foreground mb-4">
                    Координатные данные для этого наблюдения отсутствуют в базе данных
                  </p>
                  <div className="bg-muted/50 rounded-lg p-3 w-full max-w-md">
                    <div className="text-sm font-medium mb-2">Тестовая орбита</div>
                    <p className="text-xs text-muted-foreground">
                      Отображается тестовая орбита на основе TLE данных спутника
                    </p>
                  </div>
                </div>
              ) : (
                <Orbit3D 
                  observation={observation}
                  viewMode={viewMode}
                  satelliteData={satelliteData}
                  coordinatesData={coordinatesData}
                />
              )}
            </CardContent>
          </Card>
        </TabsContent>
      </Tabs>
    </div>
  );
}
