-- =============================================================================
-- Power BI Workshop - Dados de Exemplo
-- Monitoramento de Infraestrutura de TI
-- Dados realistas para demo (Jan 2025 - Mar 2026)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Locations
-- -----------------------------------------------------------------------------
INSERT INTO Locations (LocationID, LocationName, City, Country, Region, Latitude, Longitude) VALUES
(1, 'DC São Paulo',      'São Paulo',      'Brazil',        'South America', -23.5505, -46.6333),
(2, 'DC Rio de Janeiro',  'Rio de Janeiro', 'Brazil',        'South America', -22.9068, -43.1729),
(3, 'DC Ashburn',         'Ashburn',        'United States', 'North America',  39.0438, -77.4874),
(4, 'DC Frankfurt',       'Frankfurt',      'Germany',       'Europe',         50.1109,   8.6821),
(5, 'DC Tokyo',           'Tokyo',          'Japan',         'Asia',           35.6762, 139.6503),
(6, 'DC Campinas',        'Campinas',       'Brazil',        'South America', -22.9099, -47.0626),
(7, 'DC London',          'London',         'United Kingdom','Europe',         51.5074,  -0.1278),
(8, 'DC Mumbai',          'Mumbai',         'India',         'Asia',           19.0760,  72.8777);
GO

-- -----------------------------------------------------------------------------
-- Categories
-- -----------------------------------------------------------------------------
INSERT INTO Categories (CategoryID, CategoryName, CategoryGroup, Description) VALUES
(1,  'Server Down',           'Infrastructure', 'Servidor completamente indisponível'),
(2,  'High CPU',              'Performance',    'Utilização de CPU acima de 90%'),
(3,  'Memory Leak',           'Performance',    'Consumo de memória crescente sem liberação'),
(4,  'Disk Full',             'Storage',        'Espaço em disco abaixo de 10%'),
(5,  'Network Latency',       'Network',        'Latência de rede acima do limite'),
(6,  'DNS Failure',           'Network',        'Falha na resolução de DNS'),
(7,  'Certificate Expired',   'Security',       'Certificado SSL/TLS expirado'),
(8,  'Unauthorized Access',   'Security',       'Tentativa de acesso não autorizado'),
(9,  'Backup Failure',        'Data',           'Falha no processo de backup'),
(10, 'Database Timeout',      'Data',           'Timeout em consultas ao banco de dados'),
(11, 'Application Error',     'Application',    'Erro na camada de aplicação'),
(12, 'Deployment Failure',    'Application',    'Falha durante deploy de aplicação');
GO

-- -----------------------------------------------------------------------------
-- Teams
-- -----------------------------------------------------------------------------
INSERT INTO Teams (TeamID, TeamName, Department, ManagerName, HeadCount) VALUES
(1, 'NOC',             'Operations',   'Carlos Silva',    12),
(2, 'SysAdmin',        'Operations',   'Ana Oliveira',     8),
(3, 'DBA',             'Data',         'Roberto Santos',   5),
(4, 'Network',         'Operations',   'Mariana Costa',    6),
(5, 'Security',        'InfoSec',      'Pedro Almeida',    7),
(6, 'DevOps',          'Engineering',  'Juliana Ferreira', 10),
(7, 'Service Desk',    'Support',      'Lucas Mendes',    15),
(8, 'Cloud Ops',       'Operations',   'Fernanda Lima',    9);
GO

