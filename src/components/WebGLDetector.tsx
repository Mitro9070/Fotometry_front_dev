import { useEffect, useState } from 'react';
import { logger } from '@/lib/logger';

interface WebGLInfo {
  isSupported: boolean;
  vendor: string;
  renderer: string;
  version: string;
  maxTextureSize: number;
  maxViewportDims: number[];
  extensions: string[];
}

export function useWebGLSupport() {
  const [webglInfo, setWebglInfo] = useState<WebGLInfo | null>(null);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const checkWebGL = () => {
      try {
        const canvas = document.createElement('canvas');
        const gl = canvas.getContext('webgl') || canvas.getContext('experimental-webgl');
        
        if (!gl) {
          setWebglInfo({
            isSupported: false,
            vendor: 'Не поддерживается',
            renderer: 'Не поддерживается',
            version: 'Не поддерживается',
            maxTextureSize: 0,
            maxViewportDims: [0, 0],
            extensions: []
          });
          setIsLoading(false);
          return;
        }

        const debugInfo = gl.getExtension('WEBGL_debug_renderer_info');
        const vendor = debugInfo ? gl.getParameter(debugInfo.UNMASKED_VENDOR_WEBGL) : 'Неизвестно';
        const renderer = debugInfo ? gl.getParameter(debugInfo.UNMASKED_RENDERER_WEBGL) : 'Неизвестно';
        const version = gl.getParameter(gl.VERSION);
        const maxTextureSize = gl.getParameter(gl.MAX_TEXTURE_SIZE);
        const maxViewportDims = gl.getParameter(gl.MAX_VIEWPORT_DIMS);
        const extensions = gl.getSupportedExtensions() || [];

        setWebglInfo({
          isSupported: true,
          vendor,
          renderer,
          version,
          maxTextureSize,
          maxViewportDims,
          extensions
        });

        logger.info('WebGLDetector', 'WebGL info detected', {
          vendor,
          renderer,
          version,
          maxTextureSize,
          maxViewportDims,
          extensionsCount: extensions.length
        });

      } catch (error) {
        logger.error('WebGLDetector', 'Error checking WebGL support', error as Error);
        setWebglInfo({
          isSupported: false,
          vendor: 'Ошибка проверки',
          renderer: 'Ошибка проверки',
          version: 'Ошибка проверки',
          maxTextureSize: 0,
          maxViewportDims: [0, 0],
          extensions: []
        });
      } finally {
        setIsLoading(false);
      }
    };

    checkWebGL();
  }, []);

  return { webglInfo, isLoading };
}

export function WebGLDetector() {
  const { webglInfo, isLoading } = useWebGLSupport();

  if (isLoading) {
    return (
      <div className="text-center py-4">
        <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-primary mx-auto mb-2"></div>
        <div className="text-sm text-muted-foreground">Проверка поддержки WebGL...</div>
      </div>
    );
  }

  if (!webglInfo) {
    return (
      <div className="text-center py-4 text-red-500">
        <div className="text-sm">Не удалось проверить поддержку WebGL</div>
      </div>
    );
  }

  return (
    <div className="space-y-2 text-xs">
      <div className="flex items-center gap-2">
        <div className={`w-2 h-2 rounded-full ${webglInfo.isSupported ? 'bg-green-500' : 'bg-red-500'}`}></div>
        <span className="font-medium">
          WebGL: {webglInfo.isSupported ? 'Поддерживается' : 'Не поддерживается'}
        </span>
      </div>
      
      {webglInfo.isSupported && (
        <div className="space-y-1 text-muted-foreground">
          <div>Вендор: {webglInfo.vendor}</div>
          <div>Рендерер: {webglInfo.renderer}</div>
          <div>Версия: {webglInfo.version}</div>
          <div>Макс. текстура: {webglInfo.maxTextureSize}x{webglInfo.maxTextureSize}</div>
          <div>Расширения: {webglInfo.extensions.length}</div>
        </div>
      )}
    </div>
  );
}


