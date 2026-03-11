# Power BI Workshop — Monitoramento de Infraestrutura de TI

Tutorial completo para montar um dashboard de Power BI conectado a um banco de dados real na Azure, usando dados fictícios (mas realistas) de monitoramento de TI: incidentes, servidores, tickets de suporte, SLA e utilização de recursos.

Ao final, você terá um dashboard interativo com Copilot habilitado — do deploy da infra até a publicação no Power BI Service.

---

## O que você vai aprender

- Provisionar infraestrutura Azure com Bicep (IaC)
- Conectar o Power BI a um Azure SQL Database via Azure AD
- Modelar dados em Star Schema (tabelas fato e dimensão)
- Criar medidas com DAX — manualmente e com Copilot
- Construir visualizações interativas com boas práticas de design
- Usar o Copilot do Power BI para perguntas em linguagem natural
- Publicar e compartilhar no Power BI Service

---

## Estrutura do repositório

```
powerbi-workshop-infra/
├── infra/                          # Infraestrutura como Código (Bicep)
│   ├── main.bicep                  #   Orquestrador principal
│   ├── modules/
│   │   └── sql-server.bicep        #   Módulo: SQL Server + Database
│   └── parameters/
│       └── dev.bicepparam          #   Parâmetros para ambiente de demo
├── sql/                            # Scripts SQL
│   ├── 01-schema.sql               #   Criação das 7 tabelas
│   ├── 02-sample-data.sql          #   Dados de exemplo realistas
│   └── 03-views.sql                #   4 views auxiliares para Power BI
├── scripts/                        # Automação PowerShell
│   ├── deploy.ps1                  #   Deploy completo (infra + dados)
│   └── populate-db.ps1             #   (Re)popular o banco separadamente
├── docs/
│   └── TUTORIAL.md                  #   Tutorial passo-a-passo no Power BI
├── connection-info.txt             #   Gerado após deploy — dados de conexão
└── README.md                       #   ← você está aqui
```

---

## Pré-requisitos

Antes de começar, certifique-se de ter tudo instalado e configurado:

### Ferramentas obrigatórias