-- -----------------------------------------------------------------------------
-- Servers (40 servidores)
-- -----------------------------------------------------------------------------
INSERT INTO Servers (ServerID, ServerName, LocationID, Environment, OperatingSystem, CPUUsage, MemoryUsage, DiskUsage, Status) VALUES
-- São Paulo - Production
(1,  'BRSP-PROD-WEB01',  1, 'Production',  'Windows Server 2022', 72.5, 81.3, 65.2, 'Online'),
(2,  'BRSP-PROD-WEB02',  1, 'Production',  'Windows Server 2022', 68.1, 75.8, 62.0, 'Online'),
(3,  'BRSP-PROD-APP01',  1, 'Production',  'Ubuntu 22.04 LTS',    85.3, 88.7, 71.5, 'Online'),
(4,  'BRSP-PROD-DB01',   1, 'Production',  'Windows Server 2022', 45.2, 92.1, 78.3, 'Online'),
(5,  'BRSP-PROD-DB02',   1, 'Production',  'Windows Server 2022', 38.7, 89.5, 75.8, 'Online'),
-- São Paulo - Staging
(6,  'BRSP-STG-WEB01',   1, 'Staging',     'Ubuntu 22.04 LTS',    32.1, 45.6, 38.2, 'Online'),
(7,  'BRSP-STG-APP01',   1, 'Staging',     'Ubuntu 22.04 LTS',    28.5, 41.2, 35.0, 'Online'),
-- Rio de Janeiro - Production
(8,  'BRRJ-PROD-WEB01',  2, 'Production',  'Windows Server 2022', 65.8, 72.4, 58.9, 'Online'),
(9,  'BRRJ-PROD-APP01',  2, 'Production',  'Ubuntu 22.04 LTS',    78.2, 82.1, 67.3, 'Online'),
(10, 'BRRJ-PROD-DB01',   2, 'Production',  'Windows Server 2022', 52.3, 91.8, 82.1, 'Online'),
-- Ashburn - Production
(11, 'USVA-PROD-WEB01',  3, 'Production',  'Ubuntu 22.04 LTS',    55.2, 63.7, 48.5, 'Online'),
(12, 'USVA-PROD-WEB02',  3, 'Production',  'Ubuntu 22.04 LTS',    58.9, 67.2, 51.3, 'Online'),
(13, 'USVA-PROD-APP01',  3, 'Production',  'Ubuntu 22.04 LTS',    71.4, 76.8, 59.2, 'Online'),
(14, 'USVA-PROD-DB01',   3, 'Production',  'Windows Server 2022', 42.8, 88.3, 73.6, 'Online'),
(15, 'USVA-PROD-K8S01',  3, 'Production',  'Ubuntu 22.04 LTS',    82.1, 79.5, 55.2, 'Online'),
-- Frankfurt - Production
(16, 'DEFR-PROD-WEB01',  4, 'Production',  'Ubuntu 22.04 LTS',    61.3, 69.8, 52.7, 'Online'),
(17, 'DEFR-PROD-APP01',  4, 'Production',  'Ubuntu 22.04 LTS',    74.6, 80.2, 64.1, 'Online'),
(18, 'DEFR-PROD-DB01',   4, 'Production',  'Windows Server 2022', 48.5, 90.2, 79.8, 'Online'),
-- Tokyo - Production
(19, 'JPTK-PROD-WEB01',  5, 'Production',  'Ubuntu 22.04 LTS',    59.7, 68.3, 49.1, 'Online'),
(20, 'JPTK-PROD-APP01',  5, 'Production',  'Ubuntu 22.04 LTS',    76.8, 82.5, 63.8, 'Online'),
(21, 'JPTK-PROD-DB01',   5, 'Production',  'Windows Server 2022', 44.1, 87.9, 76.5, 'Online'),
-- Campinas - Development
(22, 'BRCP-DEV-WEB01',   6, 'Development', 'Ubuntu 22.04 LTS',    15.3, 28.7, 22.1, 'Online'),
(23, 'BRCP-DEV-APP01',   6, 'Development', 'Ubuntu 22.04 LTS',    22.8, 35.4, 28.6, 'Online'),
(24, 'BRCP-DEV-DB01',    6, 'Development', 'Windows Server 2022', 18.5, 42.3, 31.2, 'Online'),
-- London - Production
(25, 'GBLN-PROD-WEB01',  7, 'Production',  'Ubuntu 22.04 LTS',    63.5, 71.2, 55.8, 'Online'),
(26, 'GBLN-PROD-APP01',  7, 'Production',  'Ubuntu 22.04 LTS',    69.8, 77.4, 61.3, 'Online'),
(27, 'GBLN-PROD-DB01',   7, 'Production',  'Windows Server 2022', 47.2, 89.6, 77.2, 'Online'),
-- Mumbai - Production
(28, 'INMB-PROD-WEB01',  8, 'Production',  'Ubuntu 22.04 LTS',    57.1, 65.8, 47.3, 'Online'),
(29, 'INMB-PROD-APP01',  8, 'Production',  'Ubuntu 22.04 LTS',    73.5, 79.1, 62.5, 'Online'),
(30, 'INMB-PROD-DB01',   8, 'Production',  'Windows Server 2022', 51.8, 90.7, 80.4, 'Online'),
-- Servidores com problemas (para demo de insights)
(31, 'BRSP-PROD-APP02',  1, 'Production',  'Ubuntu 22.04 LTS',    97.2, 95.8, 88.1, 'Online'),   -- CPU/Memory crítico
(32, 'BRRJ-PROD-WEB02',  2, 'Production',  'Windows Server 2022', 12.3, 15.7, 98.5, 'Online'),   -- Disco cheio
(33, 'USVA-PROD-APP02',  3, 'Production',  'Ubuntu 22.04 LTS',     0.0,  0.0,  0.0, 'Offline'),  -- Offline
(34, 'DEFR-PROD-WEB02',  4, 'Production',  'Ubuntu 22.04 LTS',    89.5, 91.3, 72.4, 'Online'),   -- Alto uso
(35, 'BRSP-PROD-MAINT',  1, 'Production',  'Windows Server 2022',  5.2, 12.3, 45.6, 'Maintenance'),
-- Mais Development/Staging
(36, 'BRCP-DEV-K8S01',   6, 'Development', 'Ubuntu 22.04 LTS',    35.2, 48.7, 33.5, 'Online'),
(37, 'BRSP-STG-DB01',    1, 'Staging',     'Windows Server 2022', 25.8, 55.3, 42.1, 'Online'),
(38, 'USVA-STG-WEB01',   3, 'Staging',     'Ubuntu 22.04 LTS',    30.1, 42.5, 36.8, 'Online'),
(39, 'USVA-DEV-APP01',   3, 'Development', 'Ubuntu 22.04 LTS',    19.4, 31.2, 25.7, 'Online'),
(40, 'DEFR-STG-APP01',   4, 'Staging',     'Ubuntu 22.04 LTS',    27.6, 39.8, 30.4, 'Online');
GO

