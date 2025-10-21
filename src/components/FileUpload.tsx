import { useState } from "react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Upload as UploadIcon, File as FileIcon, Loader2, CheckCircle, AlertCircle, Search, Satellite } from "lucide-react";
import { useToast } from "@/hooks/use-toast";
import { logger } from "@/lib/logger";
import apiService from "@/services/api";
import { FileUploadDTO, SatelliteSearchData, SatelliteUploadData } from "@/types/api";

export function FileUpload() {
  const [file, setFile] = useState<File | null>(null);
  const [isUploading, setIsUploading] = useState(false);
  const [uploadStatus, setUploadStatus] = useState<'idle' | 'success' | 'error'>('idle');
  const [uploadMessage, setUploadMessage] = useState("");
  
  // Новые состояния для поиска спутников
  const [searchQuery, setSearchQuery] = useState("");
  const [isSearching, setIsSearching] = useState(false);
  const [searchResults, setSearchResults] = useState<SatelliteSearchData[]>([]);
  const [selectedSatellite, setSelectedSatellite] = useState<SatelliteSearchData | null>(null);
  const [searchError, setSearchError] = useState("");
  
  const { toast } = useToast();

  // Поиск спутников
  const handleSearchSatellites = async () => {
    if (!searchQuery.trim()) {
      toast({
        title: "Ошибка",
        description: "Введите название спутника или NORAD ID",
        variant: "destructive",
      });
      return;
    }

    setIsSearching(true);
    setSearchError("");
    setSearchResults([]);

    try {
      const response = await apiService.searchSatellites(searchQuery.trim());
      
      if (response.success && response.satellites.length > 0) {
        setSearchResults(response.satellites);
        logger.info('FileUpload', 'Satellite search successful', { 
          query: searchQuery,
          resultsCount: response.satellites.length 
        });
      } else {
        setSearchError("Спутники не найдены");
        logger.info('FileUpload', 'No satellites found', { query: searchQuery });
      }
    } catch (error: any) {
      setSearchError("Ошибка поиска спутников");
      logger.error('FileUpload', 'Satellite search failed', error, { query: searchQuery });
      
      toast({
        title: "Ошибка поиска",
        description: "Не удалось найти спутники",
        variant: "destructive",
      });
    } finally {
      setIsSearching(false);
    }
  };

  // Выбор спутника из результатов поиска
  const handleSatelliteSelect = (satelliteId: string) => {
    const satellite = searchResults.find(s => 
      `${s.name}-${s.noradId}` === satelliteId
    );
    
    if (satellite) {
      setSelectedSatellite(satellite);
      logger.userAction('FileUpload', 'Satellite selected', { 
        satelliteName: satellite.name,
        noradId: satellite.noradId
      });
    }
  };

  const handleFileChange = (event: React.ChangeEvent<HTMLInputElement>) => {
    const selectedFile = event.target.files?.[0];
    if (selectedFile) {
      // Валидация файла на фронтенде - принимаем любые файлы
      // Проверяем только размер файла
      
      if (selectedFile.size > 50 * 1024 * 1024) { // 50MB
        toast({
          title: "Файл слишком большой",
          description: "Максимальный размер файла: 50MB",
          variant: "destructive",
        });
        return;
      }
      
      setFile(selectedFile);
      setUploadStatus('idle');
      logger.userAction('FileUpload', 'File selected', { 
        filename: selectedFile.name, 
        size: selectedFile.size,
        type: selectedFile.type 
      });
    }
  };

  const handleUpload = async () => {
    if (!file) {
      logger.warn('FileUpload', 'Upload attempted without file');
      toast({
        title: "Ошибка",
        description: "Пожалуйста, выберите файл",
        variant: "destructive",
      });
      return;
    }

    if (!selectedSatellite) {
      logger.warn('FileUpload', 'Upload attempted without satellite');
      toast({
        title: "Ошибка",
        description: "Пожалуйста, выберите спутник",
        variant: "destructive",
      });
      return;
    }

    setIsUploading(true);
    setUploadStatus('idle');

    logger.info('FileUpload', 'Starting file upload with satellite data', { 
      filename: file.name, 
      size: file.size,
      satelliteName: selectedSatellite.name,
      noradId: selectedSatellite.noradId
    });

    try {
      // Подготавливаем данные спутника для загрузки (новый формат API)
      const satelliteData: SatelliteUploadData = {
        name: selectedSatellite.name,
        noradId: selectedSatellite.noradId,
        line1: selectedSatellite.line1,
        line2: selectedSatellite.line2
      };

      const result = await apiService.uploadFileWithSatelliteData(
        file,
        satelliteData
      );
      
      setUploadStatus('success');
      setUploadMessage(`Файл ${result.filename} успешно загружен (ID: ${result.id})`);
      
      logger.info('FileUpload', 'File upload with satellite data successful', { 
        filename: result.filename, 
        id: result.id,
        satelliteName: satelliteData.name,
        noradId: satelliteData.noradId
      });
      
      toast({
        title: "Успешно",
        description: `Файл ${result.filename} загружен для спутника ${satelliteData.name}`,
      });

      // Сброс формы
      setFile(null);
      setSelectedSatellite(null);
      setSearchResults([]);
      setSearchQuery("");
      
      // Сброс input файла
      const fileInput = document.getElementById('file-upload') as HTMLInputElement;
      if (fileInput) {
        fileInput.value = '';
      }

    } catch (error: any) {
      setUploadStatus('error');
      
      // Улучшенная обработка ошибок
      let errorMessage = "Ошибка при загрузке файла";
      
      if (error.message) {
        if (error.message.includes('Неподдерживаемый MIME-тип')) {
          errorMessage = "Неподдерживаемый тип файла. Проверьте формат файла.";
        } else if (error.message.includes('file size')) {
          errorMessage = "Файл слишком большой. Максимальный размер: 50MB";
        } else if (error.message.includes('network') || error.message.includes('fetch')) {
          errorMessage = "Ошибка сети. Проверьте подключение к серверу";
        } else if (error.message.includes('уже существует')) {
          errorMessage = "Наблюдение с такими данными уже существует";
        } else {
          errorMessage = error.message;
        }
      }
      
      setUploadMessage(errorMessage);
      
      logger.error('FileUpload', 'File upload with satellite data failed', error, { 
        filename: file.name, 
        size: file.size,
        satelliteName: selectedSatellite.data.satelliteName,
        errorMessage 
      });
      
      toast({
        title: "Ошибка загрузки",
        description: errorMessage,
        variant: "destructive",
      });
    } finally {
      setIsUploading(false);
    }
  };

  return (
    <Card className="p-6">
      <div className="flex items-center gap-2 mb-6">
        <UploadIcon className="h-5 w-5 text-primary" />
        <h3 className="font-semibold">Загрузка файла наблюдений</h3>
      </div>

      <div className="space-y-6">
        {/* Поиск спутника */}
        <div className="space-y-4">
          <div className="flex items-center gap-2">
            <Satellite className="h-4 w-4 text-primary" />
            <Label className="text-sm font-medium">Поиск спутника</Label>
          </div>
          
          <div className="flex gap-2">
            <Input
              placeholder="Введите название спутника или NORAD ID (например: KAZSAT или 39728)"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              onKeyPress={(e) => e.key === 'Enter' && handleSearchSatellites()}
              disabled={isSearching}
            />
            <Button
              onClick={handleSearchSatellites}
              disabled={isSearching || !searchQuery.trim()}
              variant="outline"
            >
              {isSearching ? (
                <Loader2 className="h-4 w-4 animate-spin" />
              ) : (
                <Search className="h-4 w-4" />
              )}
            </Button>
          </div>

          {/* Результаты поиска */}
          {searchError && (
            <div className="flex items-center gap-2 p-3 rounded-lg bg-red-500/10 text-red-600 border border-red-500/20">
              <AlertCircle className="h-4 w-4" />
              <span className="text-sm">{searchError}</span>
            </div>
          )}

          {searchResults.length > 0 && (
            <div className="space-y-2">
              <Label className="text-sm font-medium">Выберите нужный ИСЗ:</Label>
              <Select onValueChange={handleSatelliteSelect}>
                <SelectTrigger>
                  <SelectValue placeholder="Выберите спутник из списка" />
                </SelectTrigger>
                <SelectContent>
                  {searchResults.map((satellite) => (
                    <SelectItem 
                      key={`${satellite.name}-${satellite.noradId}`}
                      value={`${satellite.name}-${satellite.noradId}`}
                    >
                      <div className="flex items-center gap-2">
                        <Satellite className="h-3 w-3" />
                        <span>{satellite.name}</span>
                        <Badge variant="outline" className="text-xs">
                          NORAD: {satellite.noradId}
                        </Badge>
                      </div>
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
          )}

          {/* Выбранный спутник */}
          {selectedSatellite && (
            <div className="flex items-center gap-2 p-3 rounded-lg bg-green-500/10 text-green-600 border border-green-500/20">
              <CheckCircle className="h-4 w-4" />
              <span className="text-sm">
                Выбран: {selectedSatellite.name} (NORAD: {selectedSatellite.noradId})
              </span>
            </div>
          )}
        </div>

        {/* File Input - только после выбора спутника */}
        {selectedSatellite && (
          <div className="space-y-2">
            <Label htmlFor="file-upload">Файл наблюдений (.E)</Label>
            <div className="flex items-center gap-2">
              <Input
                id="file-upload"
                type="file"
                onChange={handleFileChange}
                accept=".E,.e"
                disabled={isUploading}
              />
              {file && (
                <Badge variant="outline" className="flex items-center gap-1">
                  <FileIcon className="h-3 w-3" />
                  {file.name}
                </Badge>
              )}
            </div>
          </div>
        )}

        {/* Upload Button - только после выбора спутника и файла */}
        {selectedSatellite && (
          <Button
            onClick={handleUpload}
            disabled={isUploading || !file}
            className="w-full"
          >
            {isUploading ? (
              <>
                <Loader2 className="h-4 w-4 mr-2 animate-spin" />
                Загрузка...
              </>
            ) : (
              <>
                <UploadIcon className="h-4 w-4 mr-2" />
                Загрузить файл
              </>
            )}
          </Button>
        )}

        {/* Upload Status */}
        {uploadStatus !== 'idle' && (
          <div className={`flex items-center gap-2 p-3 rounded-lg ${
            uploadStatus === 'success' 
              ? 'bg-green-500/10 text-green-600 border border-green-500/20' 
              : 'bg-red-500/10 text-red-600 border border-red-500/20'
          }`}>
            {uploadStatus === 'success' ? (
              <CheckCircle className="h-4 w-4" />
            ) : (
              <AlertCircle className="h-4 w-4" />
            )}
            <span className="text-sm">{uploadMessage}</span>
          </div>
        )}
      </div>
    </Card>
  );
}
