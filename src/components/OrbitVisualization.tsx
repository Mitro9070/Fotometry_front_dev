import { useEffect, useRef } from "react";
import { ObservationListItemDTO } from "@/types/api";
import { logger } from "@/lib/logger";

interface OrbitVisualizationProps {
  observation: ObservationListItemDTO;
  viewMode: "current" | "observation";
  satelliteData?: any;
  coordinatesData?: any;
}

export function OrbitVisualization({ observation, viewMode, satelliteData, coordinatesData }: OrbitVisualizationProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    logger.info('OrbitVisualization', 'Component rendered', {
      observationId: observation.id,
      viewMode,
      hasSatelliteData: !!satelliteData,
      hasCoordinatesData: !!coordinatesData,
      coordinatesCount: coordinatesData?.coordinates?.length || 0,
      satelliteData: satelliteData ? {
        id: satelliteData.id,
        noradId: satelliteData.noradId,
        inclinationDeg: satelliteData.inclinationDeg,
        eccentricity: satelliteData.eccentricity,
        raOfAscNode: satelliteData.raOfAscNode,
        meanAnomaly: satelliteData.meanAnomaly,
        meanMotion: satelliteData.meanMotion,
        tleLine1: satelliteData.tleLine1,
        tleLine2: satelliteData.tleLine2
      } : null,
      coordinatesData: coordinatesData ? {
        coordinatesCount: coordinatesData.coordinates?.length || 0,
        firstCoordinate: coordinatesData.coordinates?.[0],
        lastCoordinate: coordinatesData.coordinates?.[coordinatesData.coordinates.length - 1]
      } : null
    });
  }, [observation.id, viewMode, satelliteData, coordinatesData]);

  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    // Получаем значения CSS переменных
    const computedStyle = getComputedStyle(document.documentElement);
    const colors = {
      background: `hsl(${computedStyle.getPropertyValue('--background').trim()})`,
      primary: `hsl(${computedStyle.getPropertyValue('--primary').trim()})`,
      primaryForeground: `hsl(${computedStyle.getPropertyValue('--primary-foreground').trim()})`,
      accent: `hsl(${computedStyle.getPropertyValue('--accent').trim()})`,
      destructive: `hsl(${computedStyle.getPropertyValue('--destructive').trim()})`,
      chartV: `hsl(${computedStyle.getPropertyValue('--chart-v').trim()})`,
      chartIntegral: `hsl(${computedStyle.getPropertyValue('--chart-integral').trim()})`,
      foreground: `hsl(${computedStyle.getPropertyValue('--foreground').trim()})`,
      mutedForeground: `hsl(${computedStyle.getPropertyValue('--muted-foreground').trim()})`
    };

    // Настройка канваса
    const rect = canvas.getBoundingClientRect();
    canvas.width = rect.width * window.devicePixelRatio;
    canvas.height = rect.height * window.devicePixelRatio;
    ctx.scale(window.devicePixelRatio, window.devicePixelRatio);

    const width = rect.width;
    const height = rect.height;
    const centerX = width / 2;
    const centerY = height / 2;

    // Очистка канваса
    ctx.fillStyle = colors.background;
    ctx.fillRect(0, 0, width, height);

    // Рисуем Землю
    const earthRadius = Math.min(width, height) * 0.15;
    
    // Земля (градиент)
    const earthGradient = ctx.createRadialGradient(centerX, centerY, 0, centerX, centerY, earthRadius);
    earthGradient.addColorStop(0, colors.primary);
    earthGradient.addColorStop(0.7, colors.primary.replace(')', ' / 0.8)'));
    earthGradient.addColorStop(1, colors.primary.replace(')', ' / 0.3)'));
    
    ctx.fillStyle = earthGradient;
    ctx.beginPath();
    ctx.arc(centerX, centerY, earthRadius, 0, Math.PI * 2);
    ctx.fill();

    // Контуры континентов (упрощенные)
    ctx.strokeStyle = colors.primaryForeground.replace(')', ' / 0.3)');
    ctx.lineWidth = 1;
    ctx.beginPath();
    // Простые линии для имитации континентов
    ctx.moveTo(centerX - earthRadius * 0.7, centerY - earthRadius * 0.3);
    ctx.lineTo(centerX - earthRadius * 0.3, centerY - earthRadius * 0.5);
    ctx.moveTo(centerX + earthRadius * 0.2, centerY - earthRadius * 0.6);
    ctx.lineTo(centerX + earthRadius * 0.6, centerY - earthRadius * 0.2);
    ctx.stroke();

    // Рисуем орбиту на основе реальных координатных данных
    const orbitRadius = earthRadius * 2.5;
    
    if (coordinatesData && coordinatesData.coordinates && coordinatesData.coordinates.length > 0) {
      // Используем реальные координатные данные для построения орбиты
      const coordinates = coordinatesData.coordinates;
      
      ctx.strokeStyle = colors.accent;
      ctx.lineWidth = 2;
      ctx.setLineDash([5, 5]);
      ctx.beginPath();
      
      // Строим орбиту на основе координат
      coordinates.forEach((coord: any, index: number) => {
        // Преобразуем координаты в позицию на экране
        const hourAngle = coord.hourAngle || 0;
        const deltaDeg = coord.deltaDeg || 0;
        
        // Преобразуем в радианы
        const hourAngleRad = (hourAngle * Math.PI) / 180;
        const deltaRad = (deltaDeg * Math.PI) / 180;
        
        // Рассчитываем позицию на орбите
        const x = centerX + orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad);
        const y = centerY + orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad);
        
        if (index === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      });
      
      // Замыкаем орбиту
      if (coordinates.length > 0) {
        const firstCoord = coordinates[0];
        const hourAngleRad = (firstCoord.hourAngle * Math.PI) / 180;
        const deltaRad = (firstCoord.deltaDeg * Math.PI) / 180;
        const x = centerX + orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad);
        const y = centerY + orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad);
        ctx.lineTo(x, y);
      }
      
      ctx.stroke();
    } else if (satelliteData && satelliteData.inclinationDeg) {
      // Fallback: используем TLE данные если нет координатных данных
      const eccentricity = satelliteData.eccentricity || 0.01;
      const inclination = satelliteData.inclinationDeg * Math.PI / 180;
      
      ctx.strokeStyle = colors.accent;
      ctx.lineWidth = 2;
      ctx.setLineDash([5, 5]);
      ctx.beginPath();
      
      for (let i = 0; i <= 360; i += 5) {
        const angle = (i * Math.PI) / 180;
        const r = orbitRadius * (1 - eccentricity * Math.cos(angle));
        const x = centerX + r * Math.cos(angle);
        const y = centerY + r * Math.sin(angle) * Math.cos(inclination);
        
        if (i === 0) {
          ctx.moveTo(x, y);
        } else {
          ctx.lineTo(x, y);
        }
      }
      ctx.stroke();
    } else {
      // Простая круговая орбита как последний fallback
      ctx.strokeStyle = colors.accent;
      ctx.lineWidth = 2;
      ctx.setLineDash([5, 5]);
      ctx.beginPath();
      ctx.arc(centerX, centerY, orbitRadius, 0, Math.PI * 2);
      ctx.stroke();
    }
    
    ctx.setLineDash([]);

    // Позиция КА (зависит от режима просмотра)
    let satelliteX, satelliteY;
    
    if (coordinatesData && coordinatesData.coordinates && coordinatesData.coordinates.length > 0) {
      // Используем реальные координатные данные для позиции спутника
      const coordinates = coordinatesData.coordinates;
      
      if (viewMode === "current") {
        // Для текущего положения используем последнюю координату
        const lastCoord = coordinates[coordinates.length - 1];
        const hourAngleRad = (lastCoord.hourAngle * Math.PI) / 180;
        const deltaRad = (lastCoord.deltaDeg * Math.PI) / 180;
        
        satelliteX = centerX + orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad);
        satelliteY = centerY + orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad);
      } else {
        // Для "на момент наблюдения" используем первую координату
        const firstCoord = coordinates[0];
        const hourAngleRad = (firstCoord.hourAngle * Math.PI) / 180;
        const deltaRad = (firstCoord.deltaDeg * Math.PI) / 180;
        
        satelliteX = centerX + orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad);
        satelliteY = centerY + orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad);
      }
    } else if (satelliteData && satelliteData.inclinationDeg) {
      // Fallback: используем TLE данные для расчета позиции
      const eccentricity = satelliteData.eccentricity || 0.01;
      const inclination = satelliteData.inclinationDeg * Math.PI / 180;
      const meanAnomaly = satelliteData.meanAnomaly ? satelliteData.meanAnomaly * Math.PI / 180 : 0;
      
      // Для "на момент наблюдения" используем время наблюдения
      let angle;
      if (viewMode === "current") {
        // Для текущего положения используем фиксированное время, чтобы избежать анимации
        angle = Math.PI * 0.5; // 90 градусов
      } else {
        // Для "на момент наблюдения" используем фиксированное время
        angle = Math.PI * 0.3; // 54 градуса
      }
      const r = orbitRadius * (1 - eccentricity * Math.cos(angle));
      
      satelliteX = centerX + r * Math.cos(angle);
      satelliteY = centerY + r * Math.sin(angle) * Math.cos(inclination);
    } else {
      // Простая круговая орбита как последний fallback
      const angle = viewMode === "current" ? Math.PI * 0.5 : Math.PI * 0.3;
      satelliteX = centerX + Math.cos(angle) * orbitRadius;
      satelliteY = centerY + Math.sin(angle) * orbitRadius;
    }

    // КА
    ctx.fillStyle = colors.destructive;
    ctx.beginPath();
    ctx.arc(satelliteX, satelliteY, 6, 0, Math.PI * 2);
    ctx.fill();
    
    // Солнечные панели КА
    ctx.strokeStyle = colors.destructive;
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(satelliteX - 15, satelliteY);
    ctx.lineTo(satelliteX + 15, satelliteY);
    ctx.stroke();

    // Станция наблюдения
    const stationAngle = Math.PI * 1.2;
    const stationX = centerX + Math.cos(stationAngle) * earthRadius * 1.2;
    const stationY = centerY + Math.sin(stationAngle) * earthRadius * 1.2;
    
    ctx.fillStyle = colors.chartV;
    ctx.beginPath();
    ctx.arc(stationX, stationY, 4, 0, Math.PI * 2);
    ctx.fill();
    
    // Линия от станции к КА
    ctx.strokeStyle = colors.chartV;
    ctx.lineWidth = 1;
    ctx.setLineDash([3, 3]);
    ctx.beginPath();
    ctx.moveTo(stationX, stationY);
    ctx.lineTo(satelliteX, satelliteY);
    ctx.stroke();
    ctx.setLineDash([]);

    // Солнце (в правом верхнем углу)
    const sunX = width - 50;
    const sunY = 50;
    
    const sunGradient = ctx.createRadialGradient(sunX, sunY, 0, sunX, sunY, 20);
    sunGradient.addColorStop(0, colors.chartIntegral);
    sunGradient.addColorStop(1, colors.chartIntegral.replace(')', ' / 0.3)'));
    
    ctx.fillStyle = sunGradient;
    ctx.beginPath();
    ctx.arc(sunX, sunY, 20, 0, Math.PI * 2);
    ctx.fill();

    // Линия от КА к Солнцу
    ctx.strokeStyle = colors.chartIntegral;
    ctx.lineWidth = 1;
    ctx.setLineDash([3, 3]);
    ctx.beginPath();
    ctx.moveTo(satelliteX, satelliteY);
    ctx.lineTo(sunX, sunY);
    ctx.stroke();
    ctx.setLineDash([]);

    // Подписи
    ctx.fillStyle = colors.foreground;
    ctx.font = "12px sans-serif";
    ctx.textAlign = "center";
    
    // Подпись КА
    ctx.fillText("КА", satelliteX, satelliteY - 15);
    
    // Подпись станции
    ctx.fillText("Станция", stationX, stationY - 15);
    
    // Подпись Солнца
    ctx.fillText("Солнце", sunX, sunY - 30);

         // Фазовые углы (исправленный расчет)
     // Вектор от Земли к спутнику
     const earthToSatelliteX = satelliteX - centerX;
     const earthToSatelliteY = satelliteY - centerY;
     
     // Вектор от спутника к Солнцу
     const satelliteToSunX = sunX - satelliteX;
     const satelliteToSunY = sunY - satelliteY;
     
     // Вектор от станции к спутнику
     const stationToSatelliteX = satelliteX - stationX;
     const stationToSatelliteY = satelliteY - stationY;
     
     // Нормализуем векторы
     const earthToSatelliteLength = Math.sqrt(earthToSatelliteX * earthToSatelliteX + earthToSatelliteY * earthToSatelliteY);
     const satelliteToSunLength = Math.sqrt(satelliteToSunX * satelliteToSunX + satelliteToSunY * satelliteToSunY);
     const stationToSatelliteLength = Math.sqrt(stationToSatelliteX * stationToSatelliteX + stationToSatelliteY * stationToSatelliteY);
     
     // Косинус фазового угла (Солнце-КА-Земля)
     const cosPhaseAngle = (earthToSatelliteX * satelliteToSunX + earthToSatelliteY * satelliteToSunY) / 
                          (earthToSatelliteLength * satelliteToSunLength);
     const phaseAngle = Math.acos(Math.max(-1, Math.min(1, cosPhaseAngle))) * (180 / Math.PI);
     
     // Угол элевации (относительно горизонта)
     const elevationAngle = Math.asin(Math.abs(stationToSatelliteY) / stationToSatelliteLength) * (180 / Math.PI);

    // Информационная панель
    ctx.fillStyle = colors.background.replace(')', ' / 0.9)');
    ctx.fillRect(10, 10, 200, 80);
    
    ctx.fillStyle = colors.foreground;
    ctx.font = "bold 12px sans-serif";
    ctx.textAlign = "left";
    ctx.fillText("Фазовые углы:", 20, 30);
    
    ctx.font = "11px sans-serif";
    ctx.fillText(`Солнце-КА-Земля: α = ${phaseAngle.toFixed(1)}°`, 20, 45);
    ctx.fillText(`Земля-КА-Станция: β = ${elevationAngle.toFixed(1)}°`, 20, 60);
    ctx.fillText(`Элевация: ${elevationAngle.toFixed(1)}°`, 20, 75);

    logger.info('OrbitVisualization', '2D visualization rendered', {
      observationId: observation.id,
      viewMode,
      phaseAngle: phaseAngle.toFixed(1),
      elevationAngle: elevationAngle.toFixed(1)
    });

  }, [observation.id, viewMode, satelliteData, coordinatesData]);

  return (
    <div className="w-full h-96 relative">
      <canvas
        ref={canvasRef}
        className="w-full h-full"
        style={{ background: "hsl(var(--background))" }}
      />
    </div>
  );
}