-- -----------------------------------------------------------------------------
-- Incidents (~500 incidentes de Jan 2025 a Mar 2026)
-- Gerados com distribuição realista
-- -----------------------------------------------------------------------------

-- Função auxiliar para gerar incidentes com padrão realista
-- Severidade: Critical(10%), High(25%), Medium(40%), Low(25%)
-- Status: Resolved(60%), Closed(25%), In Progress(10%), Open(5%)
-- Picos em dias úteis, mais incidentes no início do mês (deploy day)

DECLARE @IncidentID INT = 1;
DECLARE @CurrentDate DATE = '2025-01-01';
DECLARE @EndDate DATE = '2026-03-10';

-- Declare all loop variables outside
DECLARE @IncidentsToday INT;
DECLARE @DayOfWeek INT;
DECLARE @DayOfMonth INT;
DECLARE @i INT;
DECLARE @CategoryID INT;
DECLARE @ServerID INT;
DECLARE @SeverityRand INT;
DECLARE @StatusRand INT;
DECLARE @Severity NVARCHAR(20);
DECLARE @Status NVARCHAR(20);
DECLARE @ResTime DECIMAL(8,2);
DECLARE @AffectedUsers INT;
DECLARE @RootCause NVARCHAR(500);

WHILE @CurrentDate <= @EndDate
BEGIN
    SET @DayOfWeek = DATEPART(WEEKDAY, @CurrentDate);
    SET @DayOfMonth = DATEPART(DAY, @CurrentDate);
    
    -- Número de incidentes por dia: 0-5 (mais em weekdays, picos em deploy days)
    SET @IncidentsToday = CASE 
        WHEN @DayOfWeek IN (1, 7) THEN ABS(CHECKSUM(NEWID())) % 2          -- Weekend: 0-1
        WHEN @DayOfMonth <= 3     THEN 2 + ABS(CHECKSUM(NEWID())) % 4      -- Deploy week: 2-5
        WHEN @DayOfMonth BETWEEN 15 AND 17 THEN 2 + ABS(CHECKSUM(NEWID())) % 3  -- Mid-month: 2-4
        ELSE 1 + ABS(CHECKSUM(NEWID())) % 3                                -- Normal: 1-3
    END;

    SET @i = 0;
    WHILE @i < @IncidentsToday AND @IncidentID <= 520
    BEGIN
        SET @CategoryID = 1 + ABS(CHECKSUM(NEWID())) % 12;
        SET @ServerID = 1 + ABS(CHECKSUM(NEWID())) % 40;
        SET @SeverityRand = ABS(CHECKSUM(NEWID())) % 100;
        SET @StatusRand = ABS(CHECKSUM(NEWID())) % 100;
        
        SET @Severity = CASE
            WHEN @SeverityRand < 10 THEN 'Critical'
            WHEN @SeverityRand < 35 THEN 'High'
            WHEN @SeverityRand < 75 THEN 'Medium'
            ELSE 'Low'
        END;

        SET @Status = CASE
            WHEN @CurrentDate >= DATEADD(DAY, -7, @EndDate) AND @StatusRand < 30 THEN 'Open'
            WHEN @CurrentDate >= DATEADD(DAY, -14, @EndDate) AND @StatusRand < 20 THEN 'In Progress'
            WHEN @StatusRand < 60 THEN 'Resolved'
            WHEN @StatusRand < 85 THEN 'Closed'
            WHEN @StatusRand < 95 THEN 'In Progress'
            ELSE 'Open'
        END;

        SET @ResTime = CASE
            WHEN @Status IN ('Open') THEN NULL
            WHEN @Severity = 'Critical' THEN 0.5 + (ABS(CHECKSUM(NEWID())) % 40) / 10.0   -- 0.5 - 4.5h
            WHEN @Severity = 'High'     THEN 1.0 + (ABS(CHECKSUM(NEWID())) % 80) / 10.0   -- 1.0 - 9.0h
            WHEN @Severity = 'Medium'   THEN 2.0 + (ABS(CHECKSUM(NEWID())) % 220) / 10.0  -- 2.0 - 24h
            ELSE                              4.0 + (ABS(CHECKSUM(NEWID())) % 440) / 10.0  -- 4.0 - 48h
        END;

        SET @AffectedUsers = CASE
            WHEN @Severity = 'Critical' THEN 50 + ABS(CHECKSUM(NEWID())) % 950
            WHEN @Severity = 'High'     THEN 10 + ABS(CHECKSUM(NEWID())) % 200
            WHEN @Severity = 'Medium'   THEN 1  + ABS(CHECKSUM(NEWID())) % 50
            ELSE                              1  + ABS(CHECKSUM(NEWID())) % 10
        END;

        SET @RootCause = CASE ABS(CHECKSUM(NEWID())) % 8
            WHEN 0 THEN 'Configuration drift after deployment'
            WHEN 1 THEN 'Resource exhaustion due to traffic spike'
            WHEN 2 THEN 'Third-party service dependency failure'
            WHEN 3 THEN 'Hardware component degradation'
            WHEN 4 THEN 'Software bug in latest release'
            WHEN 5 THEN 'Network connectivity issue'
            WHEN 6 THEN 'Expired credentials/certificates'
            ELSE        'Under investigation'
        END;

        INSERT INTO Incidents (IncidentID, [Date], CategoryID, ServerID, Severity, Status, ResolutionTime, RootCause, AffectedUsers)
        VALUES (@IncidentID, @CurrentDate, @CategoryID, @ServerID, @Severity, @Status, @ResTime, @RootCause, @AffectedUsers);

        SET @IncidentID = @IncidentID + 1;
        SET @i = @i + 1;
    END;

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END;
GO

