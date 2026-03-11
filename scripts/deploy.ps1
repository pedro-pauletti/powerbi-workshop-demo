<#
.SYNOPSIS
    Deploy completo da infraestrutura para o Power BI Workshop.

.DESCRIPTION
    Este script:
    1. Cria o Resource Group no Azure
    2. Faz deploy do Azure SQL Server + Database via Bicep (Azure AD-only auth)
    3. Popula o banco com schema e dados de exemplo (via access token)
    4. Exibe a connection string para usar no Power BI

.PARAMETER ResourceGroupName
    Nome do Resource Group (default: rg-powerbi-workshop)

.PARAMETER Location
    Região do Azure (default: eastus2)

.PARAMETER SkipDataPopulation
    Pular a população dos dados (apenas deploy da infra)

.EXAMPLE
    .\deploy.ps1 -ResourceGroupName "rg-powerbi-workshop" -Location "eastus2"
#>

[CmdletBinding()]
param(
    [Parameter()]
    [string]$ResourceGroupName = "rg-powerbi-workshop",

    [Parameter()]
    [string]$Location = "eastus2",

    [Parameter()]
    [switch]$SkipDataPopulation
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# =============================================================================
# Funções auxiliares
# =============================================================================

function Write-Step {
    param([string]$Message)
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host " $Message" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Yellow
}

# =============================================================================
# Validações
# =============================================================================

Write-Step "1/6 - Validando pré-requisitos"

# Verificar Azure CLI
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI não encontrado. Instale em: https://docs.microsoft.com/cli/azure/install-azure-cli"
}
Write-Success "Azure CLI encontrado"

# Verificar login
$account = az account show 2>$null | ConvertFrom-Json
if (-not $account) {
    Write-Info "Fazendo login no Azure..."
    az login
    $account = az account show | ConvertFrom-Json
}
Write-Success "Logado como: $($account.user.name) | Subscription: $($account.name)"

# Obter informações do usuário atual para Azure AD admin
Write-Info "Obtendo informações do Azure AD..."
$currentUser = az ad signed-in-user show 2>$null | ConvertFrom-Json
if (-not $currentUser) {
    throw "Não foi possível obter informações do usuário logado no Azure AD. Verifique permissões."
}
$aadAdminObjectId = $currentUser.id
$aadAdminName = $currentUser.displayName
if (-not $aadAdminName) { $aadAdminName = $currentUser.userPrincipalName }
Write-Success "Azure AD Admin: $aadAdminName ($aadAdminObjectId)"

# =============================================================================
# Obter IP do cliente
# =============================================================================

Write-Step "2/6 - Obtendo IP público"

try {
    $clientIP = (Invoke-RestMethod -Uri "https://api.ipify.org" -TimeoutSec 10).Trim()
    Write-Success "Seu IP público: $clientIP"
} catch {
    Write-Info "Não foi possível obter IP automaticamente. Firewall será configurado apenas para Azure IPs."
    $clientIP = ""
}

# =============================================================================
# Criar Resource Group
# =============================================================================

Write-Step "3/6 - Criando Resource Group"

$rgExists = az group exists --name $ResourceGroupName | ConvertFrom-Json
if ($rgExists) {
    Write-Info "Resource Group '$ResourceGroupName' já existe. Usando existente."
} else {
    az group create --name $ResourceGroupName --location $Location --tags project=powerbi-workshop environment=demo | Out-Null
    Write-Success "Resource Group '$ResourceGroupName' criado em '$Location'"
}

# =============================================================================
# Deploy Bicep
# =============================================================================

Write-Step "4/6 - Fazendo deploy da infraestrutura (Bicep)"

$infraPath = Join-Path $PSScriptRoot "..\infra\main.bicep"
$infraPath = (Resolve-Path $infraPath).Path

Write-Info "Deploying: $infraPath"
Write-Info "Usando Azure AD-only authentication (requerido pela policy)"

