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
      { time: "2024-09-04T22:24:15Z", ra: 150.5, dec: 45.2, range: 400.5 },
      { time: "2024-09-04T22:24:20Z", ra: 150.6, dec: 45.3, range: 400.3 },
      { time: "2024-09-04T22:24:25Z", ra: 150.7, dec: 45.4, range: 400.1 },
      { time: "2024-09-04T22:24:30Z", ra: 150.8, dec: 45.5, range: 399.9 },
      { time: "2024-09-04T22:24:35Z", ra: 150.9, dec: 45.6, range: 399.7 }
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
      { time: "2024-09-04T22:24:30Z", ra: 151.0, dec: 45.7, range: 399.5 },
      { time: "2024-09-04T22:24:35Z", ra: 151.1, dec: 45.8, range: 399.3 },
      { time: "2024-09-04T22:24:40Z", ra: 151.2, dec: 45.9, range: 399.1 },
      { time: "2024-09-04T22:24:45Z", ra: 151.3, dec: 46.0, range: 398.9 },
      { time: "2024-09-04T22:24:50Z", ra: 151.4, dec: 46.1, range: 398.7 }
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
      { time: "2024-09-04T22:24:59Z", ra: 151.5, dec: 46.2, range: 398.5 },
      { time: "2024-09-04T22:25:04Z", ra: 151.6, dec: 46.3, range: 398.3 },
      { time: "2024-09-04T22:25:09Z", ra: 151.7, dec: 46.4, range: 398.1 },
      { time: "2024-09-04T22:25:14Z", ra: 151.8, dec: 46.5, range: 397.9 },
      { time: "2024-09-04T22:25:19Z", ra: 151.9, dec: 46.6, range: 397.7 }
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


