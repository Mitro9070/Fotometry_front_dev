import { useRef, useEffect, Suspense, useState, useCallback } from "react";
import { Canvas, useFrame } from "@react-three/fiber";
import { OrbitControls, Text, Line } from "@react-three/drei";
import * as THREE from "three";
import { ObservationListItemDTO } from "@/types/api";
import { logger } from "@/lib/logger";
import { useSatellitePosition } from "@/hooks/useSatellites";

interface Orbit3DProps {
  observation: ObservationListItemDTO;
  viewMode: "current" | "observation";
  satelliteData?: any;
  coordinatesData?: any;
}

// Компонент загрузки
function LoadingFallback() {
  return (
    <div className="flex items-center justify-center h-full">
      <div className="text-center">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-primary mx-auto mb-2"></div>
        <div className="text-sm text-muted-foreground">Загрузка 3D сцены...</div>
      </div>
    </div>
  );
}

// Компонент Земли
function Earth() {
  const earthRef = useRef<THREE.Mesh>(null!);
  
  useFrame(() => {
    if (earthRef.current) {
      earthRef.current.rotation.y += 0.005;
    }
  });

  return (
    <mesh ref={earthRef}>
      <sphereGeometry args={[1, 32, 32]} />
      <meshPhongMaterial color="hsl(200, 60%, 40%)" />
    </mesh>
  );
}

// Компонент КА
function Spacecraft({ position }: { position: [number, number, number] }) {
  const spacecraftRef = useRef<THREE.Group>(null!);
  
  useFrame(() => {
    if (spacecraftRef.current) {
      spacecraftRef.current.rotation.z += 0.02;
    }
  });

  return (
    <group ref={spacecraftRef} position={position}>
      {/* Основное тело КА */}
      <mesh>
        <boxGeometry args={[0.2, 0.2, 0.3]} />
        <meshPhongMaterial color="hsl(0, 70%, 50%)" />
      </mesh>
      
      {/* Солнечные панели */}
      <mesh position={[-0.4, 0, 0]}>
        <boxGeometry args={[0.3, 0.8, 0.05]} />
        <meshPhongMaterial color="hsl(240, 50%, 30%)" />
      </mesh>
      <mesh position={[0.4, 0, 0]}>
        <boxGeometry args={[0.3, 0.8, 0.05]} />
        <meshPhongMaterial color="hsl(240, 50%, 30%)" />
      </mesh>
      
      {/* Антенна */}
      <mesh position={[0, 0, 0.2]}>
        <cylinderGeometry args={[0.02, 0.02, 0.3]} />
        <meshPhongMaterial color="hsl(0, 0%, 80%)" />
      </mesh>
    </group>
  );
}

