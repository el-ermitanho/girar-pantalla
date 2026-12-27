# Crea un acceso directo en la carpeta "Inicio" de Windows para que GirarPantalla
# arranque solo al iniciar sesión, y lo abre de una vez.
# Para quitarlo: ejecuta Desinstalar.ps1.

$ErrorActionPreference = "Stop"

# Compila GirarPantalla.exe, para que Windows muestre su nombre y su ícono en
# "Aplicaciones de arranque" (con powershell.exe directo aparecería "Windows PowerShell").
$exe = Join-Path $PSScriptRoot "GirarPantalla.exe"
$icono = Join-Path $PSScriptRoot "assets\girar-pantalla.ico"
$csc = Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) "csc.exe"
& $csc /nologo /target:winexe "/out:$exe" "/win32icon:$icono" /reference:System.Windows.Forms.dll (Join-Path $PSScriptRoot "Lanzador.cs")
if ($LASTEXITCODE -ne 0) { throw "No se pudo compilar GirarPantalla.exe." }

$inicio = [Environment]::GetFolderPath("Startup")
$acceso = Join-Path $inicio "GirarPantalla.lnk"

$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut($acceso)
$lnk.TargetPath = $exe
$lnk.Arguments = ""
$lnk.WorkingDirectory = $PSScriptRoot
$lnk.WindowStyle = 1
$lnk.Description = "Girar la pantalla con Ctrl+Alt+Win + flechas"
$lnk.IconLocation = $icono
$lnk.Save()

Write-Host "Acceso directo creado en: $acceso"
Write-Host "GirarPantalla arrancará solo cada vez que inicies sesión."

$abierto = $null
if ([Threading.Mutex]::TryOpenExisting("GirarPantalla_dseu1", [ref]$abierto)) {
    $abierto.Dispose()
    Write-Host "Ya estaba abierto: busca el ícono junto al reloj (puede estar en la flecha ^)."
} else {
    Start-Process -FilePath $exe
    Write-Host "Abierto ahora: busca el ícono junto al reloj (puede estar en la flecha ^)."
}
