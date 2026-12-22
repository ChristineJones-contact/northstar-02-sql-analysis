
# Northstar 02 — Support Performance & Resolution Analysis

**Reporting Period:** November 2026  
**Tools:** SQL (SQLite), DB Browser for SQLite, Microsoft Excel, Lucidchart, Microsoft Word  
**Project Type:** Simulated business case study

## Project Context

Northstar Workflow is a fictional software company providing customer support for small businesses. Following the October support operations review, leadership requested a more detailed investigation of resolution delays, workflow efficiency, and potential contributing factors.

This project builds on Project 01 by introducing a relational database and reproducible SQL analysis using 350 fictional support tickets across five related tables.

## Business Objective

Evaluate support performance, identify where resolution delays occur, and recommend priorities for further investigation and operational improvement.

## Analysis Approach

- Cleaned and validated source data before importing it into SQLite.
- Created an entity-relationship diagram documenting table relationships, keys, and cardinality.
- Developed eight documented SQL queries to evaluate support performance.
- Used joins, conditional logic, aggregate functions, and common table expressions (CTEs).
- Calculated ticket-level metrics before aggregation to prevent duplicate counts from assignment history.
- Visualized selected query results in Excel.
- Prepared a management report communicating findings, recommendations, and limitations.

## Key Findings

- 87% of resolved High-priority tickets missed their resolution target.
- SyncBridge had the longest average resolution time (51.98 hours), with most elapsed time occurring after work began.
- Handoff frequency showed no consistent relationship with resolution time.
- Incomplete intake information was associated with longer resolution times and higher missed-target rates.

See the management report for supporting evidence and recommendations.

## Project Files

| File | Description |
| --- | --- |
| [Management Report](Management_Report.pdf) | Key findings, supporting visuals, recommendations, and limitations |
| [SQL Analysis](SQL_Analysis.sql) | Eight commented SQL queries |
| [SQLite Database](Northstar_Database.db) | Cleaned relational database containing five related tables |
| [Analysis Workbook](Analysis_Workbook.xlsx) | Query results, visualizations, metric definitions, validation, and analysis notes |
| [Entity-Relationship Diagram](Entity_Relationship_Diagram.png) | Logical data model showing keys and cardinality |
| [Business Assignment](Business_Assignment.pdf) | Simulated management request and business requirements |

## Reproducing the Analysis

1. Download the SQLite database and SQL analysis script.
2. Open the database in DB Browser for SQLite.
3. Open the SQL script in the Execute SQL tab.
4. Select and execute individual queries.
5. Compare the results with the supporting analysis workbook.

The database contains the cleaned November Release A dataset. Resolution metrics use elapsed hours and exclude unresolved tickets.

## Skills Demonstrated

- Relational databases and data modeling
- SQL joins and aggregations
- Common table expressions (CTEs)
- Conditional logic and calculated metrics
- Data cleaning and validation
- Operational performance analysis
- Data visualization
- Business reporting and recommendations

## Project Methodology and Assistance

Completed using a guided project brief and synthetic business data, with AI assistance for SQL troubleshooting, analytical feedback, and project review.

---

This project is part of the Northstar Workflow analytics portfolio series, demonstrating progressively more complex business analysis and technical skills.
