import { useState, useEffect } from "react";
import { ScrollArea } from "@/components/ui/scroll-area";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Search, Satellite, Loader2, Info, RefreshCw } from "lucide-react";
import { cn } from "@/lib/utils";
import { logger } from "@/lib/logger";
import { useSatellites } from "@/hooks/useSatellites";
import { SatelliteInfo } from "./SatelliteInfo";
import { useQueryClient } from '@tanstack/react-query';
import { satelliteKeys } from '@/services/api';

interface SpacecraftListProps {
  onSelectSpacecraft: (id: string) => void;
  selectedSpacecraft: string | null;
}

export function SpacecraftList({ onSelectSpacecraft, selectedSpacecraft }: SpacecraftListProps) {
  const [searchTerm, setSearchTerm] = useState("");
  const queryClient = useQueryClient();

  // Получаем список спутников из API
  const { data: satellitesResponse, isLoading, error, refetch } = useSatellites();
  const satellites = satellitesResponse?.data || [];

  // Функция для обновления списка спутников
  const handleRefresh = async () => {
    try {
      await refetch();
      logger.info('SpacecraftList', 'Satellites list refreshed');
    } catch (error) {
      logger.error('SpacecraftList', 'Failed to refresh satellites list', { error });
    }
  };

  // Автоматически выбираем первый спутник при первом рендере
  useEffect(() => {
    if (satellites && satellites.length > 0 && !selectedSpacecraft) {
      const firstSatellite = satellites[0].noradId;
      onSelectSpacecraft(firstSatellite);
      logger.info('SpacecraftList', 'Auto-selected first satellite', { 
        satelliteId: firstSatellite,
        totalSatellites: satellites.length 
      });
    }
  }, [satellites, selectedSpacecraft, onSelectSpacecraft]);

  const filteredSatellites = satellites.filter(satellite => {
    const searchLower = searchTerm.toLowerCase();
    const satelliteName = satellite.satelliteName || satellite.commonName || satellite.noradId;
    return (
      satellite.noradId?.toLowerCase().includes(searchLower) ||
      satellite.satelliteName?.toLowerCase().includes(searchLower) ||
      satellite.commonName?.toLowerCase().includes(searchLower) ||
      satellite.internationalCode?.toLowerCase().includes(searchLower) ||
      satellite.category?.toLowerCase().includes(searchLower) ||
      satellite.id?.toString().includes(searchLower) ||
      satelliteName.toLowerCase().includes(searchLower)
    );
  });

  const handleSatelliteSelect = (satelliteId: string) => {
    onSelectSpacecraft(satelliteId);
    logger.userAction('SpacecraftList', 'Satellite selected', { 
      satelliteId,
      searchTerm: searchTerm || 'none'
    });
  };

  if (isLoading) {
    logger.debug('SpacecraftList', 'Loading satellites');
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск спутников..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
              disabled
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Loader2 className="h-12 w-12 mx-auto mb-4 opacity-50 animate-spin" />
            <p>Загрузка КА...</p>
          </div>
        </div>
      </div>
    );
  }

  if (error) {
    logger.error('SpacecraftList', 'Failed to load satellites', error);
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск КА..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Satellite className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Ошибка загрузки спутников</p>
            <p className="text-xs mt-2">{error.message}</p>
          </div>
        </div>
      </div>
    );
  }

  if (!satellites || satellites.length === 0) {
    logger.info('SpacecraftList', 'No satellites found');
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск КА..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Satellite className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Нет данных о спутниках</p>
            <p className="text-sm mt-2">Загрузите файлы наблюдений</p>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex flex-col h-full">
      {/* Search */}
      <div className="p-3 border-b border-border flex-shrink-0">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
          <Input
            placeholder="Поиск КА..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
      </div>

      {/* List */}
      <ScrollArea className="flex-1 custom-scrollbar">
        <div className="p-2 space-y-1">
          {filteredSatellites.map((satellite) => {
            const satelliteId = satellite.noradId;
            // Приоритет: satelliteName > commonName > NORAD ID как название
            const satelliteName = satellite.satelliteName || satellite.commonName || satelliteId;
            const hasKnownName = satellite.satelliteName || satellite.commonName;
            
            return (
              <div
                key={satelliteId}
                className={cn(
                  "border rounded-lg p-2 transition-all cursor-pointer hover:bg-muted/50 hover:shadow-sm",
                  selectedSpacecraft === satelliteId && "bg-primary/10 border-primary/20 shadow-sm"
                )}
                onClick={() => handleSatelliteSelect(satelliteId)}
              >
                <div className="flex items-center gap-2 w-full">
                  <Satellite className="h-3 w-3 text-primary flex-shrink-0" />
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-2 mb-1">
                      <span className="font-medium text-xs truncate" title={satelliteName}>
                        {satelliteName}
                      </span>
                      <Badge 
                        variant={hasKnownName ? 'default' : 'secondary'} 
                        className="text-xs px-1 py-0.5 text-[10px]"
                      >
                        {hasKnownName ? 'Имя' : 'Только NORAD'}
                      </Badge>
                    </div>
                    <div className="text-xs text-muted-foreground">
                      <div className="truncate">NORAD: {satelliteId}</div>
                      {satellite.internationalCode && (
                        <div className="truncate">Код: {satellite.internationalCode}</div>
                      )}
                      {satellite.category && (
                        <div className="truncate">Категория: {satellite.category}</div>
                      )}
                    </div>
                  </div>
                  <div className="flex-shrink-0">
                    <SatelliteInfo satellite={satellite} noradId={satelliteId} />
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </ScrollArea>

      {/* Summary */}
      <div className="p-3 border-t border-border flex-shrink-0">
        <div className="text-xs text-muted-foreground">
          Всего спутников: {satellites.length}
          {searchTerm && filteredSatellites.length !== satellites.length && (
            <span> • Найдено: {filteredSatellites.length}</span>
          )}
        </div>
      </div>
    </div>
  );
}