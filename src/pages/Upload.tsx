import { FileUpload } from "@/components/FileUpload";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Upload as UploadIcon, FileText, Database } from "lucide-react";

const Upload = () => {
  return (
    <div className="min-h-screen bg-cosmic">
      {/* Header */}
      <header className="border-b border-border bg-card/50 backdrop-blur-sm">
        <div className="container mx-auto px-6 py-4">
          <div className="flex items-center gap-3">
            <UploadIcon className="h-8 w-8 text-primary" />
            <div>
              <h1 className="text-2xl font-bold text-foreground">
                Загрузка файлов наблюдений
              </h1>
              <p className="text-muted-foreground">
                Загрузите файлы с данными фотометрических наблюдений
              </p>
            </div>
          </div>
        </div>
      </header>

      <div className="container mx-auto px-6 py-6">
        <div className="max-w-2xl mx-auto space-y-6">
          {/* Upload Component */}
          <FileUpload />

          {/* Instructions */}
          <Card className="p-6">
            <div className="flex items-center gap-2 mb-4">
              <FileText className="h-5 w-5 text-primary" />
              <h3 className="font-semibold">Инструкции по загрузке</h3>
            </div>
            
            <div className="space-y-4 text-sm text-muted-foreground">
              <div>
                <h4 className="font-medium text-foreground mb-2">Поддерживаемые форматы:</h4>
                <ul className="space-y-1 ml-4">
                  <li>• Файлы наблюдений (.E)</li>
                  <li>• Стандартный формат фотометрических данных</li>
                </ul>
              </div>
              
              <div>
                <h4 className="font-medium text-foreground mb-2">Требования к файлу:</h4>
                <ul className="space-y-1 ml-4">
                  <li>• Файл должен содержать данные наблюдений в формате .E</li>
                  <li>• Максимальный размер файла: 50 МБ</li>
                  <li>• Кодировка: UTF-8 или Windows-1251</li>
                </ul>
              </div>
              
              <div>
                <h4 className="font-medium text-foreground mb-2">Обработка файла:</h4>
                <ul className="space-y-1 ml-4">
                  <li>• Файл будет автоматически проанализирован</li>
                  <li>• Данные будут извлечены и сохранены в базе</li>
                  <li>• Наблюдения станут доступны для анализа</li>
                </ul>
              </div>
            </div>
          </Card>

          {/* Recent Uploads */}
          <Card className="p-6">
            <div className="flex items-center gap-2 mb-4">
              <Database className="h-5 w-5 text-primary" />
              <h3 className="font-semibold">Недавние загрузки</h3>
            </div>
            
            <div className="text-center text-muted-foreground py-8">
              <Database className="h-12 w-12 mx-auto mb-4 opacity-50" />
              <p>История загрузок будет отображаться здесь</p>
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
};

export default Upload;
