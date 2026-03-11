-- =============================================================================
-- Power BI Workshop - Schema do Banco de Dados
-- Monitoramento de Infraestrutura de TI
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Tabela de Dimensão: Locations (Data Centers / Escritórios)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Locations')
CREATE TABLE Locations (
    LocationID      INT PRIMARY KEY,
    LocationName    NVARCHAR(100) NOT NULL,
    City            NVARCHAR(100) NOT NULL,
    Country         NVARCHAR(100) NOT NULL,
    Region          NVARCHAR(50)  NOT NULL,
    Latitude        DECIMAL(9,6),
    Longitude       DECIMAL(9,6)
);
GO

-- -----------------------------------------------------------------------------
-- Tabela de Dimensão: Categories (Tipos de Incidente)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Categories')
CREATE TABLE Categories (
    CategoryID      INT PRIMARY KEY,
    CategoryName    NVARCHAR(100) NOT NULL,
    CategoryGroup   NVARCHAR(50)  NOT NULL,
    Description     NVARCHAR(500)
);
GO

-- -----------------------------------------------------------------------------
-- Tabela de Dimensão: Teams (Equipes de TI)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Teams')
CREATE TABLE Teams (
    TeamID          INT PRIMARY KEY,
    TeamName        NVARCHAR(100) NOT NULL,
    Department      NVARCHAR(100) NOT NULL,
    ManagerName     NVARCHAR(200),
    HeadCount       INT
);
GO

-- -----------------------------------------------------------------------------
-- Tabela Fato: Servers (Servidores Monitorados)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Servers')
CREATE TABLE Servers (
    ServerID        INT PRIMARY KEY,
    ServerName      NVARCHAR(100) NOT NULL,
    LocationID      INT NOT NULL,
    Environment     NVARCHAR(50)  NOT NULL,  -- Production, Staging, Development
    OperatingSystem NVARCHAR(100) NOT NULL,
    CPUUsage        DECIMAL(5,2),            -- Percentual 0-100
    MemoryUsage     DECIMAL(5,2),            -- Percentual 0-100
    DiskUsage       DECIMAL(5,2),            -- Percentual 0-100
    Status          NVARCHAR(20)  NOT NULL,  -- Online, Offline, Maintenance
    LastUpdated     DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Servers_Location FOREIGN KEY (LocationID) REFERENCES Locations(LocationID)
);
GO

-- -----------------------------------------------------------------------------
-- Tabela Fato: Incidents (Incidentes de TI)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Incidents')
CREATE TABLE Incidents (
    IncidentID      INT PRIMARY KEY,
    [Date]          DATE          NOT NULL,
    CategoryID      INT           NOT NULL,
    ServerID        INT           NULL,
    Severity        NVARCHAR(20)  NOT NULL,  -- Critical, High, Medium, Low
    Status          NVARCHAR(20)  NOT NULL,  -- Open, In Progress, Resolved, Closed
    ResolutionTime  DECIMAL(8,2)  NULL,      -- Horas
    RootCause       NVARCHAR(500) NULL,
    AffectedUsers   INT           NULL,
    CreatedAt       DATETIME2     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Incidents_Category FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID),
    CONSTRAINT FK_Incidents_Server   FOREIGN KEY (ServerID)   REFERENCES Servers(ServerID)
);
GO

-- -----------------------------------------------------------------------------
-- Tabela Fato: Tickets (Tickets de Suporte)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Tickets')
CREATE TABLE Tickets (
    TicketID        INT PRIMARY KEY,
    IncidentID      INT           NULL,
    TeamID          INT           NOT NULL,
    [Date]          DATE          NOT NULL,
    Priority        NVARCHAR(20)  NOT NULL,  -- P1, P2, P3, P4
    SLA_Hours       DECIMAL(8,2)  NOT NULL,  -- SLA em horas
    ResolvedInHours DECIMAL(8,2)  NULL,      -- Tempo real de resolução
    SLA_Met         AS (CASE WHEN ResolvedInHours <= SLA_Hours THEN 1 ELSE 0 END), -- Coluna calculada
    Channel         NVARCHAR(50)  NOT NULL,  -- Email, Phone, Portal, Chat
    CustomerRating  INT           NULL,      -- 1-5
    CONSTRAINT FK_Tickets_Incident FOREIGN KEY (IncidentID) REFERENCES Incidents(IncidentID),
    CONSTRAINT FK_Tickets_Team     FOREIGN KEY (TeamID)     REFERENCES Teams(TeamID)
);
GO

-- -----------------------------------------------------------------------------
-- Tabela Dimensão: Calendar (para time intelligence no Power BI)
-- -----------------------------------------------------------------------------
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Calendar')
CREATE TABLE Calendar (
    [Date]          DATE PRIMARY KEY,
    [Year]          INT NOT NULL,
    [Month]         INT NOT NULL,
    [MonthName]     NVARCHAR(20) NOT NULL,
    [Quarter]       INT NOT NULL,
    [QuarterName]   NVARCHAR(10) NOT NULL,
    [DayOfWeek]     INT NOT NULL,
    [DayName]       NVARCHAR(20) NOT NULL,
    [WeekOfYear]    INT NOT NULL,
    [IsWeekend]     BIT NOT NULL
);
GO

-- Popula a tabela Calendar (2024-2026)
;WITH DateCTE AS (
    SELECT CAST('2024-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt) FROM DateCTE WHERE dt < '2026-12-31'
)
INSERT INTO Calendar ([Date], [Year], [Month], [MonthName], [Quarter], [QuarterName], [DayOfWeek], [DayName], [WeekOfYear], [IsWeekend])
SELECT
    dt,
    YEAR(dt),
    MONTH(dt),
    DATENAME(MONTH, dt),
    DATEPART(QUARTER, dt),
    'Q' + CAST(DATEPART(QUARTER, dt) AS VARCHAR),
    DATEPART(WEEKDAY, dt),
    DATENAME(WEEKDAY, dt),
    DATEPART(WEEK, dt),
    CASE WHEN DATEPART(WEEKDAY, dt) IN (1, 7) THEN 1 ELSE 0 END
FROM DateCTE
WHERE NOT EXISTS (SELECT 1 FROM Calendar WHERE Calendar.[Date] = DateCTE.dt)
OPTION (MAXRECURSION 1200);
GO

PRINT 'Schema criado com sucesso!';
GO
