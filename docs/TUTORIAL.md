# Tutorial: Dashboard de Monitoramento de TI com Power BI + Copilot

> **Tempo total:** 45-60 minutos  
> **Nível:** Iniciante a intermediário  
> **Pré-requisito:** Deploy realizado (ver [README.md](../README.md)) — você precisa do arquivo `connection-info.txt` com os dados de conexão  
> **Ferramentas:** Power BI Desktop (atualizado), opcionalmente Power BI Service (licença Pro/PPU/Fabric)

---

## O que você vai construir

Um dashboard interativo que mostra:
- KPIs operacionais (total de incidentes, MTTR, SLA, incidentes críticos)
- Tendência de incidentes ao longo do tempo
- Distribuição por severidade e compliance de SLA por equipe
- Tabela de servidores com alertas visuais de utilização
- Mapa global dos datacenters
- Copilot para explorar dados em linguagem natural

Ao longo do caminho, você vai entender conceitos fundamentais de modelagem de dados, DAX e boas práticas de BI.

> **Dica para apresentadores:** Os blocos com `>` contêm sugestões do que falar se você estiver usando este tutorial como roteiro de uma demo ao vivo. Se estiver seguindo sozinho, leia-os como explicações complementares.

---

## Cenário

Você é parte do time de infraestrutura de TI de uma empresa global. Há datacenters em São Paulo, Frankfurt, Ashburn, Tóquio e outras cidades. Dezenas de servidores para monitorar, incidentes acontecendo todos os dias — alguns críticos, outros menores.

O desafio: **como ter visibilidade do que está acontecendo em todo o ambiente, em tempo real, em um único lugar?**

A resposta: um dashboard de Power BI conectado diretamente ao banco de dados, com Copilot para explorar os dados em linguagem natural.

> **Para apresentadores:** "Imaginem o seguinte cenário: vocês são o time de infra de uma empresa global… como vocês enxergam o que está acontecendo hoje? Se a resposta for planilhas ou pedidos manuais para TI, é exatamente isso que vamos resolver."

### Etapas do tutorial

| # | Etapa | Tempo |
|---|-------|-------|
| 1 | Conectar ao banco SQL | 5 min |
| 2 | Transformar dados (Power Query) | 5 min |
| 3 | Modelar dados (fato vs dimensão) | 8 min |
| 4 | Criar medidas DAX + Copilot | 8 min |
| 5 | Construir visualizações | 12 min |
| 6 | Adicionar interatividade | 5 min |
| 7 | Explorar com Copilot | 8 min |
| 8 | Publicar no Power BI Service | 3 min |

---

## Etapa 1 — Conectar ao banco SQL Azure

### Por que isso importa

O Power BI conecta nativamente a mais de 100 fontes de dados (SQL Server, Oracle, APIs REST, Excel, SharePoint, SAP, etc.). Neste tutorial, conectamos diretamente a um Azure SQL Database — sem exportar CSVs, sem intermediários.

### Passo a passo

1. Abra o **Power BI Desktop**
2. Vá em **Home → Get Data → SQL Server**
3. Preencha a janela de conexão:
   - **Server:** copie o valor de `SQL Server:` do seu arquivo `connection-info.txt`  
     (exemplo: `pbiworkshop-sql-xxxxxxx.database.windows.net`)
   - **Database:** `db-it-monitoring`
   - **Data Connectivity mode:** selecione `Import`
4. Clique **OK**
5. Na tela de **autenticação**:
   - Clique na aba **Microsoft Account** (lado esquerdo)
   - Clique **Sign In** e faça login com a mesma conta Azure AD que usou no `az login`
   - Após autenticar, clique **Connect**
6. No **Navigator**, marque as 7 tabelas:
   - ✅ `Incidents`
   - ✅ `Servers`
   - ✅ `Tickets`
   - ✅ `Categories`
   - ✅ `Locations`
   - ✅ `Teams`
   - ✅ `Calendar`
7. Clique em **Load** (ou **Transform Data** para ir direto ao Power Query)

> **Não aparece a opção Microsoft Account?** Certifique-se de que está usando Power BI Desktop atualizado. Versões muito antigas podem não suportar autenticação Azure AD para SQL.

### Conceitos-chave

**Import vs. DirectQuery:** Escolhemos `Import` porque ele carrega os dados na memória do Power BI — isso dá a melhor performance para interatividade. Em cenários com dados que mudam minuto a minuto, você usaria `DirectQuery`, que consulta o banco em tempo real a cada interação (mas é mais lento).

