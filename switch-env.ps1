# ===========================================
# SWITCH DE AMBIENTES PARA DOCKER COMPOSE
# ===========================================
# Uso: .\switch-env.ps1 [dev|prod|local]
# Ejemplo: .\switch-env.ps1 dev

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "prod", "local")]
    [string]$Environment
)

$ErrorActionPreference = "Stop"

# Colores para output
function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

# Validar que estamos en el directorio correcto
if (-not (Test-Path "docker-compose.yml")) {
    Write-ColorOutput "❌ ERROR: No se encontró docker-compose.yml en el directorio actual" "Red"
    Write-ColorOutput "   Ejecuta este script desde la raíz del proyecto" "Yellow"
    exit 1
}

# Mapeo de archivos fuente
$sourceFile = switch ($Environment) {
    "dev"   { ".env.dev" }
    "prod"  { ".env.prod" }
    "local" { ".env.template" }
}

# Validar que existe el archivo fuente
if (-not (Test-Path $sourceFile)) {
    Write-ColorOutput "❌ ERROR: No se encontró el archivo $sourceFile" "Red"
    Write-ColorOutput "   Crea el archivo antes de continuar" "Yellow"
    exit 1
}

# Backup del .env actual si existe
if (Test-Path ".env") {
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupFile = ".env.backup.$timestamp"
    Copy-Item ".env" $backupFile
    Write-ColorOutput "📦 Backup creado: $backupFile" "Cyan"
}

# Copiar el archivo de ambiente
try {
    Copy-Item $sourceFile ".env" -Force
    Write-ColorOutput "✅ Ambiente cambiado a: $Environment" "Green"
    Write-ColorOutput "📄 Variables cargadas desde: $sourceFile" "Green"

    # Mostrar información del ambiente
    Write-ColorOutput "`n📋 CONFIGURACIÓN ACTIVA:" "Magenta"
    Get-Content ".env" | Select-String -Pattern "^ENV_NAME=|^WP_HOME=|^WP_DEBUG=" | ForEach-Object {
        Write-ColorOutput "   $_" "White"
    }

    # Instrucciones siguientes
    Write-ColorOutput "`n🚀 PRÓXIMOS PASOS:" "Yellow"
    Write-ColorOutput "   1. Verifica las variables en .env" "White"
    Write-ColorOutput "   2. Ejecuta: docker-compose down" "White"
    Write-ColorOutput "   3. Ejecuta: docker-compose up -d" "White"

    if ($Environment -ne "local") {
        Write-ColorOutput "`n⚠️  RECUERDA:" "Yellow"
        Write-ColorOutput "   - Configura estas mismas variables en Dokploy" "White"
        Write-ColorOutput "   - No versiones archivos .env.* en Git" "White"
    }

} catch {
    Write-ColorOutput "❌ ERROR al copiar archivo: $_" "Red"
    exit 1
}
