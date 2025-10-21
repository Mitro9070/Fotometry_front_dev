import { ObservationListItemDTO, SatelliteDTO } from '@/types/api';

// Моковые данные спутников
export const mockSatellites: SatelliteDTO[] = [
  {
    id: 1,
    name: "ISS (ZARYA)",
    noradId: "25544",
    tleLine1: "1 25544U 98067A 24001.50000000 .00000000 00000+0 00000+0 0 02",
    tleLine2: "2 25544 51.6400 0.0000 0000001 0.0000 0.0000 15.50000000 01",
    inclinationDeg: 51.64,
    raOfAscNode: 0.0,
    eccentricity: 0.0001,
    meanMotion: 15.5,
    createdAt: "2024-01-01T00:00:00Z",
    updatedAt: "2024-01-01T00:00:00Z"
  },
  {
    id: 2,
    name: "STARLINK-1234",
    noradId: "45678",
    tleLine1: "1 45678U 20001A 24001.50000000 .00000000 00000+0 00000+0 0 02",
    tleLine2: "2 45678 52.0000 0.0000 0000001 0.0000 0.0000 14.20000000 01",
    inclinationDeg: 52.0,
    raOfAscNode: 0.0,
    eccentricity: 0.0001,
    meanMotion: 14.2,
    createdAt: "2024-01-01T00:00:00Z",
    updatedAt: "2024-01-01T00:00:00Z"
  }
];

// Моковые данные наблюдений
export const mockObservations: ObservationListItemDTO[] = [
  {
    id: 1,
    obsNumber: "09042224.15E",
    satelliteId: 1,
    satelliteName: "ISS (ZARYA)",
    noradId: "25544",
    stationCode: "KIS",
    startTime: "2024-09-04T22:24:15Z",
    endTime: "2024-09-04T22:25:30Z",
    duration: 75,
    filters: ["B", "V", "R"],
    totalPoints: 480,
    activeFilters: 1,
    coordinates: [
      { id: 1, hourAngle: 150.5, deltaDeg: 45.2, timeLocalDecHours: 22.404 },
      { id: 2, hourAngle: 150.6, deltaDeg: 45.3, timeLocalDecHours: 22.406 },
      { id: 3, hourAngle: 150.7, deltaDeg: 45.4, timeLocalDecHours: 22.408 },
      { id: 4, hourAngle: 150.8, deltaDeg: 45.5, timeLocalDecHours: 22.410 },
      { id: 5, hourAngle: 150.9, deltaDeg: 45.6, timeLocalDecHours: 22.412 },
      { id: 6, hourAngle: 151.0, deltaDeg: 45.7, timeLocalDecHours: 22.414 },
      { id: 7, hourAngle: 151.1, deltaDeg: 45.8, timeLocalDecHours: 22.416 },
      { id: 8, hourAngle: 151.2, deltaDeg: 45.9, timeLocalDecHours: 22.418 },
      { id: 9, hourAngle: 151.3, deltaDeg: 46.0, timeLocalDecHours: 22.420 },
      { id: 10, hourAngle: 151.4, deltaDeg: 46.1, timeLocalDecHours: 22.422 },
      { id: 11, hourAngle: 151.5, deltaDeg: 46.2, timeLocalDecHours: 22.424 },
      { id: 12, hourAngle: 151.6, deltaDeg: 46.3, timeLocalDecHours: 22.426 },
      { id: 13, hourAngle: 151.7, deltaDeg: 46.4, timeLocalDecHours: 22.428 },
      { id: 14, hourAngle: 151.8, deltaDeg: 46.5, timeLocalDecHours: 22.430 },
      { id: 15, hourAngle: 151.9, deltaDeg: 46.6, timeLocalDecHours: 22.432 },
      { id: 16, hourAngle: 152.0, deltaDeg: 46.7, timeLocalDecHours: 22.434 },
      { id: 17, hourAngle: 152.1, deltaDeg: 46.8, timeLocalDecHours: 22.436 },
      { id: 18, hourAngle: 152.2, deltaDeg: 46.9, timeLocalDecHours: 22.438 },
      { id: 19, hourAngle: 152.3, deltaDeg: 47.0, timeLocalDecHours: 22.440 },
      { id: 20, hourAngle: 152.4, deltaDeg: 47.1, timeLocalDecHours: 22.442 }
    ],
    createdAt: "2024-09-04T22:30:00Z",
    updatedAt: "2024-09-04T22:30:00Z"
  },
  {
    id: 2,
    obsNumber: "09042224.30E",
    satelliteId: 1,
    satelliteName: "ISS (ZARYA)",
    noradId: "25544",
    stationCode: "KIS",
    startTime: "2024-09-04T22:24:30Z",
    endTime: "2024-09-04T22:25:45Z",
    duration: 75,
    filters: ["B", "V", "R"],
    totalPoints: 480,
    activeFilters: 1,
    coordinates: [
      { id: 6, hourAngle: 151.0, deltaDeg: 45.7, timeLocalDecHours: 22.414 },
      { id: 7, hourAngle: 151.1, deltaDeg: 45.8, timeLocalDecHours: 22.416 },
      { id: 8, hourAngle: 151.2, deltaDeg: 45.9, timeLocalDecHours: 22.418 },
      { id: 9, hourAngle: 151.3, deltaDeg: 46.0, timeLocalDecHours: 22.420 },
      { id: 10, hourAngle: 151.4, deltaDeg: 46.1, timeLocalDecHours: 22.422 }
    ],
    createdAt: "2024-09-04T22:31:00Z",
    updatedAt: "2024-09-04T22:31:00Z"
  },
  {
    id: 3,
    obsNumber: "09042224.59E",
    satelliteId: 1,
    satelliteName: "ISS (ZARYA)",
    noradId: "25544",
    stationCode: "KIS",
    startTime: "2024-09-04T22:24:59Z",
    endTime: "2024-09-04T22:26:14Z",
    duration: 75,
    filters: ["B", "V", "R"],
    totalPoints: 480,
    activeFilters: 1,
    coordinates: [
      { id: 11, hourAngle: 151.5, deltaDeg: 46.2, timeLocalDecHours: 22.424 },
      { id: 12, hourAngle: 151.6, deltaDeg: 46.3, timeLocalDecHours: 22.426 },
      { id: 13, hourAngle: 151.7, deltaDeg: 46.4, timeLocalDecHours: 22.428 },
      { id: 14, hourAngle: 151.8, deltaDeg: 46.5, timeLocalDecHours: 22.430 },
      { id: 15, hourAngle: 151.9, deltaDeg: 46.6, timeLocalDecHours: 22.432 }
    ],
    createdAt: "2024-09-04T22:32:00Z",
    updatedAt: "2024-09-04T22:32:00Z"
  }
];