**Azure AD Auth:** A autenticação usa sua conta Microsoft (Azure AD / Entra ID) — a mesma do Teams e Outlook. Não há senhas de banco de dados expostas.

> **Para apresentadores:** "Percebam que escolhi Import para melhor performance. Notem que a autenticação é via Microsoft Account — mesma conta que vocês usam no Teams e Outlook. Sem senhas extras."

---

## Etapa 2 — Transformar dados com Power Query

### Por que isso importa

Antes de montar qualquer visual, precisamos garantir que os dados estejam limpos e bem tipados. O **Power Query** é o motor de ETL (Extract, Transform, Load) visual do Power BI. Cada transformação fica salva como um passo reutilizável — quando os dados forem atualizados, todos os passos são reaplicados automaticamente.

### Passo a passo

**Abrir o Editor:** Clique em **Transform Data** na ribbon para abrir o Power Query Editor.

#### a) Verificar tipos de dados

1. No painel esquerdo, clique na tabela `Incidents`
2. Verifique que a coluna `Date` está como tipo **Date** (olhe o ícone ao lado do nome da coluna)
3. Verifique que `ResolutionTime` está como **Decimal Number**
4. Se algum tipo estiver errado: **clique no ícone ao lado do nome da coluna → escolha o tipo correto**

> **Por que isso é fundamental:** Se o campo `Date` ficar como texto, o Power BI não vai conseguir fazer time intelligence — não entenderá meses, trimestres, anos. Tipagem errada é a causa #1 de problemas em dashboards.

#### b) Explorar as tabelas

1. Navegue entre as tabelas no painel esquerdo
2. Observe os números:
   - `Locations`: 8 datacenters
   - `Servers`: 40 servidores
   - `Incidents`: 520 registros
   - `Tickets`: 621 registros
   - `Calendar`: 1096 dias (3 anos)

Perceba que temos tabelas com dados **transacionais** (coisas que acontecem no tempo, como incidentes e tickets) e tabelas **descritivas** (que explicam quem, onde, o quê). Na próxima etapa vamos formalizar essa distinção.

#### c) Entender os Applied Steps

1. Selecione qualquer tabela
2. Olhe o painel **Applied Steps** à direita
3. Clique em cada passo e observe como os dados mudam

Cada linha é um passo da transformação. Você pode voltar, editar, reordenar. É como um histórico de versões do seu dado — totalmente auditável.

#### d) Renomear colunas (opcional)

Se quiser praticar: clique duplo no cabeçalho de `ResolutionTime` e renomeie para `Tempo de Resolução (h)`. Isso mostra que transformações são não-destrutivas — os dados originais no SQL não mudam.

**Ao terminar:** Clique em **Close & Apply** para voltar ao Report View.

> **Para apresentadores:** "O Power Query é o motor de ETL visual do Power BI. Vejam os Applied Steps à direita — isso é a receita completa de transformação. É rastreável e auditável. Quando os dados atualizarem, tudo é reaplicado."

---

## Etapa 3 — Modelagem de dados: tabelas fato vs. dimensão

### Por que isso importa

O modelo de dados é o **alicerce** de tudo no Power BI. Visuais bonitos com dados mal modelados levam a decisões erradas. Nesta etapa você vai entender a diferença entre tabelas fato e dimensão, e configurar os relacionamentos que fazem o dashboard funcionar.

### Conceitos fundamentais

Abra o **Model View** (terceiro ícone na lateral esquerda do Power BI Desktop).

#### O que é uma Tabela Fato?

Uma tabela fato registra **o que aconteceu**. Cada linha é um evento ou transação que ocorreu no tempo. Ela tem:
- **Métricas** — números que queremos medir (tempo de resolução, usuários afetados, rating)
- **Chaves estrangeiras** — que apontam para outras tabelas (qual servidor, qual categoria, qual equipe)

#### O que é uma Tabela Dimensão?

Uma tabela dimensão descreve **o contexto** — quem, onde, quando, qual categoria. Ela tem atributos descritivos que dão significado às métricas.

> **Analogia:** Pense em um jornal. A **fato** é a notícia (o que aconteceu, quando, quanto). A **dimensão** é o contexto (quem são os envolvidos, onde foi, qual editoria).

### Classificação das tabelas do dataset

Observe as tabelas no Model View e identifique cada uma:

