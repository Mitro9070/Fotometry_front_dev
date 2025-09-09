import { useState } from "react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { Upload as UploadIcon, File as FileIcon, Loader2, CheckCircle, AlertCircle } from "lucide-react";
import { useToast } from "@/hooks/use-toast";
import { logger } from "@/lib/logger";
import apiService from "@/services/api";
import { FileUploadDTO } from "@/types/api";

export function FileUpload() {
  const [file, setFile] = useState<File | null>(null);
  const [isUploading, setIsUploading] = useState(false);
  const [uploadStatus, setUploadStatus] = useState<'idle' | 'success' | 'error'>('idle');
  const [uploadMessage, setUploadMessage] = useState("");
  
  const { toast } = useToast();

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

    setIsUploading(true);
    setUploadStatus('idle');

    logger.info('FileUpload', 'Starting file upload', { 
      filename: file.name, 
      size: file.size 
    });

    try {
      const uploadData: FileUploadDTO = {
        file,
      };

      const result = await apiService.uploadFile(uploadData);
      
      setUploadStatus('success');
      setUploadMessage(`Файл ${result.filename} успешно загружен (ID: ${result.id})`);
      
      logger.info('FileUpload', 'File upload successful', { 
        filename: result.filename, 
        id: result.id 
      });
      
      toast({
        title: "Успешно",
        description: `Файл ${result.filename} загружен`,
      });

      // Сброс формы
      setFile(null);
      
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
        } else {
          errorMessage = error.message;
        }
      }
      
      setUploadMessage(errorMessage);
      
      logger.error('FileUpload', 'File upload failed', error, { 
        filename: file.name, 
        size: file.size,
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

      <div className="space-y-4">
        {/* File Input */}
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

        {/* Upload Button */}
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