// Моковые данные фотометрии
export const mockPhotometricData = {
  "09042224.15E": {
    B: [
      { time: "2024-09-04T22:24:15Z", magnitude: 12.5, error: 0.1 },
      { time: "2024-09-04T22:24:20Z", magnitude: 12.4, error: 0.1 },
      { time: "2024-09-04T22:24:25Z", magnitude: 12.6, error: 0.1 },
      { time: "2024-09-04T22:24:30Z", magnitude: 12.3, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 12.7, error: 0.1 }
    ],
    V: [
      { time: "2024-09-04T22:24:15Z", magnitude: 11.8, error: 0.1 },
      { time: "2024-09-04T22:24:20Z", magnitude: 11.7, error: 0.1 },
      { time: "2024-09-04T22:24:25Z", magnitude: 11.9, error: 0.1 },
      { time: "2024-09-04T22:24:30Z", magnitude: 11.6, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 12.0, error: 0.1 }
    ],
    R: [
      { time: "2024-09-04T22:24:15Z", magnitude: 11.2, error: 0.1 },
      { time: "2024-09-04T22:24:20Z", magnitude: 11.1, error: 0.1 },
      { time: "2024-09-04T22:24:25Z", magnitude: 11.3, error: 0.1 },
      { time: "2024-09-04T22:24:30Z", magnitude: 11.0, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 11.4, error: 0.1 }
    ]
  },
  "09042224.30E": {
    B: [
      { time: "2024-09-04T22:24:30Z", magnitude: 12.6, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 12.5, error: 0.1 },
      { time: "2024-09-04T22:24:40Z", magnitude: 12.7, error: 0.1 },
      { time: "2024-09-04T22:24:45Z", magnitude: 12.4, error: 0.1 },
      { time: "2024-09-04T22:24:50Z", magnitude: 12.8, error: 0.1 }
    ],
    V: [
      { time: "2024-09-04T22:24:30Z", magnitude: 11.9, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 11.8, error: 0.1 },
      { time: "2024-09-04T22:24:40Z", magnitude: 12.0, error: 0.1 },
      { time: "2024-09-04T22:24:45Z", magnitude: 11.7, error: 0.1 },
      { time: "2024-09-04T22:24:50Z", magnitude: 12.1, error: 0.1 }
    ],
    R: [
      { time: "2024-09-04T22:24:30Z", magnitude: 11.3, error: 0.1 },
      { time: "2024-09-04T22:24:35Z", magnitude: 11.2, error: 0.1 },
      { time: "2024-09-04T22:24:40Z", magnitude: 11.4, error: 0.1 },
      { time: "2024-09-04T22:24:45Z", magnitude: 11.1, error: 0.1 },
      { time: "2024-09-04T22:24:50Z", magnitude: 11.5, error: 0.1 }
    ]
  }
};

// Функция для генерации большего количества точек данных
export function generateMockPhotometricData(obsNumber: string, filter: string, count: number = 480) {
  const data = [];
  const baseTime = new Date("2024-09-04T22:24:15Z");
  const baseMagnitude = filter === "B" ? 12.5 : filter === "V" ? 11.8 : 11.2;
  
  for (let i = 0; i < count; i++) {
    const time = new Date(baseTime.getTime() + i * 1000); // +1 секунда
    const magnitude = baseMagnitude + (Math.random() - 0.5) * 0.5; // ±0.25 звездной величины
    data.push({
      time: time.toISOString(),
      magnitude: Math.round(magnitude * 100) / 100,
      error: 0.1
    });
  }
  
  return data;
}

// Функция для получения моковых данных наблюдения
export function getMockObservationData(obsNumber: string) {
  return mockPhotometricData[obsNumber as keyof typeof mockPhotometricData] || {
    B: generateMockPhotometricData(obsNumber, "B"),
    V: generateMockPhotometricData(obsNumber, "V"),
    R: generateMockPhotometricData(obsNumber, "R")
  };
}


