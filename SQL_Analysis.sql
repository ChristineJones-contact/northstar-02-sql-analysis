-- NORTHSTAR WORKFLOW
--November Support Operations Analysis
--Project 02 Release A

--Reporting Period: November 1-30, 2026
--Reporting Snapshot: November 30, 2026, 23:59 UTC

--PURPOSE: 
	--Evaluate support operations, identify resolution delays, and investigate potential contributing factors.

--BUSINESS RULES: 
	--High Priority Target: 8 hours
	--Normal Priority Target: 48 hours
	--Low Priority Target: 72 hours

	--Resolution duration is measured in elapsed hours. 
	--Unresolved tickets are excluded from resolution calculations.

--Q01: Overall ticket volume and resolution status
--Establish total, resolved, and unresolved ticket counts for the November reporting period.

SELECT 
	COUNT(*) AS Ticket_Volume, 
	Status
	FROM Tickets
	GROUP BY Status;

--Q02: Missed resolution targets by priority
--Evaluate each resolved ticket against its priority-specific resolution target.
--Missed target rate is calculated using the total number of resolved tickets within each priority group.

SELECT 
	Priority,
     CASE
		WHEN Priority = 'High' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 8
            THEN 'Late'
        WHEN Priority = 'Normal' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 48
            THEN 'Late'
        WHEN Priority = 'Low' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 72
            THEN 'Late'
        ELSE 'On Time'
    END AS Target_Result,
	COUNT(*) AS Ticket_Count
FROM Tickets 
WHERE Tickets.Resolved_UTC IS NOT NULL
GROUP BY Priority, Target_Result
ORDER BY Priority, Target_Result;

--Q03: Resolution performance by system
--Join Tickets and Systems using System_ID to compare average resolution hours and missed target rates 
--across affected systems.

SELECT
    Systems.System_Name,
    COUNT(*) AS Resolved_Tickets,
    ROUND(AVG((julianday(Resolved_UTC) -
        julianday(Created_UTC)) * 24), 2) AS Avg_Resolution_Hours,
    SUM(CASE
        WHEN Priority = 'High' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 8
            THEN 1
        WHEN Priority = 'Normal' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 48
            THEN 1
        WHEN Priority = 'Low' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 72
            THEN 1
        ELSE 0
    END) AS Missed_Target_Count
FROM Tickets
JOIN Systems 
    ON Tickets.System_ID = Systems.System_ID
WHERE Resolved_UTC IS NOT NULL
GROUP BY Systems.System_Name;

--Q04: Average elapsed time by workflow stage
--Identify where elapsed time accumulates during the ticket resolution process.
--Establish overall averages for comparison across systems. 

SELECT
    ROUND(AVG((julianday(Triaged_UTC) -
        julianday(Created_UTC)) * 24), 2) AS Intake_Time,
    ROUND(AVG((julianday(Work_Started_UTC) -
        julianday(Triaged_UTC)) * 24), 2) AS Initial_Queue,
    ROUND(AVG((julianday(Resolved_UTC) -
        julianday(Work_Started_UTC)) * 24), 2) AS After_Work_Started
FROM Tickets
WHERE Resolved_UTC IS NOT NULL;

--Q05: Average elapsed time by workflow stage and system
--Compare elapsed time at each workflow stage across systems to identify where resolution delays accumulate.
--Resolved tickets only.

SELECT Systems.System_Name,
ROUND(AVG((julianday(Triaged_UTC)-julianday(Created_UTC))*24), 2) AS Intake_Time,  
ROUND(AVG((julianday(Work_Started_UTC)-julianday(Triaged_UTC))*24), 2) AS Initial_Queue, 
ROUND(AVG((julianday(Resolved_UTC)-julianday(Work_Started_UTC))*24), 2) AS After_Work_Started
FROM Tickets 
JOIN Systems ON Tickets.System_ID=Systems.System_ID 
WHERE Tickets.Resolved_UTC IS NOT NULL 
GROUP BY System_Name;