| Tabela | Classificação | Justificativa |
|--------|--------------|---------------|
| **Incidents** | 📊 **Fato** | Cada linha é um incidente que aconteceu. Tem métricas: `ResolutionTime`, `AffectedUsers`. Tem FKs: `CategoryID`, `ServerID`. |
| **Tickets** | 📊 **Fato** | Cada linha é um ticket de suporte. Tem métricas: `SLA_Hours`, `ResolvedInHours`, `CustomerRating`. Tem FKs: `IncidentID`, `TeamID`. |
| **Categories** | 📐 **Dimensão** | Descreve nomes e grupos de categorias de incidente. Sem métricas — apenas atributos descritivos. |
| **Locations** | 📐 **Dimensão** | Descreve datacenters: nome, cidade, país, região, coordenadas. Contexto geográfico. |
| **Teams** | 📐 **Dimensão** | Descreve equipes de TI: nome, departamento, gerente. Contexto organizacional. |
| **Calendar** | 📐 **Dimensão** | Tabela de datas pura: ano, mês, trimestre, dia da semana. Essencial para time intelligence. |
| **Servers** | 📐 **Dimensão** *(com ressalva)* | Descreve servidores: nome, ambiente, OS, localização. Tem métricas estáticas (`CPUUsage`, `MemoryUsage`, `DiskUsage`), mas são um *snapshot* pontual, não transações ao longo do tempo. |

### Caso especial: a tabela Servers

`Servers` é um caso interessante. Ela tem dados de utilização (CPU, memória, disco), o que faz parecer uma fato. Mas esses valores são um **retrato do momento** — são fixos, sem histórico por dia.

**Em produção real**, o ideal seria criar uma tabela fato separada (`FactServerMetrics`) com uma linha por servidor por dia, permitindo analisar tendências: "o CPU deste servidor vem subindo há 3 meses". Com o modelo atual, só vemos o estado atual.

Para este tutorial, `Servers` funciona como dimensão com métricas embutidas — um trade-off pragmático que é muito comum em datasets reais.

> **Para apresentadores:** "Notem que Servers é um caso interessante… Em produção real, o ideal seria criar uma FactServerMetrics com histórico diário. Para esta demo, funciona como dimensão com métricas embutidas."

### Configurar os relacionamentos

O Power BI deve detectar automaticamente alguns relacionamentos. Verifique e complete os que faltam:

| De | Para | Tipo | Cardinalidade |
|----|------|------|---------------|
| `Incidents[CategoryID]` | `Categories[CategoryID]` | Many → One | Muitos incidentes por categoria |
| `Incidents[ServerID]` | `Servers[ServerID]` | Many → One | Muitos incidentes por servidor |
| `Servers[LocationID]` | `Locations[LocationID]` | Many → One | Muitos servidores por datacenter |
| `Tickets[TeamID]` | `Teams[TeamID]` | Many → One | Muitos tickets por equipe |
| `Tickets[IncidentID]` | `Incidents[IncidentID]` | Many → One | Muitos tickets por incidente |
| `Incidents[Date]` | `Calendar[Date]` | Many → One | Muitos incidentes por dia |

**Como criar um relacionamento manualmente:** arraste o campo de uma tabela sobre o campo correspondente na outra.

> ⚠️ **Cuidado com ambiguidade:** `Tickets[Date]` → `Calendar[Date]` pode causar problemas porque `Calendar` já se relaciona com `Incidents`. Se o Power BI reclamar de ambiguidade, desative este relacionamento — usaremos a data via `Incidents`.

### O que é Star Schema?

O modelo resultante é chamado de **Star Schema** (esquema estrela): tabelas fato no centro, dimensões ao redor, conectadas por chaves. É o padrão ouro para BI.

Quando você clicar em "São Paulo" em qualquer visual, o Power BI vai percorrer esses relacionamentos e filtrar automaticamente todos os incidentes e tickets daquela localização. É a mágica do **modelo semântico**.

> **Para apresentadores:** "Esse modelo é um Star Schema clássico. As tabelas fato ficam no centro, as dimensões ao redor. Quando eu filtrar por 'São Paulo', todos os visuais mostrarão apenas dados daquela localização — é a mágica do modelo semântico."

---

## Etapa 4 — Criar medidas DAX + Copilot

### Por que isso importa

DAX (Data Analysis Expressions) é a linguagem de fórmulas do Power BI. Se você conhece Excel, vai reconhecer muita coisa. A grande diferença: no Excel as fórmulas operam célula por célula; no DAX, operamos sobre colunas e tabelas inteiras, respeitando o modelo de dados.

Vamos criar medidas de duas formas: **manualmente** (para entender DAX) e com o **Copilot** (para ganhar velocidade).

### Voltar para o Report View

Clique no primeiro ícone na lateral esquerda para sair do Model View.

### 4a) Medidas manuais — entendendo DAX

