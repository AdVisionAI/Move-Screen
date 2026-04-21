<#
.SYNOPSIS
Script de Prueba de Concepto para el Proyecto Screen Rescue (Fase 1).
Automatiza el flujo técnico para recuperar el control de dispositivos con pantalla rota mediante AOA y TCP/IP.
#>

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   Screen Rescue - Flujo Técnico Automatizado     " -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Detección Inicial
Write-Host "[1/7] Detectando dispositivo conectado por USB..." -ForegroundColor Yellow
$adbDevices = adb devices 2>&1
$deviceLines = $adbDevices | Where-Object { $_ -match "\bdevice\b" }

if (-not $deviceLines) {
    Write-Host "❌ Error: No se detectó ningún dispositivo." -ForegroundColor Red
    Write-Host "Asegúrate de que esté conectado por USB y con Depuración USB activa." -ForegroundColor Red
    exit 1
}
Write-Host "✅ Dispositivo detectado exitosamente." -ForegroundColor Green
Write-Host ""

# 2. Extracción de IP
Write-Host "[2/7] Extrayendo IP local silenciosamente..." -ForegroundColor Yellow
$ipRoute = adb shell ip route 2>&1

if (-not $ipRoute) {
    Write-Host "❌ Error: No se pudo obtener la ruta IP. ¿Está el dispositivo conectado a WiFi?" -ForegroundColor Red
    exit 1
}

$deviceIp = $null
if ($ipRoute -match "src (\d+\.\d+\.\d+\.\d+)") {
    $deviceIp = $matches[1]
}

if (-not $deviceIp) {
    Write-Host "❌ Error: No se encontró una IP válida en la salida del comando." -ForegroundColor Red
    Write-Host "Verifica la conexión WiFi del dispositivo." -ForegroundColor Red
    exit 1
}
Write-Host "✅ IP extraída: $deviceIp" -ForegroundColor Green
Write-Host ""

# 3. Cambio de Modo
Write-Host "[3/7] Cambiando daemon ADB al modo TCP/IP (puerto 5555)..." -ForegroundColor Yellow
$tcpipResult = adb tcpip 5555 2>&1
Write-Host "✅ Modo inalámbrico activado." -ForegroundColor Green
Start-Sleep -Seconds 2

# 4. Liberación de Interfaz
Write-Host "`n[4/7] Cerrando servidor ADB local para liberar exclusividad del puerto USB..." -ForegroundColor Yellow
adb kill-server | Out-Null
Write-Host "✅ Servidor ADB detenido." -ForegroundColor Green
Start-Sleep -Seconds 2

# 5. Apropiación de Hardware
Write-Host "`n[5/7] Lanzando inyector por protocolo AOA (scrcpy --otg) en segundo plano..." -ForegroundColor Yellow
$aoaProcess = Start-Process -FilePath "scrcpy" -ArgumentList "--otg" -PassThru -WindowStyle Hidden
Write-Host "✅ Inyector AOA lanzado." -ForegroundColor Green
Start-Sleep -Seconds 3

# 6. Reconexión de Video
Write-Host "`n[6/7] Reconectando ADB vía red local..." -ForegroundColor Yellow
$connectResult = adb connect "$($deviceIp):5555" 2>&1
if ($connectResult -match "cannot connect" -or $connectResult -match "failed to connect") {
    Write-Host "❌ Error: No se pudo conectar a la IP $($deviceIp):5555." -ForegroundColor Red
    Write-Host "Verifica que la PC y el celular estén en la misma red WiFi." -ForegroundColor Red
    if ($aoaProcess) { Stop-Process -Id $aoaProcess.Id -Force }
    exit 1
}
Write-Host "✅ Conectado exitosamente a $deviceIp." -ForegroundColor Green
Write-Host ""

# 7. Proyección Final
Write-Host "[7/7] Lanzando proyección de video integrada para interactuar en tiempo real..." -ForegroundColor Yellow
Write-Host "⚠️  Se abrirá scrcpy. Cierra la ventana de scrcpy o presiona Ctrl+C aquí para finalizar." -ForegroundColor Yellow

try {
    # Bloquea la ejecución hasta que se cierre la ventana de scrcpy
    $scrcpyVideo = Start-Process -FilePath "scrcpy" -ArgumentList "-s $($deviceIp):5555" -PassThru -Wait
}
finally {
    Write-Host "`nLimpiando procesos y desconectando ADB..." -ForegroundColor Yellow
    if ($aoaProcess) { Stop-Process -Id $aoaProcess.Id -Force -ErrorAction SilentlyContinue }
    adb disconnect | Out-Null
    Write-Host "=== Flujo Finalizado ===" -ForegroundColor Cyan
}