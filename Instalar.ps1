# Instala Atlas – APP Señalización en este equipo:
# copia la app a la carpeta del usuario y crea un acceso directo en el escritorio.
# No necesita permisos de administrador ni internet.
$ErrorActionPreference = 'Stop'
$origen = Split-Path -Parent $MyInvocation.MyCommand.Path
$destino = Join-Path $env:LOCALAPPDATA 'Atlas-APP-Senalizacion'
New-Item -ItemType Directory -Force $destino | Out-Null
Copy-Item (Join-Path $origen 'index.html'), (Join-Path $origen 'icono.ico') $destino -Force
$html = Join-Path $destino 'index.html'
$url = 'file:///' + ($html -replace '\\', '/')

# Navegador para abrirla como app (sin barras): Chrome, Brave o Edge, el primero que exista
$navegadores = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
  "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe",
  "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$nav = $navegadores | Where-Object { Test-Path $_ } | Select-Object -First 1

$escritorio = [Environment]::GetFolderPath('Desktop')
$lnk = Join-Path $escritorio 'Atlas - APP Señalización.lnk'
$acceso = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
if ($nav) { $acceso.TargetPath = $nav; $acceso.Arguments = "--app=`"$url`"" } else { $acceso.TargetPath = $html }
$acceso.IconLocation = Join-Path $destino 'icono.ico'
$acceso.Description = 'Atlas – APP Señalización (señalización transitoria, MDC Cap. 5)'
$acceso.Save()
Write-Host ''
Write-Host 'Listo. En el escritorio quedó el acceso directo «Atlas - APP Señalización».'
Write-Host "La app quedó en $destino"
