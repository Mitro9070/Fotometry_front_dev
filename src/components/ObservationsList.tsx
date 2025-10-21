import { useState, useEffect, useRef } from "react";
import { ScrollArea } from "@/components/ui/scroll-area";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Search, Calendar, Loader2, Telescope, Clock } from "lucide-react";
import { cn } from "@/lib/utils";
import { logger } from "@/lib/logger";
import { useObservations } from "@/hooks/useObservations";
import { ObservationListItemDTO } from "@/types/api";

interface ObservationsListProps {
  onSelectObservation: (observation: ObservationListItemDTO) => void;
  selectedObservation: ObservationListItemDTO | null;
  spacecraftId?: string | null;
}

export function ObservationsList({ 
  onSelectObservation, 
  selectedObservation, 
  spacecraftId 
}: ObservationsListProps) {
  const [searchTerm, setSearchTerm] = useState("");
  const [filterDate, setFilterDate] = useState("");
  const hasAutoSelected = useRef(false);

  // ✅ НОВОЕ - Получаем наблюдения с фильтрацией по NORAD ID на бэкенде
  const { data: observationsData, isLoading, error } = useObservations(
    spacecraftId ? { noradId: spacecraftId, limit: 100 } : { limit: 100 }
  );

  // Логирование загруженных данных
  useEffect(() => {
    if (observationsData) {
      logger.info('ObservationsList', 'Observations loaded from API', {
        spacecraftId,
        total: observationsData.pagination?.total || 0,
        loaded: observationsData.data?.length || 0,
        withFilters: observationsData.data?.filter(obs => obs.filters?.length > 0).length || 0
      });
    }
  }, [observationsData, spacecraftId]);

  // Фильтруем только по наличию фильтров (фильтрация по спутнику теперь на бэкенде)
  const observationsWithFilters = observationsData?.data?.filter(obs => 
    obs.filters && obs.filters.length > 0
  ) || [];

  // Автоматически выбираем первое наблюдение с фильтрами только при смене спутника
  useEffect(() => {
    if (observationsWithFilters.length > 0 && spacecraftId && !selectedObservation && !hasAutoSelected.current) {
      const firstObservation = observationsWithFilters[0];
      onSelectObservation(firstObservation);
      hasAutoSelected.current = true;
      logger.info('ObservationsList', 'Auto-selected first observation with filters', { 
        observationId: firstObservation.id,
        obsNumber: firstObservation.obsNumber,
        filters: firstObservation.filters,
        spacecraftId,
        totalObservations: observationsWithFilters.length 
      });
    }
  }, [spacecraftId, onSelectObservation, selectedObservation, observationsWithFilters]);

  // Сбрасываем флаг при смене спутника
  useEffect(() => {
    hasAutoSelected.current = false;
  }, [spacecraftId]);

  // Фильтруем наблюдения на клиенте
  const filteredObservations = observationsWithFilters.filter(observation => {
    // Фильтр по поиску
    const searchLower = searchTerm.toLowerCase();
    const matchesSearch = (
      observation.obsNumber?.toLowerCase().includes(searchLower) ||
      observation.obsDate?.toLowerCase().includes(searchLower) ||
      observation.id?.toString().includes(searchLower)
    );

    // Фильтр по дате
    const matchesDate = !filterDate || observation.obsDate === filterDate;

    return matchesSearch && matchesDate;
  });

  const handleObservationSelect = (observation: ObservationListItemDTO) => {
    onSelectObservation(observation);
    logger.userAction('ObservationsList', 'Observation selected', { 
      observationId: observation.id,
      obsNumber: observation.obsNumber,
      filters: observation.filters,
      searchTerm: searchTerm || 'none',
      filterDate: filterDate || 'none'
    });
  };

  if (!spacecraftId) {
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск партиций..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
              disabled
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Telescope className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Выберите спутник для просмотра партиций</p>
          </div>
        </div>
      </div>
    );
  }

  if (isLoading) {
    logger.debug('ObservationsList', 'Loading partitions');
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск партиций..."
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
            <p>Загрузка партиций...</p>
          </div>
        </div>
      </div>
    );
  }

  if (error) {
    logger.error('ObservationsList', 'Failed to load partitions', error);
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск партиций..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Telescope className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Ошибка загрузки партиций</p>
            <p className="text-xs mt-2">{error.message}</p>
          </div>
        </div>
      </div>
    );
  }

  if (!observationsData || observationsWithFilters.length === 0) {
    logger.info('ObservationsList', 'No observations with filters found', {
      totalObservations: observationsData?.data?.length || 0,
      observationsWithFilters: observationsWithFilters.length,
      spacecraftId
    });
    return (
      <div className="flex flex-col h-full">
        <div className="p-4 border-b border-border">
          <div className="relative">
            <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
            <Input
              placeholder="Поиск наблюдений..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              className="pl-10"
            />
          </div>
        </div>
        <div className="flex-1 flex items-center justify-center">
          <div className="text-center text-muted-foreground">
            <Telescope className="h-12 w-12 mx-auto mb-4 opacity-50" />
            <p>Нет наблюдений для спутника {spacecraftId}</p>
            <p className="text-sm mt-2">Выберите другой спутник или загрузите файлы наблюдений</p>
            <Button 
              variant="outline" 
              size="sm" 
              className="mt-4"
              onClick={() => window.location.href = '/upload'}
            >
              Перейти к загрузке
            </Button>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex flex-col h-full">
      {/* Search */}
      <div className="p-3 border-b border-border space-y-2 flex-shrink-0">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
          <Input
            placeholder="Поиск наблюдений..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
        <div className="relative">
          <Calendar className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground h-4 w-4" />
          <Input
            type="date"
            placeholder="Фильтр по дате..."
            value={filterDate}
            onChange={(e) => setFilterDate(e.target.value)}
            className="pl-10"
          />
        </div>
      </div>

      {/* List */}
      <ScrollArea className="flex-1 custom-scrollbar">
        <div className="p-2 space-y-1">
          {filteredObservations.map((observation) => (
            <Button
              key={observation.id}
              variant="ghost"
              onClick={() => handleObservationSelect(observation)}
              className={cn(
                "w-full justify-start text-left p-3 h-auto",
                selectedObservation?.id === observation.id && "bg-primary/10 border border-primary/20"
              )}
            >
              <div className="flex items-start gap-3 w-full">
                <Clock className="h-4 w-4 mt-1 text-primary flex-shrink-0" />
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2 mb-1">
                    <span className="font-medium text-sm truncate">
                      Наблюдение {observation.obsNumber}
                    </span>
                    <Badge variant="outline" className="text-xs">
                      ID: {observation.id}
                    </Badge>
                  </div>
                  <div className="text-xs text-muted-foreground space-y-1">
                    <div>Дата: {observation.obsDate}</div>
                    <div>UTC: +{observation.utcOffsetHours}</div>
                    <div>Станция: {observation.station?.code}</div>
                    <div>Фильтры: {observation.filters?.join(', ')}</div>
                  </div>
                </div>
              </div>
            </Button>
          ))}
        </div>
      </ScrollArea>

      {/* Summary */}
      <div className="p-3 border-t border-border flex-shrink-0">
        <div className="text-xs text-muted-foreground">
          Всего наблюдений с фильтрами: {observationsWithFilters.length}
          {searchTerm && filteredObservations.length !== observationsWithFilters.length && (
            <span> • Найдено: {filteredObservations.length}</span>
          )}
          {filterDate && (
            <span> • Фильтр по дате: {filterDate}</span>
          )}
        </div>
      </div>
    </div>
  );
}