# Instala Atlas – APP Señalización en este equipo: crea un acceso directo en el escritorio.
# El acceso directo abre la versión publicada en modo app: se actualiza sola y, después de abrirla
# una vez con internet, funciona sin conexión. Si el navegador no está, abre la copia local (no se actualiza).
# No necesita permisos de administrador.
$ErrorActionPreference = 'Stop'
$web = 'https://nyklaaz.github.io/atlas-app-senalizacion/'
$origen = Split-Path -Parent $MyInvocation.MyCommand.Path
$destino = Join-Path $env:LOCALAPPDATA 'Atlas-APP-Senalizacion'
New-Item -ItemType Directory -Force $destino | Out-Null
Copy-Item (Join-Path $origen 'index.html'), (Join-Path $origen 'icono.ico') $destino -Force
$html = Join-Path $destino 'index.html'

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
if ($nav) { $acceso.TargetPath = $nav; $acceso.Arguments = "--app=`"$web`"" } else { $acceso.TargetPath = $html }
$acceso.IconLocation = Join-Path $destino 'icono.ico'
$acceso.Description = 'Atlas – APP Señalización (señalización transitoria, Cap. 5 CONASET y MDC Vol. 6)'
$acceso.Save()
Write-Host ''
Write-Host 'Listo. En el escritorio quedó el acceso directo «Atlas - APP Señalización».'
if ($nav) { Write-Host 'Ábrelo una vez con internet; después funciona sin conexión y se actualiza solo.' }
else { Write-Host "No se encontró Chrome, Brave ni Edge: se usa la copia local en $destino (no se actualiza sola)." }