**Como criar uma medida:** Clique com botão direito na tabela `Incidents` no painel Fields → **New Measure** → digite a fórmula na barra de fórmulas.

Crie as seguintes medidas na tabela `Incidents`:

#### Medida 1: Total de Incidentes
```dax
Total Incidents = COUNTROWS(Incidents)
```

> **Entendendo COUNTROWS:** A mais simples. `COUNTROWS` conta as linhas da tabela. Mas ela é inteligente: se você filtrar por "Production", ela conta apenas os incidentes de produção. A razão? O **contexto de filtro** do modelo.

#### Medida 2: Tempo Médio de Resolução (MTTR)
```dax
MTTR (hours) = 
AVERAGE(Incidents[ResolutionTime])
```

> **Entendendo AVERAGE:** MTTR (Mean Time To Resolve) é um dos KPIs mais importantes para operações de TI. Aqui calculamos a média de horas para resolver um incidente. Quer ver por severidade? Basta colocar essa medida num gráfico com `Severity` no eixo.

#### Medida 3: Incidentes Críticos
```dax
Critical Incidents = 
CALCULATE(
    COUNTROWS(Incidents),
    Incidents[Severity] = "Critical"
)
```

> **Entendendo CALCULATE:** `CALCULATE` é **a** função mais importante do DAX. Ela faz duas coisas: executa um cálculo e, ao mesmo tempo, **modifica o filtro**. Aqui estamos dizendo: conte as linhas, mas apenas as que têm severidade "Critical". É como um `WHERE` no SQL, mas funciona dinamicamente com o modelo.

Agora crie uma medida na tabela `Tickets` (clique direito em `Tickets` → New Measure):

#### Medida 4: SLA Compliance %
```dax
SLA Compliance % = 
DIVIDE(
    CALCULATE(COUNTROWS(Tickets), Tickets[SLA_Met] = 1),
    COUNTROWS(Tickets),
    0
) * 100
```

> **Entendendo DIVIDE:** Essa mede a porcentagem de tickets resolvidos dentro do prazo de SLA. Usamos `DIVIDE` ao invés de `/` porque ela trata divisão por zero automaticamente — retorna 0 em vez de dar erro.

### 4b) Copilot — Criar medida com linguagem natural

Agora vamos usar o Copilot para gerar DAX a partir de uma descrição em linguagem natural.

> **Pré-requisito:** Copilot precisa estar habilitado no seu Power BI Desktop (versão recente) ou no Power BI Service.

#### Demonstração 1: Medida simples

1. Na **barra de fórmulas** ou no **Copilot pane** (painel lateral), digite:
   - *"Create a dax measure that calculates the average customer rating from the Tickets table"*
2. O Copilot gera algo como:
   ```dax
   Avg Customer Rating = AVERAGE(Tickets[CustomerRating])
   ```
3. **Revise** a medida (confira se faz sentido) e clique **Accept/Keep**

Você descreveu o que queria em inglês simples e o Copilot gerou o DAX correto. Muito útil para quem está começando ou para medidas mais complexas.

#### Demonstração 2: Medida mais complexa

1. Peça ao Copilot:
   - *"Create a dax measure that calculates the percentage of incidents that are still open or in progress"*
2. Ele deve gerar algo como:
   ```dax
   Open Incident Rate = 
   DIVIDE(
       CALCULATE(COUNTROWS(Incidents), Incidents[Status] IN {"Open", "In Progress"}),
       COUNTROWS(Incidents),
       0
   ) * 100
   ```
3. Aceite ou ajuste conforme necessário

### Dicas para Copilot com DAX

- O Copilot **não substitui** o conhecimento de DAX — ele **acelera**. Você ainda precisa validar se a fórmula faz sentido.
- Quanto mais **específico** o pedido, melhor a resposta. Em vez de "calcule o SLA", diga "calcule a porcentagem de tickets da tabela Tickets onde SLA_Met é igual a 1".
- Se o resultado não for ideal, reformule o prompt adicionando nomes exatos de tabelas e colunas.

> **Para apresentadores:** "O Copilot não substitui o conhecimento de DAX — ele acelera. Para aquele momento de 'como era a sintaxe mesmo?', ele é fantástico. Dica: quanto mais específico o pedido, melhor a resposta."

---

## Etapa 5 — Construir visualizações

### Por que isso importa

Visualizações transformam dados em respostas visuais. A disposição dos elementos no dashboard segue uma hierarquia: **KPIs resumidos no topo**, detalhes no meio, visão geográfica embaixo. Assim, quem olha de relance entende o status geral e, se quiser, pode explorar.