--Q06: Resolution hours by handoff count
--Investigate whether handoff frequency is associated with longer resolution times.
--Calculate handoffs at the individual ticket level before aggregation to prevent duplication from assignment history.
--Exclude the initial assignment from the handoff count.
--LEFT JOIN retains tickets without assignment records.
--Resolved tickets only.

WITH Ticket_Handoffs AS (
    SELECT
        Tickets.Ticket_ID,
        CASE
            WHEN COUNT(Assignment_ID) > 0
            THEN COUNT(Assignment_ID) - 1
            ELSE 0
        END AS Handoff_Count,
        (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24
            AS Resolution_Hours
    FROM Tickets
    LEFT JOIN Assignments
        ON Tickets.Ticket_ID = Assignments.Ticket_ID
    WHERE Resolved_UTC IS NOT NULL 
    GROUP BY Tickets.Ticket_ID
)

SELECT
    Handoff_Count,
    COUNT(*) AS Resolved_Tickets,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours
FROM Ticket_Handoffs
GROUP BY Handoff_Count
ORDER BY Handoff_Count;

--Q07: SyncBridge resolution hours by handoff count
--Apply the same handoff calculations to SyncBridge tickets to determine whether handoff patterns differ from 
--overall results.
--System_ID = 'SY03' isolates SyncBridge tickets 

WITH Ticket_Handoffs AS (
    SELECT
        Tickets.Ticket_ID,
        CASE
            WHEN COUNT(Assignment_ID) > 0
            THEN COUNT(Assignment_ID) - 1
            ELSE 0
        END AS Handoff_Count,
        (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24
            AS Resolution_Hours
    FROM Tickets
    LEFT JOIN Assignments
        ON Tickets.Ticket_ID = Assignments.Ticket_ID
    WHERE Resolved_UTC IS NOT NULL 
		AND Tickets.System_ID='SY03'
    GROUP BY Tickets.Ticket_ID
)

SELECT
    Handoff_Count,
    COUNT(*) AS Resolved_Tickets,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours
FROM Ticket_Handoffs
GROUP BY Handoff_Count
ORDER BY Handoff_Count;

--Q08: Intake completeness and resolution outcomes
-- Compare average resolution hours, average handoff count, and missed target rates across intake completeness groups.
-- Calculate metrics per ticket before grouping to prevent multiple assignments from inflating results.
-- Retain Unknown as a separate intake completeness category.
-- Missed target rate uses resolved tickets within each group.

WITH Ticket_Metrics AS (
	SELECT 
		Intake_Completeness, 
		Tickets.Ticket_ID,
		(julianday(Resolved_UTC)-julianday(Created_UTC))*24
			AS Resolution_Hours,
		CASE
            WHEN COUNT(Assignment_ID) > 0
            THEN COUNT(Assignment_ID) - 1
            ELSE 0
        END AS Handoff_Count,
		CASE
        WHEN Priority = 'High' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 8
            THEN 1
        WHEN Priority = 'Normal' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 48
            THEN 1
        WHEN Priority = 'Low' AND
            (julianday(Resolved_UTC) - julianday(Created_UTC)) * 24 > 72
            THEN 1
        ELSE 0
    END AS Missed_Target
FROM Tickets 
LEFT JOIN Assignments 
	ON Tickets.Ticket_ID = Assignments.Ticket_ID 
WHERE Tickets.Resolved_UTC IS NOT NULL
GROUP BY Tickets.Ticket_ID
)

SELECT
    Intake_Completeness,
	COUNT(*) AS Resolved_Tickets,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours,
    ROUND(AVG(Handoff_Count), 2) AS Avg_Handoff_Count,
    ROUND(AVG(Missed_Target) * 100, 2) AS Missed_Target_Percentage
FROM Ticket_Metrics
GROUP BY Intake_Completeness;

--END OF ANALYSIS