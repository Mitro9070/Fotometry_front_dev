# Безопасный запуск фронтенда (не убивает бэкенд!)

Write-Host "═══════════════════════════════════════" -ForegroundColor Cyan
Write-Host "🚀 БЕЗОПАСНЫЙ ЗАПУСК ФРОНТЕНДА" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# 1. Проверка что бэкенд работает
Write-Host "1️⃣ Проверка бэкенда..." -ForegroundColor Yellow
$backendPort = netstat -ano | Select-String ":5000" | Select-String "LISTENING"

if ($backendPort) {
    Write-Host "   ✅ Бэкенд работает на порту 5000" -ForegroundColor Green
    
    # Проверка API
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:5000/api/v1/satellites" -UseBasicParsing -TimeoutSec 3 -ErrorAction Stop
        Write-Host "   ✅ API бэкенда отвечает (статус: $($response.StatusCode))" -ForegroundColor Green
    } catch {
        Write-Host "   ⚠️ Бэкенд запущен, но API не отвечает" -ForegroundColor Yellow
        Write-Host "   Подождите несколько секунд..." -ForegroundColor Yellow
    }
} else {
    Write-Host "   ❌ БЭКЕНД НЕ ЗАПУЩЕН!" -ForegroundColor Red
    Write-Host ""
    Write-Host "   Сначала запустите бэкенд:" -ForegroundColor Yellow
    Write-Host "   cd C:\FotometryFactory\New-app\Back_29.08" -ForegroundColor White
    Write-Host "   npm run start:dev" -ForegroundColor White
    Write-Host ""
    Write-Host "   Нажмите Enter для выхода..." -ForegroundColor Gray
    Read-Host
    exit 1
}

Write-Host ""

# 2. Остановка ТОЛЬКО фронтенда (если запущен)
Write-Host "2️⃣ Проверка фронтенда на порту 3000..." -ForegroundColor Yellow

$frontendConnection = netstat -ano | Select-String ":3000" | Select-String "LISTENING" | Select-Object -First 1
if ($frontendConnection) {
    $pidString = ($frontendConnection.ToString() -split '\s+')[-1]
    $frontendPid = [int]$pidString
    
    Write-Host "   ⚠️ Фронтенд уже запущен (PID: $frontendPid)" -ForegroundColor Yellow
    Write-Host "   Останавливаю только фронтенд..." -ForegroundColor Yellow
    
    Stop-Process -Id $frontendPid -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    
    Write-Host "   ✅ Фронтенд остановлен" -ForegroundColor Green
} else {
    Write-Host "   ℹ️ Фронтенд не запущен" -ForegroundColor Gray
}

Write-Host ""

# 3. Запуск фронтенда
Write-Host "3️⃣ Запуск фронтенда..." -ForegroundColor Yellow
Write-Host ""

Set-Location $PSScriptRoot

# Запускаем npm run dev
npm run dev

# Эта строка выполнится только если пользователь остановит фронтенд (Ctrl+C)
Write-Host ""
Write-Host "═══════════════════════════════════════" -ForegroundColor Cyan
Write-Host "Фронтенд остановлен" -ForegroundColor Yellow
Write-Host "Бэкенд продолжает работать на порту 5000" -ForegroundColor Green
Write-Host "═══════════════════════════════════════" -ForegroundColor Cyan

