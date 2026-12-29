# Gate 2 Evidence — Engine 1 Data and Integrity

**Project:** Tourist Place Search and Ranking System  
**Theme:** Search and Ranking System  
**Engine:** Engine 1 — Data and Integrity  
**Owner:** Shrilakshmi G.S

This sheet lists evidence for the database-engine portion of Gate 2. It does not claim evidence for another engine.

| Gate 2 item | Engine 1 evidence | Result / status |
|---|---|---|
| System architecture and Engine 1 responsibility | `README.md` and `diagrams/TO_BE_Workflow.md` describe the database layer and its hand-off to the project. | Database responsibility and data flow documented. |
| Data model and constraints | `database_queries.sql` and `documentation/DATABASE_DOCUMENTATION.md` define the category and tourist-place tables, keys, relationships, ranking configuration, and integrity rules. | Schema and constraints documented. Attach a MySQL Workbench EER screenshot if a visual ER diagram is required by the examiner. |
| Database interface for the project | `backend_db_connection.js` and the README describe the database connection and catalog/ranking configuration reads. | Engine 1 data access contract documented. |
| Reporting queries | `MIS_reporting_validation.sql` contains dashboard, category, and itinerary report queries and states what each result row represents. | Queries prepared and validation results recorded. |
| Cleaning and integrity rules | `database_queries.sql` defines the constraints; the cleaning preview in `MIS_reporting_validation.sql` checks invalid fees, ratings, distances, statuses, blank labels, duplicates, and orphan categories. | All nine cleaning-preview counts were zero in the recorded run. |

## Files to show

- `database_queries.sql`
- `MIS_reporting_validation.sql`
- `documentation/DATABASE_DOCUMENTATION.md`
- `documentation/DATABASE_TESTING_REPORT.md`
- `README.md`
- `diagrams/TO_BE_Workflow.md`
- `backend_db_connection.js`

## Demonstration

In MySQL Workbench, show the `tourist_db1` schema, the table relationships and constraints, then run the reporting validation queries. The recorded dashboard comparison has seven matching values; category and itinerary comparison flags are also recorded in the testing report.