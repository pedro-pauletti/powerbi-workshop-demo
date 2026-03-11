// =============================================================================
// Módulo: Azure SQL Server + Database
// Azure AD-only authentication (required by MCAPS policy)
// =============================================================================

@description('Prefixo para nomes dos recursos')
param prefix string

@description('Localização dos recursos')
param location string

@description('Object ID do Azure AD admin (usuário ou grupo)')
param aadAdminObjectId string

@description('Nome de exibição do Azure AD admin')
param aadAdminName string

@description('Habilitar acesso de IPs do Azure')
param allowAzureIPs bool = true

@description('IP do cliente para liberar no firewall')
param clientIP string = ''

@description('Tags dos recursos')
param tags object

// -----------------------------------------------------------------------------
// Variáveis
// -----------------------------------------------------------------------------

var serverName = '${prefix}-sql-${uniqueString(resourceGroup().id)}'
var databaseName = 'db-it-monitoring'

// -----------------------------------------------------------------------------
// SQL Server (logical server) - Azure AD-only auth
// -----------------------------------------------------------------------------

resource sqlServer 'Microsoft.Sql/servers@2023-08-01-preview' = {
  name: serverName
  location: location
  tags: tags
  properties: {
    version: '12.0'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    administrators: {
      administratorType: 'ActiveDirectory'
      principalType: 'User'
      login: aadAdminName
      sid: aadAdminObjectId
      tenantId: tenant().tenantId
      azureADOnlyAuthentication: true
    }
  }
}

// -----------------------------------------------------------------------------
// Firewall: Permitir serviços do Azure
// -----------------------------------------------------------------------------

resource firewallAzure 'Microsoft.Sql/servers/firewallRules@2023-08-01-preview' = if (allowAzureIPs) {
  parent: sqlServer
  name: 'AllowAllAzureIPs'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// -----------------------------------------------------------------------------
// Firewall: Permitir IP do cliente (para demo)
// -----------------------------------------------------------------------------

resource firewallClient 'Microsoft.Sql/servers/firewallRules@2023-08-01-preview' = if (clientIP != '') {
  parent: sqlServer
  name: 'AllowClientIP'
  properties: {
    startIpAddress: clientIP
    endIpAddress: clientIP
  }
}

// -----------------------------------------------------------------------------
// SQL Database (Basic tier - baixo custo para demo)
// -----------------------------------------------------------------------------

resource database 'Microsoft.Sql/servers/databases@2023-08-01-preview' = {
  parent: sqlServer
  name: databaseName
  location: location
  tags: tags
  sku: {
    name: 'Basic'
    tier: 'Basic'
    capacity: 5
  }
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    maxSizeBytes: 2147483648 // 2 GB
    zoneRedundant: false
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
  }
}

// -----------------------------------------------------------------------------
// Outputs
// -----------------------------------------------------------------------------

@description('Nome do SQL Server')
output serverName string = sqlServer.name

@description('FQDN do SQL Server')
output serverFQDN string = sqlServer.properties.fullyQualifiedDomainName

@description('Nome do banco de dados')
output databaseName string = database.name

@description('String de conexão (Azure AD auth)')
output connectionString string = 'Server=tcp:${sqlServer.properties.fullyQualifiedDomainName},1433;Initial Catalog=${databaseName};Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;Authentication=Active Directory Default;'
