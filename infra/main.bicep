// =============================================================================
// Power BI Workshop - Infraestrutura Principal
// Monitoramento de Infraestrutura de TI
// =============================================================================

targetScope = 'resourceGroup'

// -----------------------------------------------------------------------------
// Parâmetros
// -----------------------------------------------------------------------------

@description('Prefixo para nomes dos recursos')
param prefix string = 'pbiworkshop'

@description('Localização dos recursos')
param location string = resourceGroup().location

@description('Object ID do Azure AD admin')
param aadAdminObjectId string

@description('Nome de exibição do Azure AD admin')
param aadAdminName string

@description('Habilitar acesso de IPs do Azure aos recursos SQL')
param allowAzureIPs bool = true

@description('IP do cliente para liberar no firewall (seu IP)')
param clientIP string = ''

@description('Tags aplicadas a todos os recursos')
param tags object = {
  project: 'powerbi-workshop'
  environment: 'demo'
  purpose: 'IT-Infrastructure-Monitoring'
}

// -----------------------------------------------------------------------------
// Módulos
// -----------------------------------------------------------------------------

module sqlServer 'modules/sql-server.bicep' = {
  name: 'deploy-sql-server'
  params: {
    prefix: prefix
    location: location
    aadAdminObjectId: aadAdminObjectId
    aadAdminName: aadAdminName
    allowAzureIPs: allowAzureIPs
    clientIP: clientIP
    tags: tags
  }
}

// -----------------------------------------------------------------------------
// Outputs
// -----------------------------------------------------------------------------

@description('Nome do SQL Server')
output sqlServerName string = sqlServer.outputs.serverName

@description('FQDN do SQL Server para conexão')
output sqlServerFQDN string = sqlServer.outputs.serverFQDN

@description('Nome do banco de dados')
output databaseName string = sqlServer.outputs.databaseName

@description('String de conexão (sem senha)')
output connectionString string = sqlServer.outputs.connectionString