### Layout geral do dashboard

O dashboard terá 5 "linhas": KPI cards → gráfico temporal → barras de severidade/SLA → tabela de servidores → mapa.

---

### 5a) Linha 1 — KPI Cards (topo)

1. Clique em **Insert → New Visual → Card** (ou o "New Card visual" se disponível)
2. Arraste a medida `Total Incidents` para o campo **Fields** do card
3. Repita para criar 4 cards lado a lado:

| Card | Medida | Formato |
|------|--------|--------|
| Total Incidents | `Total Incidents` | Número inteiro |
| MTTR | `MTTR (hours)` | 1 casa decimal + sufixo "h" |
| SLA Compliance | `SLA Compliance %` | 1 casa decimal + sufixo "%" |
| Critical Incidents | `Critical Incidents` | Número + cor vermelha |

4. Para formatar: selecione o card → painel **Format** → **Callout value** → ajuste casas decimais e sufixo
5. **Dica:** Use formatação condicional no card de Critical (vermelho se > 30)

> **Conceito:** Cards de KPI ficam no topo porque são a primeira coisa que um executivo olha. Em 2 segundos ele precisa saber: quantos incidentes? Quanto tempo para resolver? Estamos dentro do SLA? Boa prática: não coloque mais de 4-5 cards — muita informação no topo vira ruído.

> **Para apresentadores:** "KPI cards são a porta de entrada do dashboard. Se o executivo só tem 5 segundos, esses 4 números contam a história."

---

### 5b) Linha 2 — Incidentes ao longo do tempo

1. Insira um **Line Chart** (Visualizations → Line Chart)
2. Configure:
   - **Eixo X:** `Calendar[Date]` — expanda a hierarquia para usar Year → Quarter → Month
   - **Valores:** `Total Incidents`
   - **Legenda (opcional):** `Incidents[Severity]`
3. Redimensione para ocupar a largura da página

> **Por que usar Calendar e não Incidents[IncidentDate]?** A tabela `Calendar` é uma dimensão de datas completa — contém todos os dias, inclusive os que não tiveram incidentes. Sem ela, o gráfico teria buracos nos finais de semana. Isso é o que chamamos de **time intelligence** — uma das razões pelas quais sempre criamos uma tabela Calendar dedicada.

> **Insight:** Observe os picos no início de cada mês — isso coincide com janelas de deploy. Já é um insight acionável: o time pode revisar o processo de release.

---

### 5c) Linha 3 — Severidade + SLA por equipe

Crie dois visuais lado a lado:

**Visual esquerdo — Stacked Bar Chart:**
1. Insira um Stacked Bar Chart
2. **Eixo:** `Incidents[Severity]`
3. **Valores:** `Total Incidents`
4. Ajuste as cores: Critical=Vermelho, High=Laranja, Medium=Amarelo, Low=Verde
   - Painel Format → Data colors → selecione cada série

**Visual direito — Clustered Bar Chart:**
1. Insira um Clustered Bar Chart ao lado
2. **Eixo:** `Teams[TeamName]`
3. **Valores:** `SLA Compliance %`
4. **Ordene** do menor para o maior (clique "..." → Sort ascending) — ajuda a identificar equipes com problema

> **Conceito (Cross-filtering):** Clique em "Critical" no gráfico da esquerda e veja o da direita atualizar automaticamente. Isso é **cross-filtering** — funciona porque os visuais compartilham o mesmo modelo semântico. Não é necessário programar essa interação.

---

### 5d) Linha 4 — Tabela de utilização de servidores

1. Insira um visual **Table** (ou Matrix)
2. Adicione as colunas:
   - `Servers[ServerName]`, `Servers[Environment]`, `Servers[CPUUsage]`, `Servers[MemoryUsage]`, `Servers[DiskUsage]`, `Servers[Status]`

3. **Aplicar formatação condicional:**
   - Selecione a coluna `CPUUsage` no painel de visualização
   - Vá em **Format → Cell elements → Background color → clique em fx**
   - Configure a regra: se valor > 90, cor = vermelho
   - Repita para `MemoryUsage` (> 90% = vermelho) e `DiskUsage` (> 80% = laranja)

> **O que observar:** O servidor **BRSP-PROD-APP02** está com CPU a 97% e memória a 95% — sobrecarregado. **USVA-PROD-APP02** está offline. Com formatação condicional, esses problemas saltam aos olhos. Isso é **capacity planning** e **monitoramento proativo**: identificar o problema antes do incidente acontecer.

