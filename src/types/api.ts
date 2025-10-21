// Базовые типы
export interface Station {
  id: number;
  code: string;
  latitudeDeg: number;
  longitudeDeg: number;
  altitudeM: number;
}

export interface Observation {
  id: number;
  station: Station;
  obsDate: string;
  obsNumber: string;
  utcOffsetHours: number;
  averagingPeriodSec?: number;
  etalonDurationSec?: number;
  etalonSignal?: number;
  sourceFileName?: string;
  sourceSha256?: string;
}

export interface Filter {
  id: number;
  code: string;
  magnitude: number;
  samples: number;
}

export interface Coordinate {
  id: number;
  hourAngle: number;
  deltaDeg: number;
  timeLocalDecHours: number;
}

export interface SignalPoint {
  idx: number;
  value: number;
}

export interface MagnitudePoint {
  idx: number;
  value: number;
}

export interface SpectralPeak {
  rank: number;
  amplitude: number;
  no: number;
  percentile: number;
  periodSec: number;
}

// DTO для запросов
export interface ObservationsListParams {
  noradId?: string;           // ✅ НОВОЕ - NORAD ID спутника (рекомендуется)
  satelliteId?: number;       // ✅ НОВОЕ - ID спутника в БД
  stationCode?: string;
  dateFrom?: string;
  dateTo?: string;
  obsNumber?: string;
  filterCode?: string;
  limit?: number;
  page?: number;
  offset?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

export interface FileUploadDTO {
  file: File;
  stationCode?: string;
  uploadedBy?: string;
}

// DTO для ответов
export interface ObservationListItemDTO {
  id: number;
  station: Station;
  obsDate: string;
  obsNumber: string;
  utcOffsetHours: number;
  filters: string[];
  satelliteNumber?: string;
  noradId?: string;
  satelliteId?: number;
  satelliteName?: string;
  stationCode?: string;
  startTime?: string;
  endTime?: string;
  duration?: number;
  totalPoints?: number;
  activeFilters?: number;
  coordinates?: any[];
  createdAt?: string;
  updatedAt?: string;
}

export interface ObservationDetailDTO extends ObservationListItemDTO {
  averagingPeriodSec?: number;
  etalonDurationSec?: number;
  etalonSignal?: number;
  sourceFileName?: string;
  sourceSha256?: string;
  coordinates: Coordinate[];
  filters: Filter[];
}

export interface ObservationsListResponse {
  data: ObservationListItemDTO[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    pages: number;
  };
}

export interface ObservationResponseDTO {
  id: number;
  observation: Observation;
  station: Station;
  filters: Filter[];
  coordinatesCount: number;
}

export interface CoordinatesResponse {
  coordinates: Coordinate[];
}

export interface SignalsResponse {
  signals: SignalPoint[];
}

export interface MagnitudesResponse {
  magnitudes: MagnitudePoint[];
}

export interface SpectralPeaksResponse {
  peaks: SpectralPeak[];
}

export interface AnalyticsFiltersResponse {
  filterCode: string;
  count: number;
  avgMagnitude: number;
  minMagnitude: number;
  maxMagnitude: number;
}

export interface AnalyticsStatsResponse {
  totalObservations: number;
  totalFilters: number;
  totalCoordinates: number;
  stationStats: Array<{
    stationCode: string;
    count: number;
  }>;
  dateRange: {
    minDate: string;
    maxDate: string;
  };
}

export interface AnalyticsMagnitudesResponse {
  filterCode: string;
  avgMagnitude: number;
  minMagnitude: number;
  maxMagnitude: number;
  stdDevMagnitude: number;
}

// Устаревшие типы для совместимости
export interface ObservationDTO {
  // Для обратной совместимости
}

export interface FileUploadResponse {
  id: number;
  filename: string;
}

export interface IngestResultDTO {
  id: number;
  filename: string;
  message: string;
}

// Партиция КА
export interface SatellitePartition {
  id: number;
  pointCode: string;
  latitude: number;
  longitude: number;
  altitude: number;
  dateObs: string;
  obsNumber: string;
  timeOffsetUtc: number;
  etalonSignal: number | null;
  etalonDuration: number | null;
  avgPeriod: number;
  satelliteNumber: string;
  partitionTimeSeconds: number;
  createdAt: string;
  updatedAt: string;
  coordinates: Coordinate[];
  filters: Filter[];
}

// Типы для спутников
export interface SatelliteDTO {
  id: number;
  noradId: string;
  internationalCode: string | null;
  satelliteName: string | null;
  commonName: string | null;
  launchDate: string | null;
  status: string | null;
  country: string | null;
  owner: string | null;
  category: string | null;
  // TLE данные
  tleLine1: string | null;
  tleLine2: string | null;
  tleEpoch: string | null;
  // Орбитальные параметры
  meanMotion: number | null;
  eccentricity: number | null;
  inclinationDeg: number | null;
  raOfAscNode: number | null;
  argOfPericenter: number | null;
  meanAnomaly: number | null;
  bstar: number | null;
  revAtEpoch: number | null;
  // Вычисленные параметры
  apogeeKm: number | null;
  perigeeKm: number | null;
  periodMin: number | null;
  semiMajorAxisKm: number | null;
  massKg: number | null;
  powerW: number | null;
  missionDescription: string | null;
  lastUpdated: string;
  createdAt: string;
  updatedAt: string;
}

export interface SatellitesResponseDTO {
  data: SatelliteDTO[];
  total: number;
}

export interface SatelliteDetailDTO extends SatelliteDTO {
  // Дополнительные поля для детальной информации
  orbitalElements?: {
    epoch: string;
    meanMotion: number;
    meanAnomaly: number;
    argumentOfPerigee: number;
    rightAscensionOfAscendingNode: number;
  };
  tle?: {
    line1: string;
    line2: string;
  };
}

// Типы для позиционирования спутников
export interface SatellitePosition {
  latitude: number;
  longitude: number;
  altitude: number;
  velocity: number;
  azimuth: number;
  elevation: number;
}

export interface SatellitePositionResponse {
  success: boolean;
  satellite: {
    id: number;
    name: string;
    noradId: string;
  };
  position: SatellitePosition;
  calculationTime: string;
}

export interface ObserverLocation {
  latitude: number;
  longitude: number;
  altitude: number;
}

export interface SatelliteVisibility {
  isVisible: boolean;
  elevation: number;
  azimuth: number;
  distance: number;
  angularDistance: number;
}

export interface SatelliteVisibilityResponse {
  success: boolean;
  satellite: {
    id: number;
    name: string;
    noradId: string;
  };
  observer: ObserverLocation;
  position: SatellitePosition;
  visibility: SatelliteVisibility;
  calculationTime: string;
}

// Типы для поиска спутников
export interface SatelliteSearchData {
  name: string;
  noradId: string;
  intlDesignator: string;
  line1: string;
  line2: string;
  epoch: string;
  inclination: number;
  raan: number;
  eccentricity: number;
  argOfPerigee: number;
  meanAnomaly: number;
  meanMotion: number;
}

export interface SatelliteSearchResponse {
  success: boolean;
  total: number;
  satellites: SatelliteSearchData[];
}

// Типы для загрузки файлов с данными спутника (соответствует каталогу)
export interface SatelliteUploadData {
  name: string;        // Название спутника из каталога
  noradId: string;     // NORAD ID
  line1: string;       // TLE line 1
  line2: string;       // TLE line 2
}

export interface FileUploadWithSatelliteDTO {
  file: File;
  satelliteData: SatelliteUploadData;
  position?: SatellitePosition;
  source?: string;
}
