using '../main.bicep'

param prefix = 'pbiworkshop'
param location = 'eastus2'
param aadAdminObjectId = readEnvironmentVariable('AAD_ADMIN_OBJECT_ID', '')
param aadAdminName = readEnvironmentVariable('AAD_ADMIN_NAME', '')
param allowAzureIPs = true
param clientIP = readEnvironmentVariable('CLIENT_IP', '')
param tags = {
  project: 'powerbi-workshop'
  environment: 'demo'
  purpose: 'IT-Infrastructure-Monitoring'
}