> **Nota:** Essa tabela usa `Servers`, nossa dimensão com métricas embutidas (snapshot). Em produção real, esses valores viriam de uma tabela fato com histórico diário, permitindo análises de tendência ("esse servidor vem subindo de utilização há 3 meses").

---

### 5e) Linha 5 — Mapa de incidentes por localização

1. Insira um visual **Map** (Mapa)
2. Configure:
   - **Location:** `Locations[City]` ou `Locations[LocationName]`
   - **Latitude:** `Locations[Latitude]`
   - **Longitude:** `Locations[Longitude]`
   - **Size:** `Total Incidents`
3. Redimensione para ocupar a largura inferior da página

> **Se o mapa não funcionar:** Habilite em **File → Options → Security → Map and Filled Map visuals**. Como alternativa, use um **Treemap**: Group = `Locations[LocationName]`, Values = `Total Incidents`, Tooltip = `Locations[Country]`.

> **Conceito:** O mapa mostra visão global imediata: as bolhas maiores indicam mais incidentes. Os dados de latitude/longitude vêm da tabela `Locations` (dimensão geográfica) — sem esse dado estruturado, o mapa não funcionaria. Isso reforça a importância da modelagem.

---

## Etapa 6 — Adicionar interatividade

### Por que isso importa

Um dashboard estático é apenas uma imagem. A **interatividade** permite que o usuário de negócio explore os dados sozinho, sem depender de TI. Vamos adicionar slicers (filtros) e demonstrar três tipos de interação que já funcionam automaticamente graças ao modelo.

### 6a) Criar slicers

Insira 3 slicers no topo ou lateral da página:

| Slicer | Campo | Estilo sugerido |
|--------|-------|----------------|
| Período | `Calendar[Date]` | Between (range selector) |
| Ambiente | `Servers[Environment]` | Dropdown |
| Severidade | `Incidents[Severity]` | Botões / Tiles |

Para criar um slicer: **Visualizations → Slicer** → arraste o campo desejado.

### 6b) Explorar a interatividade

Agora teste estes três comportamentos (que já funcionam sem configuração extra):

#### Cross-filter
1. Clique em "Critical" no gráfico de severidade
2. Observe: **todos** os outros visuais filtram automaticamente
3. Clique de novo para remover o filtro

> Isso é **cross-filtering**: cada visual está conectado ao mesmo modelo semântico, então quando você filtra em um, todos os outros reagem. Não é necessário programar essa interação.

#### Drill-down
1. No gráfico de linha temporal, clique no ícone **↓** (drill down) no canto superior do visual
2. Navegue de **Year → Quarter → Month**
3. Observe a granularidade mudando

> Drill-down funciona como dar zoom nos dados. A hierarquia da tabela `Calendar` permite essa navegação sem criar gráficos novos.

#### Filtro de ambiente
1. Selecione `Environment = Production` no slicer de ambiente
2. Observe: todo o dashboard mostra apenas produção
3. Mude para `Development` e compare

> Produção tem mais incidentes críticos do que desenvolvimento (esperado). Se desenvolvimento começar a ter muitos incidentes, é sinal de problema no pipeline.

### Conceitos-chave

- **In-memory analytics:** Os dados estão na memória e o Power BI recalcula tudo em milissegundos. 
- **Self-service analytics:** O analista monta o modelo uma vez e qualquer pessoa pode explorar, filtrar e fazer drill-down.

> **Para apresentadores:** "Esse é o WOW moment. Mostre cross-filter clicando num gráfico, drill-down na linha temporal, e troque o ambiente no slicer. O público sempre reage bem a essa demonstração."

---

## Etapa 7 — Explorar dados com Copilot

### Por que isso importa

O Copilot do Power BI permite interagir com dados usando **linguagem natural**. Em vez de montar visuais manualmente, você simplesmente pergunta. Ele entende o modelo semântico e responde com visuais, resumos e insights.

> **Pré-requisito:** O relatório precisa estar publicado no Power BI Service com Copilot habilitado no tenant, ou usando Power BI Desktop com Copilot preview ativo.

### 7a) Criar visuais com linguagem natural

1. Abra o painel **Copilot** (ícone na ribbon ou barra lateral)
2. Digite: **"Show me incidents by severity over the last 6 months"**
3. O Copilot gera um visual automaticamente
4. Arraste o visual gerado para o seu relatório se desejar

> Você não precisou escolher tipo de gráfico nem arrastar campos. Descreveu o que queria em linguagem natural e o Copilot montou. Para quem está começando, isso elimina a curva de aprendizagem inicial.

