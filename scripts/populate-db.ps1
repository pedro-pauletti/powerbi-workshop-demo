<#
.SYNOPSIS
    Script auxiliar para (re)popular o banco de dados separadamente.

.DESCRIPTION
    Use este script se precisar recrear os dados sem refazer o deploy da infra.
    Usa Azure AD authentication (access token) — requer login via az cli.

.PARAMETER ServerFQDN
    FQDN do SQL Server (ex: pbiworkshop-sql-xxxx.database.windows.net)

.PARAMETER DatabaseName
    Nome do banco (default: db-it-monitoring)

.EXAMPLE
    .\populate-db.ps1 -ServerFQDN "meuserver.database.windows.net"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ServerFQDN,

    [Parameter()]
    [string]$DatabaseName = "db-it-monitoring"
)

$ErrorActionPreference = "Stop"

# Obter access token via Azure AD
Write-Host "Obtendo access token via Azure AD..." -ForegroundColor Cyan
$tokenResponse = az account get-access-token --resource https://database.windows.net/ --output json | ConvertFrom-Json
if (-not $tokenResponse -or -not $tokenResponse.accessToken) {
    Write-Host "ERRO: Não foi possível obter access token. Execute 'az login' primeiro." -ForegroundColor Red
    exit 1
}
$accessToken = $tokenResponse.accessToken
Write-Host "[OK] Token obtido com sucesso" -ForegroundColor Green

# Garantir módulo SqlServer
if (-not (Get-Module -ListAvailable -Name SqlServer)) {
    Write-Host "Instalando módulo SqlServer..." -ForegroundColor Yellow
    Install-Module -Name SqlServer -Force -AllowClobber -Scope CurrentUser
}
Import-Module SqlServer

$sqlPath = Join-Path $PSScriptRoot "..\sql"
$sqlPath = (Resolve-Path $sqlPath).Path

# Dropar tabelas existentes para recriação limpa
Write-Host "Limpando tabelas existentes..." -ForegroundColor Yellow
$dropSQL = @"
IF OBJECT_ID('Tickets', 'U') IS NOT NULL DROP TABLE Tickets;
IF OBJECT_ID('Incidents', 'U') IS NOT NULL DROP TABLE Incidents;
IF OBJECT_ID('Servers', 'U') IS NOT NULL DROP TABLE Servers;
IF OBJECT_ID('Teams', 'U') IS NOT NULL DROP TABLE Teams;
IF OBJECT_ID('Categories', 'U') IS NOT NULL DROP TABLE Categories;
IF OBJECT_ID('Locations', 'U') IS NOT NULL DROP TABLE Locations;
IF OBJECT_ID('Calendar', 'U') IS NOT NULL DROP TABLE Calendar;
"@
Invoke-Sqlcmd -ServerInstance $ServerFQDN -Database $DatabaseName `
    -AccessToken $accessToken `
    -Query $dropSQL -EncryptConnection -TrustServerCertificate

# Executar scripts em ordem
$sqlFiles = @("01-schema.sql", "02-sample-data.sql", "03-views.sql")

foreach ($file in $sqlFiles) {
    $filePath = Join-Path $sqlPath $file
    Write-Host "Executando: $file" -ForegroundColor Cyan
    Invoke-Sqlcmd -ServerInstance $ServerFQDN -Database $DatabaseName `
        -AccessToken $accessToken `
        -InputFile $filePath -EncryptConnection -TrustServerCertificate
    Write-Host "[OK] $file" -ForegroundColor Green
}

Write-Host "`nBanco populado com sucesso!" -ForegroundColor Green