// Компонент станции наблюдения
function ObservationStation({ position }: { position: [number, number, number] }) {
  return (
    <group position={position}>
      <mesh>
        <coneGeometry args={[0.1, 0.2, 8]} />
        <meshPhongMaterial color="hsl(268, 83%, 57%)" />
      </mesh>
      <Text
        position={[0, 0.3, 0]}
        fontSize={0.1}
        color="hsl(268, 83%, 57%)"
      >
        Станция
      </Text>
    </group>
  );
}

 // Компонент орбиты
 function OrbitPath({ satelliteData, coordinatesData, orbitRadius = 2.5 }: { satelliteData?: any; coordinatesData?: any; orbitRadius?: number }) {
   const points = [];
   const radius = orbitRadius;
  
  // Если есть координатные данные, используем их для построения орбиты
  if (coordinatesData && coordinatesData.coordinates && coordinatesData.coordinates.length > 0) {
    const coordinates = coordinatesData.coordinates;
    
    coordinates.forEach((coord: any) => {
      const hourAngleRad = (coord.hourAngle * Math.PI) / 180;
      const deltaRad = (coord.deltaDeg * Math.PI) / 180;
      
      points.push(new THREE.Vector3(
        radius * Math.cos(hourAngleRad) * Math.cos(deltaRad),
        radius * Math.sin(hourAngleRad) * Math.cos(deltaRad),
        radius * Math.sin(deltaRad)
      ));
    });
  } else if (satelliteData && satelliteData.inclinationDeg && !isNaN(Number(satelliteData.inclinationDeg))) {
    const inclination = (Number(satelliteData.inclinationDeg) * Math.PI) / 180;
    const raan = satelliteData.raOfAscNode && !isNaN(Number(satelliteData.raOfAscNode)) ? 
      (Number(satelliteData.raOfAscNode) * Math.PI) / 180 : 0;
    const eccentricity = satelliteData.eccentricity && !isNaN(Number(satelliteData.eccentricity)) ? 
      Number(satelliteData.eccentricity) : 0.01;
    
    for (let i = 0; i <= 64; i++) {
      const angle = (i / 64) * Math.PI * 2;
      const r = radius * (1 - eccentricity * Math.cos(angle));
      
      points.push(new THREE.Vector3(
        r * Math.cos(angle) * Math.cos(raan) - r * Math.sin(angle) * Math.sin(raan) * Math.cos(inclination),
        r * Math.cos(angle) * Math.sin(raan) + r * Math.sin(angle) * Math.cos(raan) * Math.cos(inclination),
        r * Math.sin(angle) * Math.sin(inclination)
      ));
    }
  } else {
    // Простая круговая орбита
    for (let i = 0; i <= 64; i++) {
      const angle = (i / 64) * Math.PI * 2;
      points.push(new THREE.Vector3(
        Math.cos(angle) * radius,
        Math.sin(angle) * radius * 0.8,
        Math.sin(angle * 2) * 0.5
      ));
    }
  }

     return (
     <Line
       points={points}
       color="#8884d8"
       lineWidth={2}
       dashed
       dashScale={50}
       gapSize={10}
     />
   );
}

// Линии для фазовых углов
function PhaseAngleLines({ 
  earthPos, 
  spacecraftPos, 
  stationPos, 
  sunPos 
}: {
  earthPos: [number, number, number];
  spacecraftPos: [number, number, number];
  stationPos: [number, number, number];
  sunPos: [number, number, number];
}) {
  // Линия Земля - КА
  const earthToSatellite = [
    new THREE.Vector3(...earthPos),
    new THREE.Vector3(...spacecraftPos)
  ];
  
  // Линия КА - Солнце
  const satelliteToSun = [
    new THREE.Vector3(...spacecraftPos),
    new THREE.Vector3(...sunPos)
  ];
  
  // Линия Станция - КА
  const stationToSatellite = [
    new THREE.Vector3(...stationPos),
    new THREE.Vector3(...spacecraftPos)
  ];

  return (
    <>
      <Line points={earthToSatellite} color="hsl(60, 84%, 60%)" lineWidth={1} />
      <Line points={satelliteToSun} color="hsl(45, 100%, 50%)" lineWidth={1} />
      <Line points={stationToSatellite} color="hsl(268, 83%, 57%)" lineWidth={1} />
    </>
  );
}

