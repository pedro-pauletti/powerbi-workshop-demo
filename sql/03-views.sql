-- =============================================================================
-- Power BI Workshop - Views Auxiliares para Power BI
-- Facilitam a conexão e uso no Power BI Desktop
-- =============================================================================

-- -----------------------------------------------------------------------------
-- View: Incidents detalhada (desnormalizada para fácil uso no Power BI)
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_IncidentDetails AS
SELECT
    i.IncidentID,
    i.[Date],
    c.CategoryName,
    c.CategoryGroup,
    s.ServerName,
    s.Environment,
    l.LocationName,
    l.City,
    l.Country,
    l.Region,
    i.Severity,
    i.Status,
    i.ResolutionTime AS ResolutionTimeHours,
    i.RootCause,
    i.AffectedUsers,
    -- Classificação de tempo de resolução
    CASE
        WHEN i.ResolutionTime IS NULL THEN 'Pending'
        WHEN i.ResolutionTime <= 1    THEN '< 1 hour'
        WHEN i.ResolutionTime <= 4    THEN '1-4 hours'
        WHEN i.ResolutionTime <= 8    THEN '4-8 hours'
        WHEN i.ResolutionTime <= 24   THEN '8-24 hours'
        ELSE '> 24 hours'
    END AS ResolutionBucket,
    -- Flag de severidade crítica
    CASE WHEN i.Severity IN ('Critical', 'High') THEN 1 ELSE 0 END AS IsCriticalOrHigh
FROM Incidents i
    INNER JOIN Categories c ON i.CategoryID = c.CategoryID
    LEFT JOIN Servers s ON i.ServerID = s.ServerID
    LEFT JOIN Locations l ON s.LocationID = l.LocationID;
GO

-- -----------------------------------------------------------------------------
-- View: Ticket Performance (para análise de SLA)
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_TicketPerformance AS
SELECT
    t.TicketID,
    t.[Date],
    t.Priority,
    tm.TeamName,
    tm.Department,
    t.SLA_Hours,
    t.ResolvedInHours,
    t.SLA_Met,
    t.Channel,
    t.CustomerRating,
    -- Variação em relação ao SLA
    CASE 
        WHEN t.ResolvedInHours IS NULL THEN NULL
        ELSE t.ResolvedInHours - t.SLA_Hours 
    END AS SLA_Delta_Hours,
    -- Tem incidente vinculado?
    CASE WHEN t.IncidentID IS NOT NULL THEN 'Incident-Related' ELSE 'Service Request' END AS TicketType,
    -- Incidente vinculado
    i.Severity AS IncidentSeverity,
    i.Status AS IncidentStatus
FROM Tickets t
    INNER JOIN Teams tm ON t.TeamID = tm.TeamID
    LEFT JOIN Incidents i ON t.IncidentID = i.IncidentID;
GO

-- -----------------------------------------------------------------------------
-- View: Server Health Summary
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_ServerHealth AS
SELECT
    s.ServerID,
    s.ServerName,
    s.Environment,
    s.OperatingSystem,
    s.CPUUsage,
    s.MemoryUsage,
    s.DiskUsage,
    s.Status,
    l.LocationName,
    l.City,
    l.Country,
    l.Region,
    l.Latitude,
    l.Longitude,
    -- Health Score (0-100, higher = healthier)
    CASE
        WHEN s.Status = 'Offline' THEN 0
        WHEN s.Status = 'Maintenance' THEN 50
        ELSE CAST(
            100 
            - (CASE WHEN s.CPUUsage > 80 THEN (s.CPUUsage - 80) * 1.5 ELSE 0 END)
            - (CASE WHEN s.MemoryUsage > 85 THEN (s.MemoryUsage - 85) * 1.5 ELSE 0 END)
            - (CASE WHEN s.DiskUsage > 80 THEN (s.DiskUsage - 80) * 2.0 ELSE 0 END)
        AS DECIMAL(5,1))
    END AS HealthScore,
    -- Alert Level
    CASE
        WHEN s.Status = 'Offline' THEN 'Critical'
        WHEN s.Status = 'Maintenance' THEN 'Warning'
        WHEN s.CPUUsage > 90 OR s.MemoryUsage > 90 OR s.DiskUsage > 90 THEN 'Critical'
        WHEN s.CPUUsage > 80 OR s.MemoryUsage > 85 OR s.DiskUsage > 80 THEN 'Warning'
        ELSE 'Healthy'
    END AS AlertLevel,
    -- Contagem de incidentes recentes (últimos 30 dias)
    (SELECT COUNT(*) FROM Incidents i 
     WHERE i.ServerID = s.ServerID 
     AND i.[Date] >= DATEADD(DAY, -30, GETDATE())) AS RecentIncidentCount
FROM Servers s
    INNER JOIN Locations l ON s.LocationID = l.LocationID;
GO

-- -----------------------------------------------------------------------------
-- View: KPI Summary (para cards de KPI no dashboard)
-- -----------------------------------------------------------------------------
CREATE OR ALTER VIEW vw_KPISummary AS
SELECT
    (SELECT COUNT(*) FROM Incidents) AS TotalIncidents,
    (SELECT COUNT(*) FROM Incidents WHERE Status = 'Open') AS OpenIncidents,
    (SELECT AVG(ResolutionTime) FROM Incidents WHERE ResolutionTime IS NOT NULL) AS AvgResolutionTime,
    (SELECT COUNT(*) FROM Incidents WHERE Severity = 'Critical') AS CriticalIncidents,
    (SELECT CAST(SUM(CAST(SLA_Met AS INT)) * 100.0 / COUNT(*) AS DECIMAL(5,1)) FROM Tickets WHERE ResolvedInHours IS NOT NULL) AS SLA_Compliance_Pct,
    (SELECT AVG(CAST(CustomerRating AS DECIMAL(3,1))) FROM Tickets WHERE CustomerRating IS NOT NULL) AS AvgCustomerRating,
    (SELECT COUNT(*) FROM Servers WHERE Status = 'Online') AS OnlineServers,
    (SELECT COUNT(*) FROM Servers) AS TotalServers;
GO

PRINT 'Views criadas com sucesso!';
GO
