import React from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog';
import { Info, Satellite, Globe, Calendar, MapPin, Users, Tag, Zap, Weight, Orbit, RefreshCw, Navigation } from 'lucide-react';
import { SatelliteDetailDTO } from '@/types/api';
import { useFetchSatelliteData, useUpdateSatelliteTle, useSatellitePosition } from '@/hooks/useSatellites';
import { logger } from '@/lib/logger';

interface SatelliteInfoProps {
  satellite: SatelliteDetailDTO;
  noradId: string;
}

export function SatelliteInfo({ satellite, noradId }: SatelliteInfoProps) {
  const { data: fetchedData, isLoading, refetch } = useFetchSatelliteData(noradId);
  const { mutate: updateTle, isPending: isUpdatingTle } = useUpdateSatelliteTle();
  const { data: positionData, isLoading: isLoadingPosition } = useSatellitePosition(satellite.id);

  const handleFetchData = () => {
    logger.userAction('SatelliteInfo', 'Fetch satellite data', { noradId });
    refetch();
  };

  const handleUpdateTle = () => {
    logger.userAction('SatelliteInfo', 'Update TLE data', { satelliteId: satellite.id });
    updateTle(satellite.id);
  };

  const getStatusColor = (status: string | null) => {
    if (!status) return 'secondary';
    switch (status.toUpperCase()) {
      case 'IN ORBIT':
        return 'default';
      case 'DECAYED':
        return 'destructive';
      case 'LAUNCHED':
        return 'outline';
      default:
        return 'secondary';
    }
  };

  const formatDate = (dateString: string | null) => {
    if (!dateString) return 'Не указана';
    return new Date(dateString).toLocaleDateString('ru-RU');
  };

  const formatNumber = (value: number | null) => {
    if (value === null || value === undefined) return 'Не указано';
    return value.toLocaleString('ru-RU');
  };

  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button 
          variant="outline" 
          size="sm" 
          className="h-8 w-8 p-0"
          onClick={(e) => e.stopPropagation()}
        >
          <Info className="h-4 w-4" />
        </Button>
      </DialogTrigger>
      <DialogContent className="max-w-4xl max-h-[80vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <Satellite className="h-5 w-5" />
            Информация о спутнике
          </DialogTitle>
        </DialogHeader>

        <div className="space-y-6">
          {/* Основная информация */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg">Основная информация</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-muted-foreground">NORAD ID</label>
                  <p className="text-lg font-semibold">{satellite.noradId}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Статус</label>
                  <div className="mt-1">
                    <Badge variant={getStatusColor(satellite.status)}>
                      {satellite.status || 'Неизвестно'}
                    </Badge>
                  </div>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Название</label>
                  <p className="text-lg">{satellite.satelliteName || satellite.commonName || 'Не указано'}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Международный код</label>
                  <p className="text-lg">{satellite.internationalCode || 'Не указан'}</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* Запуск и владение */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg flex items-center gap-2">
                <Calendar className="h-5 w-5" />
                Запуск и владение
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Дата запуска</label>
                  <p className="text-lg">{formatDate(satellite.launchDate)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Страна</label>
                  <p className="text-lg">{satellite.country || 'Не указана'}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Владелец</label>
                  <p className="text-lg">{satellite.owner || 'Не указан'}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Категория</label>
                  <p className="text-lg">{satellite.category || 'Не указана'}</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* Орбитальные параметры */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg flex items-center gap-2">
                <Orbit className="h-5 w-5" />
                Орбитальные параметры
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Апогей (км)</label>
                  <p className="text-lg">{formatNumber(satellite.apogeeKm)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Перигей (км)</label>
                  <p className="text-lg">{formatNumber(satellite.perigeeKm)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Наклонение (°)</label>
                  <p className="text-lg">{formatNumber(satellite.inclinationDeg)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Период (мин)</label>
                  <p className="text-lg">{formatNumber(satellite.periodMin)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Эксцентриситет</label>
                  <p className="text-lg">{formatNumber(satellite.eccentricity)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Большая полуось (км)</label>
                  <p className="text-lg">{formatNumber(satellite.semiMajorAxisKm)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Среднее движение (об/день)</label>
                  <p className="text-lg">{formatNumber(satellite.meanMotion)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Прямое восхождение узла (°)</label>
                  <p className="text-lg">{formatNumber(satellite.raOfAscNode)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Аргумент перигея (°)</label>
                  <p className="text-lg">{formatNumber(satellite.argOfPericenter)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Средняя аномалия (°)</label>
                  <p className="text-lg">{formatNumber(satellite.meanAnomaly)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">B* (1/ER)</label>
                  <p className="text-lg">{formatNumber(satellite.bstar)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Виток на эпоху</label>
                  <p className="text-lg">{formatNumber(satellite.revAtEpoch)}</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* TLE данные */}
          {(satellite.tleLine1 || satellite.tleLine2) && (
            <Card>
              <CardHeader>
                <CardTitle className="text-lg flex items-center gap-2">
                  <RefreshCw className="h-5 w-5" />
                  TLE данные
                  {satellite.tleEpoch && (
                    <Badge variant="outline" className="ml-2">
                      Эпоха: {formatDate(satellite.tleEpoch)}
                    </Badge>
                  )}
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-4">
                <div className="space-y-2">
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Line 1</label>
                    <p className="text-sm font-mono bg-muted p-2 rounded break-all">
                      {satellite.tleLine1 || 'Не доступно'}
                    </p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Line 2</label>
                    <p className="text-sm font-mono bg-muted p-2 rounded break-all">
                      {satellite.tleLine2 || 'Не доступно'}
                    </p>
                  </div>
                </div>
                <Button 
                  onClick={handleUpdateTle} 
                  disabled={isUpdatingTle}
                  variant="outline"
                  size="sm"
                >
                  {isUpdatingTle ? 'Обновление...' : 'Обновить TLE'}
                </Button>
              </CardContent>
            </Card>
          )}

          {/* Текущее положение */}
          {positionData && (
            <Card>
              <CardHeader>
                <CardTitle className="text-lg flex items-center gap-2">
                  <Navigation className="h-5 w-5" />
                  Текущее положение
                </CardTitle>
              </CardHeader>
              <CardContent className="space-y-4">
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Широта (°)</label>
                    <p className="text-lg">{positionData.position.latitude.toFixed(2)}</p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Долгота (°)</label>
                    <p className="text-lg">{positionData.position.longitude.toFixed(2)}</p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Высота (км)</label>
                    <p className="text-lg">{positionData.position.altitude.toFixed(1)}</p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Скорость (км/с)</label>
                    <p className="text-lg">{positionData.position.velocity.toFixed(1)}</p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Азимут (°)</label>
                    <p className="text-lg">{positionData.position.azimuth.toFixed(1)}</p>
                  </div>
                  <div>
                    <label className="text-sm font-medium text-muted-foreground">Элевация (°)</label>
                    <p className="text-lg">{positionData.position.elevation.toFixed(1)}</p>
                  </div>
                </div>
                <div className="text-sm text-muted-foreground">
                  Время расчета: {new Date(positionData.calculationTime).toLocaleString('ru-RU')}
                </div>
              </CardContent>
            </Card>
          )}

          {/* Физические характеристики */}
          <Card>
            <CardHeader>
              <CardTitle className="text-lg flex items-center gap-2">
                <Weight className="h-5 w-5" />
                Физические характеристики
              </CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Масса (кг)</label>
                  <p className="text-lg">{formatNumber(satellite.massKg)}</p>
                </div>
                <div>
                  <label className="text-sm font-medium text-muted-foreground">Мощность (Вт)</label>
                  <p className="text-lg">{formatNumber(satellite.powerW)}</p>
                </div>
              </div>
            </CardContent>
          </Card>

          {/* Описание миссии */}
          {satellite.missionDescription && (
            <Card>
              <CardHeader>
                <CardTitle className="text-lg flex items-center gap-2">
                  <Tag className="h-5 w-5" />
                  Описание миссии
                </CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-base leading-relaxed">{satellite.missionDescription}</p>
              </CardContent>
            </Card>
          )}

          {/* Кнопка обновления данных */}
          <Card>
            <CardContent className="pt-6">
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-sm text-muted-foreground">
                    Последнее обновление: {formatDate(satellite.lastUpdated)}
                  </p>
                </div>
                <Button 
                  onClick={handleFetchData} 
                  disabled={isLoading}
                  variant="outline"
                >
                  {isLoading ? 'Обновление...' : 'Обновить данные'}
                </Button>
              </div>
            </CardContent>
          </Card>
        </div>
      </DialogContent>
    </Dialog>
  );
}
