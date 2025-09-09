import { useState, useEffect } from 'react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Switch } from '@/components/ui/switch';
import { Label } from '@/components/ui/label';
import { logger } from '@/lib/logger';

interface EnvironmentSwitcherProps {
  onEnvironmentChange?: (environment: 'local' | 'server') => void;
}

export function EnvironmentSwitcher({ onEnvironmentChange }: EnvironmentSwitcherProps) {
  const [currentEnv, setCurrentEnv] = useState<'local' | 'server'>('server');
  const [isVisible, setIsVisible] = useState(false);

  useEffect(() => {
    // Определяем текущее окружение из переменных окружения
    const env = import.meta.env.VITE_API_ENVIRONMENT;
    const environment = env === 'local' ? 'local' : 'server';
    setCurrentEnv(environment);
  }, []);

  const handleEnvironmentChange = (newEnv: 'local' | 'server') => {
    setCurrentEnv(newEnv);
    
    // Обновляем переменную окружения (только для текущей сессии)
    import.meta.env.VITE_API_ENVIRONMENT = newEnv;
    
    logger.info('EnvironmentSwitcher', 'Environment changed', {
      from: currentEnv,
      to: newEnv,
      apiUrl: newEnv === 'local' ? 'http://localhost:5000/api/v1' : 'http://45.12.73.86:5002/api/v1'
    });

    // Уведомляем родительский компонент
    onEnvironmentChange?.(newEnv);

    // Показываем уведомление о необходимости перезагрузки
    alert(`Окружение изменено на ${newEnv === 'local' ? 'локальное' : 'серверное'}. Для применения изменений перезагрузите страницу.`);
  };

  const getEnvironmentInfo = (env: 'local' | 'server') => {
    switch (env) {
      case 'local':
        return {
          name: 'Локальное',
          description: 'localhost:5000',
          color: 'bg-blue-500',
          badge: 'Локально'
        };
      case 'server':
        return {
          name: 'Серверное',
          description: '45.12.73.86:5002',
          color: 'bg-green-500',
          badge: 'Сервер'
        };
    }
  };

  const currentInfo = getEnvironmentInfo(currentEnv);

  return (
    <div className="fixed top-4 right-4 z-50">
      <Button
        variant="outline"
        size="sm"
        onClick={() => setIsVisible(!isVisible)}
        className="mb-2"
      >
        🌐 {currentInfo.badge}
      </Button>

      {isVisible && (
        <Card className="w-80">
          <CardHeader className="pb-3">
            <CardTitle className="text-sm">Переключение окружения</CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <div className="space-y-3">
              {/* Локальное окружение */}
              <div className="flex items-center justify-between p-3 border rounded-lg">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <div className={`w-3 h-3 rounded-full ${getEnvironmentInfo('local').color}`} />
                    <span className="font-medium text-sm">Локальное</span>
                    {currentEnv === 'local' && <Badge variant="secondary" className="text-xs">Активно</Badge>}
                  </div>
                  <p className="text-xs text-muted-foreground">localhost:5000</p>
                </div>
                <Switch
                  checked={currentEnv === 'local'}
                  onCheckedChange={(checked) => {
                    if (checked) {
                      handleEnvironmentChange('local');
                    }
                  }}
                />
              </div>

              {/* Серверное окружение */}
              <div className="flex items-center justify-between p-3 border rounded-lg">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <div className={`w-3 h-3 rounded-full ${getEnvironmentInfo('server').color}`} />
                    <span className="font-medium text-sm">Серверное</span>
                    {currentEnv === 'server' && <Badge variant="secondary" className="text-xs">Активно</Badge>}
                  </div>
                  <p className="text-xs text-muted-foreground">45.12.73.86:5002</p>
                </div>
                <Switch
                  checked={currentEnv === 'server'}
                  onCheckedChange={(checked) => {
                    if (checked) {
                      handleEnvironmentChange('server');
                    }
                  }}
                />
              </div>
            </div>

            <div className="pt-2 border-t">
              <p className="text-xs text-muted-foreground">
                Текущее API: <code className="bg-muted px-1 rounded">{currentInfo.description}</code>
              </p>
              <p className="text-xs text-muted-foreground mt-1">
                Для применения изменений перезагрузите страницу
              </p>
            </div>
          </CardContent>
        </Card>
      )}
    </div>
  );
}