$deployResult = az deployment group create `
    --resource-group $ResourceGroupName `
    --template-file $infraPath `
    --parameters aadAdminObjectId=$aadAdminObjectId `
                 aadAdminName="$aadAdminName" `
                 clientIP=$clientIP `
    --query "properties.outputs" `
    --output json | ConvertFrom-Json

if (-not $deployResult) {
    throw "Deploy falhou. Verifique os erros acima."
}

$sqlServerFQDN = $deployResult.sqlServerFQDN.value
$databaseName = $deployResult.databaseName.value
$sqlServerName = $deployResult.sqlServerName.value

Write-Success "SQL Server: $sqlServerFQDN"
Write-Success "Database: $databaseName"

# =============================================================================
# Popular banco de dados
# =============================================================================

if (-not $SkipDataPopulation) {
    Write-Step "5/6 - Populando banco de dados"

    # Obter access token para Azure SQL via Azure CLI
    Write-Info "Obtendo access token para Azure SQL..."
    $tokenResponse = az account get-access-token --resource https://database.windows.net/ --query accessToken --output tsv
    if (-not $tokenResponse) {
        throw "Não foi possível obter access token para Azure SQL."
    }
    Write-Success "Access token obtido"

    $sqlPath = Join-Path $PSScriptRoot "..\sql"
    $sqlPath = (Resolve-Path $sqlPath).Path

    $sqlFiles = @(
        "01-schema.sql",
        "02-sample-data.sql",
        "03-views.sql"
    )

    # Garantir módulo SqlServer
    if (-not (Get-Module -ListAvailable -Name SqlServer)) {
        Write-Info "Instalando módulo SqlServer para PowerShell..."
        Install-Module -Name SqlServer -Force -AllowClobber -Scope CurrentUser
    }
    Import-Module SqlServer

    foreach ($file in $sqlFiles) {
        $filePath = Join-Path $sqlPath $file
        Write-Info "Executando: $file"

        try {
            Invoke-Sqlcmd -ServerInstance $sqlServerFQDN -Database $databaseName `
                -AccessToken $tokenResponse `
                -InputFile $filePath `
                -ConnectionTimeout 60 `
                -QueryTimeout 300
            Write-Success "$file executado com sucesso"
        } catch {
            Write-Warning "Erro ao executar ${file}: $_"
            Write-Warning "Você pode executar manualmente via Azure Data Studio com Azure AD auth:"
            Write-Warning "  Server: $sqlServerFQDN"
            Write-Warning "  Database: $databaseName"
            Write-Warning "  Authentication: Azure Active Directory"
        }
    }
} else {
    Write-Info "População de dados ignorada (flag -SkipDataPopulation)"
}

# =============================================================================
# Resumo final
# =============================================================================

Write-Step "6/6 - Deploy concluído!"

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║              POWER BI WORKSHOP - DEPLOY COMPLETO            ║" -ForegroundColor Green
Write-Host "╠══════════════════════════════════════════════════════════════╣" -ForegroundColor Green
Write-Host "║                                                              ║" -ForegroundColor Green
Write-Host "║  SQL Server:   $sqlServerFQDN" -ForegroundColor Green
Write-Host "║  Database:     $databaseName" -ForegroundColor Green
Write-Host "║  Auth:         Azure AD (sua conta logada)                   ║" -ForegroundColor Green
Write-Host "║  AD Admin:     $aadAdminName" -ForegroundColor Green
Write-Host "║  Client IP:    $clientIP" -ForegroundColor Green
Write-Host "║                                                              ║" -ForegroundColor Green
Write-Host "╠══════════════════════════════════════════════════════════════╣" -ForegroundColor Green
Write-Host "║  PARA CONECTAR NO POWER BI DESKTOP:                         ║" -ForegroundColor Green
Write-Host "║                                                              ║" -ForegroundColor Green
Write-Host "║  1. Get Data → SQL Server                                    ║" -ForegroundColor Green
Write-Host "║  2. Server: $sqlServerFQDN" -ForegroundColor Green
Write-Host "║  3. Database: $databaseName" -ForegroundColor Green
Write-Host "║  4. Data Connectivity: Import                                ║" -ForegroundColor Green
Write-Host "║  5. Auth: Microsoft Account (sua conta Azure AD)             ║" -ForegroundColor Green
Write-Host "║                                                              ║" -ForegroundColor Green
Write-Host "╠══════════════════════════════════════════════════════════════╣" -ForegroundColor Green
Write-Host "║  PARA DESTRUIR OS RECURSOS APÓS A DEMO:                     ║" -ForegroundColor Green
Write-Host "║  az group delete -n $ResourceGroupName --yes                 ║" -ForegroundColor Green
Write-Host "║                                                              ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

# Salvar informações em arquivo
$infoFile = Join-Path $PSScriptRoot "..\connection-info.txt"
@"
===================================
POWER BI WORKSHOP - CONNECTION INFO
===================================
Created: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

SQL Server:     $sqlServerFQDN
Database:       $databaseName
Authentication: Azure AD (Azure Active Directory)
AD Admin:       $aadAdminName
Client IP:      $clientIP
Resource Group: $ResourceGroupName

--- COMO CONECTAR NO POWER BI DESKTOP ---

1. Get Data → SQL Server
2. Server: $sqlServerFQDN
3. Database: $databaseName
4. Data Connectivity mode: Import
5. Na tela de autenticação: selecione "Microsoft Account" e faça login com sua conta Azure AD

--- TABELAS DISPONÍVEIS ---

  - Incidents (incidentes de TI)
  - Servers (servidores monitorados)
  - Tickets (tickets de suporte)
  - Categories (categorias de incidente)
  - Locations (localizações dos datacenters)
  - Teams (equipes de TI)
  - Calendar (tabela de datas)

--- VIEWS DISPONÍVEIS ---

  - vw_IncidentDetails (incidentes desnormalizados)
  - vw_TicketPerformance (performance de tickets/SLA)
  - vw_ServerHealth (saúde dos servidores)
  - vw_KPISummary (resumo de KPIs)

--- PARA DESTRUIR RECURSOS ---

az group delete -n $ResourceGroupName --yes
"@ | Set-Content -Path $infoFile -Encoding UTF8

Write-Info "Informações de conexão salvas em: $infoFile"
