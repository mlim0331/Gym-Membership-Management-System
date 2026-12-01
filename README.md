# Gym Membership and Access Management System — Step 4 Draft

**Group 55, Team Barium — Matthew Lim and Timothy Sorisa**

## Description
This Python application-tier class connects to a MySQL gym database, selects records from all five tables, and inserts, updates, and deletes records in the CheckIns intersection table. The driver exercises each class method, including single-field and combined update variations.

## Requirements
- Python 3.10+ and MySQL database access
- Install dependency: `python -m pip install mysql-connector-python`
- Run PLSQL.sql in MySQL after importing the DDL and sample data.
- Import the team's final DDL.sql and sample records into a backed-up course database first.

## Configure and run
Set `DB_HOST` (default localhost), `DB_USER`, `DB_PASSWORD`, and `DB_NAME` in your terminal. Do not commit real credentials. Example PowerShell:

```powershell
$env:DB_HOST = 'localhost'
$env:DB_USER = 'your_username'
$env:DB_PASSWORD = 'your_password'
$env:DB_NAME = 'your_database'
python Barium_Gym_Application_Test.py | Tee-Object -FilePath CLI_OUT.txt
```

The test assumes Members 1 and 2 and GymLocations 1, 2, and 3 exist, matching the group's earlier sample data. Update the IDs if the final DDL changes. The driver creates a temporary check-in, tests updates, then deletes it; it does not intentionally modify the original sample check-ins. Verify the output and clean database state before submission.

## Expected output
Five initial SELECT result sets, a newly inserted check-in, successful update operations, and a deleted temporary check-in. The driver also executes RESET, restoring the original database schema and sample data. **CLI_OUT.txt must contain actual captured terminal output; no real database execution has been performed by ChatGPT.** 

## Final ZIP
Include updated PDF,PLSQL.sql, and DDL.sql with sample data, DML.sql, Barium_Gym_Application.py, Barium_Gym_Application_Test.py, README.md, and genuine CLI_OUT.txt. Review the final ZIP together before posting on Ed Discussion and submitting its URL to Canvas. Each teammate completes the individual reviews.

## Acknowledgments and AI usage
The project team must accurately disclose all AI assistance. OpenAI ChatGPT (GPT-6) assisted in reviewing and revising the team's Python code, driver, DML examples, and README on November 2, 2026. Timothy Sorisa supplied the initial Python application class, test driver, and sample SQL queries. Team members are responsible for reviewing, adapting, and testing the final submission. Update this statement for any other assistance.