### 7b) Gerar narrativas e resumos

1. Insira um visual do tipo **Narrative** (Add Narrative → Copilot)
2. Ou peça no painel Copilot: **"Summarize the key insights from this report"**
3. O Copilot gera um texto como:

   > *"Total de 520 incidentes registrados, com 47 de severidade Critical. O MTTR médio é de 13.5 horas. O SLA compliance está em 93.3%. Os incidentes concentram-se nos datacenters de São Paulo e Ashburn."*

> Imagine isso num email semanal para a diretoria. A narrativa **atualiza automaticamente** quando os dados mudam.

### 7c) Q&A interativo

No painel Copilot, faça perguntas progressivamente mais complexas:

1. **"Which team has the lowest SLA compliance?"**
2. **"What is the most common root cause for critical incidents?"**
3. **"Compare incidents in São Paulo vs Frankfurt"**
4. **"Show me servers with CPU usage above 90%"**

Observe como o Copilot responde com visuais inline ou tabelas.

> O Copilot entende o modelo semântico — sabe que "team" se refere à tabela `Teams`, que "SLA" está em `Tickets`, que "servidor" é `Servers`. Quanto melhores os nomes das tabelas e colunas, melhor as respostas.

### 7d) Pedir sugestões de melhoria

1. Peça: **"Suggest additional measures I could create for this dataset"**
2. Ou: **"What questions could I answer with this data that I'm not showing yet?"**

O Copilot também funciona como um consultor — pode sugerir medidas, visuais e apontar lacunas no seu relatório.

### Reflexão sobre Copilot

- O Copilot **não substitui** o analista — ele **potencializa**. O analista ainda precisa montar o modelo, validar dados e definir KPIs.
- Mas para explorar dados, gerar narrativas, criar visuais rápidos e responder perguntas ad-hoc, ele é imbatível.
- **A IA é tão boa quanto o modelo por trás.** Tabelas fato/dimensão bem definidas, nomes claros e relacionamentos corretos fazem o Copilot funcionar melhor.

> **Para apresentadores:** "Esse é o momento de impacto com Copilot. Faça as perguntas em sequência, do simples ao complexo. O público se impressiona quando o Copilot entende 'compare São Paulo vs Frankfurt' sem nenhuma configuração."

---

## Etapa 8 — Publicar no Power BI Service

### Por que isso importa

Publicar no Service torna o dashboard acessível a toda a organização via browser — ninguém precisa instalar o Power BI Desktop. Além disso, o Service habilita funcionalidades exclusivas como refresh agendado e Row-Level Security.

### Passo a passo

1. No Power BI Desktop, vá em **Home → Publish**
2. Selecione o workspace de destino (ou crie um novo)
3. Aguarde o upload concluir
4. Clique no link gerado para abrir o relatório no navegador

### O que explorar no Service

Depois de publicado, explore estas funcionalidades:

- **Relatório no browser:** funcional como no Desktop, com toda a interatividade
- **Share:** copiar link ou enviar diretamente por Teams (botão Share no canto superior)
- **Schedule Refresh:** agendar atualização automática dos dados (até 8x por dia)
- **Row-Level Security (RLS):** cada gestor vê apenas seus datacenters
- **Power BI Mobile:** o dashboard funciona no celular
- **Copilot no Service:** qualquer pessoa da organização pode fazer perguntas em linguagem natural

> **Conceito:** O Power BI Service é onde BI vira um produto organizacional. Desktop é a ferramenta de autoria; Service é a plataforma de distribuição.

> **Para apresentadores:** "Com um clique o dashboard está disponível para toda a organização. Mencione refresh agendado, RLS e Power BI Mobile como próximos passos que o público pode explorar."

---

## Recapitulação — O que você construiu

Se você seguiu todas as etapas, construiu um dashboard completo em menos de 1 hora:

1. **Conectou** a um banco SQL na Azure — sem exportar CSV
2. **Transformou** os dados com Power Query — ETL visual e reutilizável
3. **Modelou** com Star Schema — entendendo fato vs. dimensão
4. **Criou medidas** DAX — manualmente e com ajuda do Copilot
5. **Montou um dashboard** interativo com formatação profissional
6. **Perguntou aos dados** em linguagem natural com o Copilot
7. **Publicou** para a organização inteira

### Lição principal

**O modelo de dados é o alicerce.** Visuais bonitos com dados mal modelados levam a decisões erradas. Invista tempo em entender suas tabelas fato (o que aconteceu) e dimensão (o contexto), e tudo — DAX, visuais, Copilot — funciona muito melhor.

### Valor entregue

