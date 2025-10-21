import { Moon, Sun } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { useTheme } from '@/contexts/ThemeContext';
import { logger } from '@/lib/logger';

export function ThemeToggle() {
  const { theme, toggleTheme } = useTheme();

  const handleToggle = () => {
    toggleTheme();
    logger.userAction('ThemeToggle', 'Theme changed', { newTheme: theme === 'light' ? 'dark' : 'light' });
  };

  return (
    <Button
      variant="ghost"
      size="icon"
      onClick={handleToggle}
      className="relative"
      title={theme === 'light' ? 'Переключить на ночную тему' : 'Переключить на дневную тему'}
    >
      {theme === 'light' ? (
        <Sun className="h-5 w-5 text-amber-500 transition-all" />
      ) : (
        <Moon className="h-5 w-5 text-blue-400 transition-all" />
      )}
      <span className="sr-only">Переключить тему</span>
    </Button>
  );
}