// Основная 3D сцена
function Scene3D({ viewMode, satelliteData, coordinatesData, observation, onPhaseAnglesUpdate }: { 
  viewMode: "current" | "observation"; 
  satelliteData?: any;
  coordinatesData?: any;
  observation: ObservationListItemDTO;
  onPhaseAnglesUpdate: (phaseAngle: number, elevationAngle: number, positionData?: any) => void;
}) {
  // Позиции объектов
  const earthPos: [number, number, number] = [0, 0, 0];
  
  // Получаем реальное положение спутника
  const { data: positionData } = useSatellitePosition(
    satelliteData?.id || null,
    viewMode === "observation" ? observation?.startTime : undefined
  );
  
     // Расчет позиции КА
   let spacecraftPos: [number, number, number];
   let orbitRadius = 2.5;
   
   if (coordinatesData && coordinatesData.coordinates && coordinatesData.coordinates.length > 0) {
     // Используем реальные координатные данные для позиции спутника
     const coordinates = coordinatesData.coordinates;
     
     if (viewMode === "current") {
       // Для текущего положения используем последнюю координату
       const lastCoord = coordinates[coordinates.length - 1];
       const hourAngleRad = (lastCoord.hourAngle * Math.PI) / 180;
       const deltaRad = (lastCoord.deltaDeg * Math.PI) / 180;
       
       spacecraftPos = [
         orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad),
         orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad),
         orbitRadius * Math.sin(deltaRad)
       ];
     } else {
       // Для "на момент наблюдения" используем первую координату
       const firstCoord = coordinates[0];
       const hourAngleRad = (firstCoord.hourAngle * Math.PI) / 180;
       const deltaRad = (firstCoord.deltaDeg * Math.PI) / 180;
       
       spacecraftPos = [
         orbitRadius * Math.cos(hourAngleRad) * Math.cos(deltaRad),
         orbitRadius * Math.sin(hourAngleRad) * Math.cos(deltaRad),
         orbitRadius * Math.sin(deltaRad)
       ];
     }
   } else if (positionData?.success && positionData.position) {
     // Используем реальные данные о положении
     const lat = positionData.position.latitude * Math.PI / 180;
     const lon = positionData.position.longitude * Math.PI / 180;
     const alt = positionData.position.altitude / 6371; // Нормализуем к радиусу Земли
     
     orbitRadius = 1 + alt;
     spacecraftPos = [
       orbitRadius * Math.cos(lat) * Math.cos(lon),
       orbitRadius * Math.cos(lat) * Math.sin(lon),
       orbitRadius * Math.sin(lat)
     ];
   } else if (satelliteData && satelliteData.inclinationDeg && !isNaN(Number(satelliteData.inclinationDeg))) {
     // Используем TLE данные для расчета позиции
     const inclination = (Number(satelliteData.inclinationDeg) * Math.PI) / 180;
     const raan = satelliteData.raOfAscNode && !isNaN(Number(satelliteData.raOfAscNode)) ? 
       (Number(satelliteData.raOfAscNode) * Math.PI) / 180 : 0;
     const eccentricity = satelliteData.eccentricity && !isNaN(Number(satelliteData.eccentricity)) ? 
       Number(satelliteData.eccentricity) : 0.01;
     const meanAnomaly = satelliteData.meanAnomaly && !isNaN(Number(satelliteData.meanAnomaly)) ? 
       (Number(satelliteData.meanAnomaly) * Math.PI) / 180 : 0;
     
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
     
     spacecraftPos = [
       r * Math.cos(angle) * Math.cos(raan) - r * Math.sin(angle) * Math.sin(raan) * Math.cos(inclination),
       r * Math.cos(angle) * Math.sin(raan) + r * Math.sin(angle) * Math.cos(raan) * Math.cos(inclination),
       r * Math.sin(angle) * Math.sin(inclination)
     ];
   } else {
     // Простая круговая орбита
     const angle = viewMode === "current" ? Math.PI * 0.5 : Math.PI * 0.3;
     spacecraftPos = [
       Math.cos(angle) * orbitRadius,
       Math.sin(angle) * orbitRadius * 0.8,
       Math.sin(angle * 2) * 0.5
     ];
   }
  
     const stationAngle = Math.PI * 1.2;
   const stationPos: [number, number, number] = [
     Math.cos(stationAngle) * 1.0,
     Math.sin(stationAngle) * 1.0,
     0.0
   ];
  
  const sunPos: [number, number, number] = [8, 6, 4];

  // Расчет фазовых углов
  const earthToSatellite = new THREE.Vector3(...spacecraftPos).sub(new THREE.Vector3(...earthPos));
  const satelliteToSun = new THREE.Vector3(...sunPos).sub(new THREE.Vector3(...spacecraftPos));
  const stationToSatellite = new THREE.Vector3(...spacecraftPos).sub(new THREE.Vector3(...stationPos));
  
  const phaseAngle = earthToSatellite.angleTo(satelliteToSun) * (180 / Math.PI);
  const elevationAngle = stationToSatellite.angleTo(new THREE.Vector3(0, 0, 1)) * (180 / Math.PI);

  // Обновляем информацию о фазовых углах
  useEffect(() => {
    onPhaseAnglesUpdate(phaseAngle, elevationAngle, positionData);
  }, [phaseAngle, elevationAngle, positionData, onPhaseAnglesUpdate]);

  return (
    <>
      {/* Освещение */}
      <ambientLight intensity={0.3} />
      <directionalLight position={sunPos} intensity={0.8} />
      <pointLight position={sunPos} intensity={0.5} />

      {/* Объекты */}
      <Earth />
      <Spacecraft position={spacecraftPos} />
      <ObservationStation position={stationPos} />
             <OrbitPath satelliteData={satelliteData} coordinatesData={coordinatesData} orbitRadius={orbitRadius} />
      <PhaseAngleLines 
        earthPos={earthPos}
        spacecraftPos={spacecraftPos}
        stationPos={stationPos}
        sunPos={sunPos}
      />

      {/* Солнце */}
      <mesh position={sunPos}>
        <sphereGeometry args={[0.3, 16, 16]} />
        <meshBasicMaterial color="hsl(45, 100%, 60%)" />
      </mesh>
      
             {/* Подписи углов */}
       <Text
         position={[spacecraftPos[0] + 0.5, spacecraftPos[1] + 0.5, spacecraftPos[2]]}
         fontSize={0.15}
         color="#ffffff"
       >
         α = {phaseAngle.toFixed(1)}°
       </Text>
       
       <Text
         position={[spacecraftPos[0] - 0.5, spacecraftPos[1] - 0.5, spacecraftPos[2] + 0.3]}
         fontSize={0.15}
         color="#ffffff"
       >
         β = {elevationAngle.toFixed(1)}°
       </Text>

      {/* Управление камерой */}
      <OrbitControls
        enablePan={true}
        enableZoom={true}
        enableRotate={true}
        minDistance={3}
        maxDistance={15}
      />
    </>
  );
}