| Área | Benefício | O que construiu |
|------|-----------|----------------|
| Visão operacional | Painel único para todo o ambiente | KPI cards + gráfico temporal |
| Capacity planning | Identificar servidores em risco **antes** do incidente | Tabela de servidores com formatação condicional |
| Incident trends | Padrões temporais (deploy days, picos) | Gráfico de linha com drill-down |
| SLA tracking | Compliance em tempo real por equipe | Gráfico de barras por team |
| Visão geográfica | Onde estão os problemas globalmente | Mapa com bolhas |
| IA + Self-service | Qualquer pessoa faz perguntas aos dados | Copilot gerando visuais e narrativas |
| Tomada de decisão | Dados ao invés de intuição | Dashboard completo em < 1h |

> **Para apresentadores:** Use as perguntas abaixo para engajar o público no fechamento:
> - *"Vocês monitoram incidentes hoje? Onde esses dados ficam — planilha, ServiceNow, Jira, Zabbix?"*
> - *"Quanto tempo leva para montar um relatório desses manualmente hoje?"*
> - *"Imaginam o Copilot respondendo às perguntas do diretor de TI em tempo real na reunião?"*

---

## Glossário

| Termo | Significado |
|-------|------------|
| **Tabela Fato** | Registra eventos/transações com métricas numéricas (Incidents, Tickets) |
| **Tabela Dimensão** | Descreve contexto: quem, onde, quando (Locations, Categories, Teams, Calendar) |
| **Star Schema** | Modelo com fatos no centro e dimensões ao redor — padrão ouro para BI |
| **DAX** | Data Analysis Expressions — linguagem de fórmulas do Power BI |
| **CALCULATE** | Função DAX que modifica o contexto de filtro de um cálculo |
| **Power Query / M** | Motor de ETL visual — transforma dados antes de carregar |
| **Import vs. DirectQuery** | Import carrega na memória (mais rápido); DirectQuery consulta ao vivo |
| **Cross-filter** | Interação automática entre visuais conectados ao mesmo modelo |
| **Time Intelligence** | Funções DAX que operam com datas (YTD, MoM, Rolling Average) |
| **Copilot** | IA generativa integrada ao Power BI para criar visuais, medidas e narrativas |
| **MTTR** | Mean Time To Resolve — tempo médio para resolver um incidente |
| **SLA** | Service Level Agreement — acordo de nível de serviço |

---

## Checklist — Antes de começar

- [ ] Deploy executado (`scripts/deploy.ps1`) — ver [README](../README.md)
- [ ] `connection-info.txt` gerado com dados de conexão
- [ ] Power BI Desktop instalado e **atualizado** (versão recente para Copilot)
- [ ] Copilot habilitado no tenant (Admin Portal → Tenant Settings → Copilot)
- [ ] Conexão com internet estável
- [ ] Testar conexão ao SQL Server antes de iniciar (conectar e desconectar rapidamente)
- [ ] Navegador com Power BI Service logado (para a Etapa 8)

> **Dica para apresentadores:** Além do acima, configure tela/projetor em 1920x1080 e tenha um `.pbix` pronto como backup caso a conexão ao vivo falhe. Ensaie o fluxo 1x completo.

---

## Troubleshooting

| Problema | Solução |
|----------|--------|
| Não conecta ao SQL | Verifique se seu IP está no firewall (veja `connection-info.txt`). Rode `az sql server firewall-rule create` se necessário. Veja também o [Troubleshooting do README](../README.md) |
| Auth falha | Use **Microsoft Account** (não Database). A conta Azure AD precisa ser o admin configurado no deploy |
| Mapa não aparece | Habilite em **File → Options → Security → Map and Filled Map visuals** |
| Dados não carregam | Verifique se o populate rodou: `scripts/populate-db.ps1`. No Power Query, confira se Applied Steps não tem erros |
| Power BI lento | Reduza o período no slicer de data. Confirme que usou **Import** (não DirectQuery) |
| Publish falha | Verifique se está logado no Power BI Service com licença **Pro**, **PPU** ou **Fabric** |
| Copilot não aparece | Verifique se o tenant habilitou Copilot (Admin Portal). Requer licença Fabric/PPU |
| Copilot responde mal | Melhore os nomes das colunas e tabelas no modelo. Nomes descritivos = respostas melhores |
| Relacionamento não detectado | Crie manualmente: arraste o campo de uma tabela sobre o campo correspondente na Model View |
| `Public Network Access Denied` | Execute `az sql server update -n <server> -g <rg> --set publicNetworkAccess="Enabled"` |