-- -----------------------------------------------------------------------------
-- Tickets (~600 tickets vinculados a incidentes e standalone)
-- -----------------------------------------------------------------------------

DECLARE @TicketID INT = 1;
DECLARE @MaxIncident INT;
SELECT @MaxIncident = MAX(IncidentID) FROM Incidents;

-- Variables used inside the loop (declared once)
DECLARE @TeamID INT;
DECLARE @CatID INT;
DECLARE @Sev NVARCHAR(20);
DECLARE @IncDate DATE;
DECLARE @IncResTime DECIMAL(8,2);
DECLARE @Priority NVARCHAR(20);
DECLARE @SLA DECIMAL(8,2);
DECLARE @Resolved DECIMAL(8,2);
DECLARE @Channel NVARCHAR(50);
DECLARE @Rating INT;

-- Tickets vinculados a incidentes (1 ticket por incidente)
DECLARE @IncID INT = 1;
WHILE @IncID <= @MaxIncident
BEGIN
    SELECT @CatID = CategoryID FROM Incidents WHERE IncidentID = @IncID;

    SET @TeamID = CASE @CatID
        WHEN 1  THEN 2    -- Server Down → SysAdmin
        WHEN 2  THEN 2    -- High CPU → SysAdmin
        WHEN 3  THEN 6    -- Memory Leak → DevOps
        WHEN 4  THEN 2    -- Disk Full → SysAdmin
        WHEN 5  THEN 4    -- Network Latency → Network
        WHEN 6  THEN 4    -- DNS Failure → Network
        WHEN 7  THEN 5    -- Certificate Expired → Security
        WHEN 8  THEN 5    -- Unauthorized Access → Security
        WHEN 9  THEN 3    -- Backup Failure → DBA
        WHEN 10 THEN 3    -- Database Timeout → DBA
        WHEN 11 THEN 6    -- Application Error → DevOps
        ELSE         6    -- Deployment Failure → DevOps
    END;

    SELECT @Sev = Severity, @IncDate = [Date], @IncResTime = ResolutionTime
    FROM Incidents WHERE IncidentID = @IncID;

    SET @Priority = CASE @Sev
        WHEN 'Critical' THEN 'P1'
        WHEN 'High'     THEN 'P2'
        WHEN 'Medium'   THEN 'P3'
        ELSE                  'P4'
    END;

    SET @SLA = CASE @Priority
        WHEN 'P1' THEN 4.0
        WHEN 'P2' THEN 8.0
        WHEN 'P3' THEN 24.0
        ELSE           48.0
    END;

    -- Resolved time: baseado no incidente, com variação
    SET @Resolved = CASE
        WHEN @IncResTime IS NULL THEN NULL
        ELSE @IncResTime + (ABS(CHECKSUM(NEWID())) % 20 - 10) / 10.0
    END;
    IF @Resolved IS NOT NULL AND @Resolved < 0.2 SET @Resolved = 0.2;

    SET @Channel = CASE ABS(CHECKSUM(NEWID())) % 4
        WHEN 0 THEN 'Portal'
        WHEN 1 THEN 'Email'
        WHEN 2 THEN 'Phone'
        ELSE        'Chat'
    END;

    SET @Rating = CASE
        WHEN @Resolved IS NULL THEN NULL
        WHEN @Resolved <= @SLA THEN 3 + ABS(CHECKSUM(NEWID())) % 3  -- Met SLA: 3-5
        ELSE 1 + ABS(CHECKSUM(NEWID())) % 3                          -- Missed SLA: 1-3
    END;

    INSERT INTO Tickets (TicketID, IncidentID, TeamID, [Date], Priority, SLA_Hours, ResolvedInHours, Channel, CustomerRating)
    VALUES (@TicketID, @IncID, @TeamID, @IncDate, @Priority, @SLA, @Resolved, @Channel, @Rating);

    SET @TicketID = @TicketID + 1;
    SET @IncID = @IncID + 1;
