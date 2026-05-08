# instalar-archivos.ps1
# Instala los archivos descargados desde Claude en las rutas correctas del proyecto.
# Ejecutar desde la raíz del proyecto:
#   .\instalar-archivos.ps1
#
# Requiere: tener los archivos descargados en la carpeta $ArchivosDescargados
# Ajusta $ProyectoRaiz y $ArchivosDescargados si es necesario.

param(
    [string]$ProyectoRaiz = $PSScriptRoot,
    [string]$ArchivosDescargados = "$PSScriptRoot\descargas-claude"
)

$ErrorActionPreference = "Stop"

# ── Colores para output ───────────────────────────────────────────────────────
function Ok($msg)   { Write-Host "  [OK] $msg" -ForegroundColor Green }
function Info($msg) { Write-Host "  [..] $msg" -ForegroundColor Cyan }
function Err($msg)  { Write-Host "  [!!] $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "Mindsolut — Instalador de archivos generados por Claude" -ForegroundColor Blue
Write-Host "Proyecto : $ProyectoRaiz"
Write-Host "Fuente   : $ArchivosDescargados"
Write-Host ""

if (-not (Test-Path $ArchivosDescargados)) {
    Err "No se encontró la carpeta de descargas: $ArchivosDescargados"
    Err "Crea la carpeta y coloca ahí los archivos descargados desde Claude."
    exit 1
}

# ── Mapa de archivos: nombre_descargado → ruta_destino_relativa ───────────────
# Formato: @{ "nombre-del-archivo-descargado.ext" = "ruta\relativa\en\proyecto\archivo.ext" }
#
# SESION ACTUAL — tablas SEO como fuente de navegación
$Archivos = @{
    "queries.ts"       = "lib\taxonomy\queries.ts"
    # Las tres páginas se llaman igual (page.tsx) — guardarlas con nombres distintos
    # en la carpeta de descargas y mapearlas aquí:
    "page-grado.tsx"   = "app\[locale]\primaria\[grado]\page.tsx"
    "page-tema.tsx"    = "app\[locale]\primaria\[grado]\[tema]\page.tsx"
    "page-subtema.tsx" = "app\[locale]\primaria\[grado]\[tema]\[subtema]\page.tsx"
}

$ok = 0
$errores = 0

foreach ($entrada in $Archivos.GetEnumerator()) {
    $origen  = Join-Path $ArchivosDescargados $entrada.Key
    $destino = Join-Path $ProyectoRaiz $entrada.Value

    if (-not (Test-Path $origen)) {
        Err "Archivo no encontrado en descargas: $($entrada.Key)"
        $errores++
        continue
    }

    # Crear carpeta destino si no existe
    $carpetaDestino = Split-Path $destino -Parent
    if (-not (Test-Path $carpetaDestino)) {
        Info "Creando carpeta: $carpetaDestino"
        New-Item -ItemType Directory -Path $carpetaDestino -Force | Out-Null
    }

    # Copiar con backup del archivo anterior si existe
    if (Test-Path $destino) {
        $backup = "$destino.bak"
        Copy-Item $destino $backup -Force
        Info "Backup creado: $($entrada.Value).bak"
    }

    Copy-Item $origen $destino -Force
    Ok $entrada.Value
    $ok++
}

Write-Host ""
Write-Host "Resultado: $ok instalados" -ForegroundColor Green
if ($errores -gt 0) {
    Write-Host "           $errores con error" -ForegroundColor Red
    Write-Host ""
    Write-Host "Coloca los archivos faltantes en: $ArchivosDescargados" -ForegroundColor Yellow
}
Write-Host ""