| Ferramenta | Versão mínima | Como instalar |
|------------|---------------|---------------|
| **Azure CLI** | 2.50+ | [Instruções de instalação](https://learn.microsoft.com/cli/azure/install-azure-cli) |
| **PowerShell** | 7.0+ | [Instruções de instalação](https://learn.microsoft.com/powershell/scripting/install/installing-powershell) |
| **Módulo SqlServer** | Qualquer | Instalado automaticamente pelo script, ou: `Install-Module SqlServer -Scope CurrentUser` |
| **Power BI Desktop** | Março 2024+ | [Download gratuito](https://powerbi.microsoft.com/desktop/) — use a versão mais recente para Copilot |

### Conta Azure

- Você precisa de uma **assinatura Azure** ativa com permissão para criar Resource Groups e recursos SQL
- A conta usada no `az login` será configurada como **Azure AD Admin** do SQL Server
- Não é necessário SQL auth — toda a autenticação é via Azure AD (Microsoft Entra ID)

### Power BI Service (opcional, para publicação)

- Licença **Power BI Pro**, **Premium Per User (PPU)** ou **Fabric** para publicar relatórios
- **Copilot** habilitado no tenant (Admin Portal → Tenant Settings → Copilot)
- Sem licença, você ainda completa todo o tutorial no Power BI Desktop

### Verificando sua instalação

Execute no terminal para validar:

```powershell
# Azure CLI
az --version

# PowerShell
$PSVersionTable.PSVersion

# Login no Azure (abre o browser para autenticar)
az login

# Verificar qual subscription está ativa
az account show --query "{name:name, id:id, user:user.name}" -o table
```

---

## Parte 1 — Deploy da infraestrutura Azure

### Passo 1: Clonar o repositório

```powershell
git clone https://github.com/<seu-usuario>/powerbi-workshop-infra.git
cd powerbi-workshop-infra
```

### Passo 2: Login no Azure

```powershell
az login
```

Se tiver múltiplas subscriptions, selecione a correta:

```powershell
# Listar subscriptions
az account list -o table

# Selecionar uma específica
az account set --subscription "<nome-ou-id-da-subscription>"
```

### Passo 3: Executar o deploy

```powershell
.\scripts\deploy.ps1 -ResourceGroupName "rg-powerbi-workshop" -Location "westus2"
```

> **Sobre a região:** Use `westus2`, `northeurope` ou `westeurope`. Algumas regiões (como `eastus2`) podem ter restrições de provisionamento para SQL Server.

O script faz tudo automaticamente:

1. Cria o Resource Group
2. Detecta seu Azure AD User como admin do SQL
3. Faz deploy do SQL Server + Database via Bicep
4. Adiciona regra de firewall para seu IP atual
5. Executa os 3 scripts SQL (schema → dados → views)
6. Gera o arquivo `connection-info.txt` com os dados de conexão

**Duração esperada:** 3-5 minutos.

### Passo 4: Verificar o resultado

Ao final, o script exibe as informações de conexão. Confirm que o arquivo `connection-info.txt` foi criado na raiz do projeto:

```powershell
Get-Content .\connection-info.txt
```

Você verá algo como:

```
SQL Server:     pbiworkshop-sql-xxxxxxx.database.windows.net
Database:       db-it-monitoring
Authentication: Azure AD (Azure Active Directory)
```

> **Guarde essas informações** — você vai usar no Power BI Desktop.

### Possíveis problemas no deploy

| Problema | Causa | Solução |
|----------|-------|---------|
| `azureADOnlyAuthentication` error | Policy da org exige AAD-only | O script já lida com isso — se persistir, verifique com seu admin Azure |
| Provisioning error na região | Restrição regional para SQL | Tente outra região: `westus2`, `northeurope`, `westeurope` |
| `Deny Public Network Access` | SQL Server criado com rede pública desabilitada | `az sql server update --name <server> --resource-group rg-powerbi-workshop --set publicNetworkAccess="Enabled"` |
| Firewall block | Seu IP mudou após o deploy | `az sql server firewall-rule create --server <server> -g rg-powerbi-workshop -n MyIP --start-ip-address <seu-ip> --end-ip-address <seu-ip>` |
| Token expirado | Sessão do `az login` expirou | Rode `az login` novamente |

---

## Parte 2 — Tutorial no Power BI

Com a infraestrutura pronta, siga o tutorial detalhado para construir o dashboard:

### [📊 Tutorial Completo — Power BI + Copilot](docs/TUTORIAL.md)

O tutorial cobre:

| Etapa | O que você faz | Tempo estimado |
|-------|----------------|----------------|
| 1. Conexão | Conectar Power BI ao Azure SQL via Azure AD | 5 min |
| 2. Power Query | Verificar tipos, explorar tabelas, entender ETL | 5 min |
| 3. Modelagem | Star Schema, tabelas fato vs dimensão, relacionamentos | 8 min |
| 4. DAX + Copilot | Criar medidas manualmente e com ajuda do Copilot | 8 min |
| 5. Visualizações | KPI cards, gráficos, tabela, mapa | 12 min |
| 6. Interatividade | Slicers, cross-filter, drill-down | 5 min |
| 7. Copilot Q&A | Perguntas em linguagem natural, narrativas | 8 min |
| 8. Publicação | Publicar no Power BI Service | 3 min |

---

## Sobre o dataset

### Tabelas (7 tabelas + 4 views)

| Tabela | Tipo | Registros | Descrição |
|--------|------|-----------|-----------|
| **Incidents** | Fato | 520 | Incidentes de TI com severidade, status, tempo de resolução, usuários afetados |
| **Tickets** | Fato | 621 | Tickets de suporte com SLA, equipe responsável, avaliação do cliente |
| **Servers** | Dimensão* | 40 | Servidores monitorados com utilização (CPU, memória, disco) |
| **Categories** | Dimensão | 12 | Categorias de incidente (Hardware, Network, Security, etc.) |
| **Locations** | Dimensão | 8 | Datacenters globais com coordenadas geográficas |
| **Teams** | Dimensão | 8 | Equipes de TI com departamento e gerente |
| **Calendar** | Dimensão | 1096 | Tabela de datas (3 anos) com hierarquia Year/Quarter/Month |

> \* `Servers` é classificada como dimensão, mas contém métricas estáticas (CPU, memória, disco). No tutorial, explicamos por que e como evoluir o modelo.

### Views

| View | Finalidade |
|------|-----------|
| `vw_IncidentDetails` | Incidentes desnormalizados (join com Server, Location, Category) |
| `vw_TicketPerformance` | Tickets com cálculo de SLA e performance por equipe |
| `vw_ServerHealth` | Saúde dos servidores com localização |
| `vw_KPISummary` | Resumo dos KPIs principais (MTTR, SLA %, Total por severidade) |

### KPIs esperados

| Métrica | Valor |
|---------|-------|
| Total de Incidentes | 520 |
| MTTR (Mean Time To Resolve) | ~13.5 horas |
| SLA Compliance | ~93.3% |
| Incidentes Críticos | 47 |
| Avaliação Média do Cliente | 3.71/5 |

---

## Estimativa de custo

| Recurso | SKU | Custo estimado/mês |
|---------|-----|---------------------|
| Azure SQL Server | Logical server | Grátis |
| Azure SQL Database | Basic (5 DTU) | ~$5 USD |
| **Total** | | **~$5 USD** |

### Destruindo os recursos

Após concluir o tutorial, destrua os recursos para evitar cobrança:

```powershell
az group delete -n rg-powerbi-workshop --yes --no-wait
```

> O `--no-wait` libera o terminal imediatamente. A exclusão roda em background e leva ~2 minutos.

---

## Repopulando os dados (opcional)

Se precisar recriar os dados sem refazer toda a infraestrutura:

```powershell
.\scripts\populate-db.ps1 -ServerFQDN "pbiworkshop-sql-xxxxxxx.database.windows.net"
```

O script dropa todas as tabelas e recria schema + dados + views do zero.

---

## FAQ

**P: Preciso de licença Power BI para seguir o tutorial?**  
R: Não. O Power BI Desktop é gratuito. Você só precisa de licença (Pro/PPU/Fabric) para publicar no Power BI Service e usar o Copilot no Service.

**P: Funciona com Power BI na web, sem Desktop?**  
R: Parcialmente. O Power BI Service (web) permite consumir relatórios, mas a criação do modelo e visuais é feita no Desktop.

**P: Posso usar meus próprios dados?**  
R: Sim. A estrutura de tabelas fato/dimensão e o tutorial de modelagem se aplicam a qualquer dataset. Os scripts SQL servem como template.

**P: O Copilot funciona em português?**  
R: Sim, mas tende a responder melhor em inglês. No tutorial, usamos prompts em inglês para melhores resultados.

**P: Posso apresentar isso como demo para meu time?**  
R: Sim! O arquivo [docs/TUTORIAL.md](docs/TUTORIAL.md) contém notas de apresentador (blocos `>`) com sugestões detalhadas do que falar em cada etapa.

**P: E se meu IP mudar e eu perder acesso ao SQL?**  
R: Adicione uma nova regra de firewall:
```powershell
# Descubra seu IP público
(Invoke-RestMethod -Uri "https://api.ipify.org")

# Adicione ao firewall
az sql server firewall-rule create `
  --server pbiworkshop-sql-xxxxxxx `
  -g rg-powerbi-workshop `
  -n "MeuNovoIP" `
  --start-ip-address "<seu-ip>" `
  --end-ip-address "<seu-ip>"
```

---

## Licença

Este projeto é para fins educacionais. Use livremente para workshops, demos e treinamentos internos.
