import { useState, useCallback } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Satellite, Telescope, BarChart3, RefreshCw } from "lucide-react";
import { logger } from "@/lib/logger";
import { SpacecraftList } from "@/components/SpacecraftList";
import { ObservationsList } from "@/components/ObservationsList";
import { PhotometricChart } from "@/components/PhotometricChart";
import { InfoPanel } from "@/components/InfoPanel";
import { useQueryClient } from '@tanstack/react-query';
import { satelliteKeys } from '@/services/api';

import { ObservationListItemDTO } from "@/types/api";

export default function Index() {
  const [selectedSpacecraft, setSelectedSpacecraft] = useState<string | null>(null);
  const [selectedObservation, setSelectedObservation] = useState<ObservationListItemDTO | null>(null);
  const queryClient = useQueryClient();

  const handleSpacecraftSelect = (spacecraftId: string) => {
    setSelectedSpacecraft(spacecraftId);
    setSelectedObservation(null); // Сбрасываем выбранное наблюдение при смене КА
    logger.userAction('Index', 'Spacecraft changed', { spacecraftId });
  };

  const handleObservationSelect = useCallback((observation: ObservationListItemDTO) => {
    setSelectedObservation(observation);
    logger.userAction('Index', 'Observation selected', { 
      observationId: observation.id,
      obsNumber: observation.obsNumber,
      filters: observation.filters
    });
  }, []);

  // Функция для обновления списка спутников
  const handleRefreshSatellites = async () => {
    try {
      await queryClient.invalidateQueries({ queryKey: satelliteKeys.lists() });
      logger.info('Index', 'Satellites list refreshed');
    } catch (error) {
      logger.error('Index', 'Failed to refresh satellites list', { error });
    }
  };

  return (
    <div className="h-screen flex flex-col overflow-hidden">
      <div className="flex items-center gap-2 p-3 border-b border-border flex-shrink-0">
        <Telescope className="h-6 w-6 text-primary" />
        <h1 className="text-2xl font-bold">Анализ фотометрических наблюдений</h1>
      </div>

      <div className="flex-1 flex gap-3 p-3 min-h-0 overflow-hidden">
        {/* Левая панель - КА */}
        <div className="w-72 flex-shrink-0">
          <Card className="h-full flex flex-col overflow-hidden">
            <CardHeader className="pb-2">
              <CardTitle className="flex items-center justify-between text-base">
                <div className="flex items-center gap-2">
                  <Satellite className="h-4 w-4" />
                  Спутники
                </div>
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={handleRefreshSatellites}
                  className="h-6 w-6 p-0"
                  title="Обновить список спутников"
                >
                  <RefreshCw className="h-3 w-3" />
                </Button>
              </CardTitle>
            </CardHeader>
            <CardContent className="p-0 flex-1">
              <SpacecraftList
                onSelectSpacecraft={handleSpacecraftSelect}
                selectedSpacecraft={selectedSpacecraft}
              />
            </CardContent>
          </Card>
        </div>

        {/* Средняя панель - наблюдения */}
        <div className="w-72 flex-shrink-0">
          <Card className="h-full flex flex-col overflow-hidden">
            <CardHeader className="pb-2">
              <CardTitle className="flex items-center gap-2 text-base">
                <BarChart3 className="h-4 w-4" />
                Наблюдения
              </CardTitle>
            </CardHeader>
            <CardContent className="p-0 flex-1 overflow-hidden">
              <ObservationsList
                onSelectObservation={handleObservationSelect}
                selectedObservation={selectedObservation}
                spacecraftId={selectedSpacecraft}
              />
            </CardContent>
          </Card>
        </div>

        {/* Правая панель - область анализа */}
        <div className="flex-1">
          <Card className="h-full flex flex-col overflow-hidden">
            <CardHeader className="pb-2">
              <CardTitle className="flex items-center gap-2 text-base">
                <Telescope className="h-4 w-4" />
                Область анализа наблюдений
              </CardTitle>
            </CardHeader>
            <CardContent className="p-0 flex-1">
              <PhotometricChart observation={selectedObservation} />
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}