// Компонент информационной панели
function InfoPanel({ 
  viewMode, 
  positionData, 
  phaseAngle, 
  elevationAngle 
}: { 
  viewMode: "current" | "observation";
  positionData?: any;
  phaseAngle: number;
  elevationAngle: number;
}) {
  return (
    <div className="absolute top-4 left-4 bg-card/90 backdrop-blur-sm rounded-lg p-3 text-sm space-y-1">
      <div className="font-medium">Фазовые углы:</div>
      <div>Солнце-КА-Земля: α = {phaseAngle.toFixed(1)}°</div>
      <div>Земля-КА-Станция: β = {elevationAngle.toFixed(1)}°</div>
      <div>Элевация: {elevationAngle.toFixed(1)}°</div>
      {positionData?.success && (
        <div className="text-xs text-muted-foreground">
          Высота: {positionData.position.altitude.toFixed(0)} км
        </div>
      )}
      <div className="text-muted-foreground text-xs pt-2">
        {viewMode === "current" ? "Текущее положение" : "На момент наблюдения"}
      </div>
    </div>
  );
}

export function Orbit3D({ observation, viewMode, satelliteData, coordinatesData }: Orbit3DProps) {
  const [phaseAngle, setPhaseAngle] = useState(0);
  const [elevationAngle, setElevationAngle] = useState(0);
  const [positionData, setPositionData] = useState<any>(null);

  useEffect(() => {
    logger.info('Orbit3D', '3D visualization rendered', {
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

  const handlePhaseAnglesUpdate = useCallback((phase: number, elevation: number, position: any) => {
    setPhaseAngle(phase);
    setElevationAngle(elevation);
    setPositionData(position);
  }, []);

  return (
    <div className="w-full h-96 bg-cosmic relative">
      <Suspense fallback={<LoadingFallback />}>
        <Canvas
          camera={{ position: [5, 3, 5], fov: 60 }}
          style={{ background: "hsl(var(--background))" }}
          onError={(error) => {
            logger.error('Orbit3D', 'Canvas error', error as Error);
          }}
        >
          <Scene3D 
            viewMode={viewMode} 
            satelliteData={satelliteData} 
            coordinatesData={coordinatesData}
            observation={observation}
            onPhaseAnglesUpdate={handlePhaseAnglesUpdate}
          />
        </Canvas>
      </Suspense>

      {/* Информационная панель */}
      <InfoPanel 
        viewMode={viewMode}
        positionData={positionData}
        phaseAngle={phaseAngle}
        elevationAngle={elevationAngle}
      />
    </div>
  );
}