END;
GO

-- Tickets standalone (sem incidente vinculado - solicitações gerais)
DECLARE @StandaloneID INT;
SELECT @StandaloneID = MAX(TicketID) + 1 FROM Tickets;
DECLARE @StandaloneEnd INT = @StandaloneID + 100;
DECLARE @StDate DATE = '2025-01-01';

WHILE @StandaloneID <= @StandaloneEnd
BEGIN
    SET @StDate = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 435, '2025-01-01');
    
    INSERT INTO Tickets (TicketID, IncidentID, TeamID, [Date], Priority, SLA_Hours, ResolvedInHours, Channel, CustomerRating)
    VALUES (
        @StandaloneID,
        NULL,
        1 + ABS(CHECKSUM(NEWID())) % 8,
        @StDate,
        CASE ABS(CHECKSUM(NEWID())) % 4 WHEN 0 THEN 'P2' WHEN 1 THEN 'P3' WHEN 2 THEN 'P3' ELSE 'P4' END,
        CASE ABS(CHECKSUM(NEWID())) % 3 WHEN 0 THEN 8.0 WHEN 1 THEN 24.0 ELSE 48.0 END,
        1.0 + (ABS(CHECKSUM(NEWID())) % 200) / 10.0,
        CASE ABS(CHECKSUM(NEWID())) % 4 WHEN 0 THEN 'Portal' WHEN 1 THEN 'Email' WHEN 2 THEN 'Phone' ELSE 'Chat' END,
        1 + ABS(CHECKSUM(NEWID())) % 5
    );

    SET @StandaloneID = @StandaloneID + 1;
END;
GO

DECLARE @cnt INT;

PRINT 'Dados de exemplo inseridos com sucesso!';
PRINT 'Resumo:';

SELECT @cnt = COUNT(*) FROM Locations;
PRINT '  - Locations: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Categories;
PRINT '  - Categories: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Teams;
PRINT '  - Teams: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Servers;
PRINT '  - Servers: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Incidents;
PRINT '  - Incidents: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Tickets;
PRINT '  - Tickets: ' + CAST(@cnt AS VARCHAR);
SELECT @cnt = COUNT(*) FROM Calendar;
PRINT '  - Calendar: ' + CAST(@cnt AS VARCHAR);
GO
