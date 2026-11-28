# SQL – Business Data Analysis & AI-Assisted Querying

A practical SQL Server portfolio using a fictional sales database. It demonstrates joins, aggregations, window functions, data-quality checks, reconciliation, and basic query-performance analysis.

## Files

1. `01_schema_and_sample_data.sql` – creates the `SQLDemo` database and loads synthetic data.
2. `02_joins_and_aggregations.sql` – demonstrates INNER/LEFT JOIN, GROUP BY, HAVING and revenue analysis.
3. `03_window_functions.sql` – demonstrates ROW_NUMBER, RANK, DENSE_RANK, running totals and LAG.
4. `04_data_quality_and_validation.sql` – demonstrates NULL checks, duplicate checks, reference checks and reconciliations.
5. `05_query_optimization.sql` – demonstrates indexing, execution-plan inspection and sargable date filtering.

## How to run

1. Open SQL Server Management Studio (SSMS).
2. Run `01_schema_and_sample_data.sql` first.
3. Run the remaining scripts in numerical order.
4. In `05_query_optimization.sql`, enable the actual execution plan in SSMS (`Ctrl+M`) and compare the query before and after the index is created.

## AI-assisted workflow

AI can be used to draft or explain queries, suggest alternative approaches, and help troubleshoot errors. The final SQL should always be reviewed and tested. Validate join keys, row counts, filters, NULL behaviour and output totals before relying on results.

For a portfolio submission, keep a short note alongside each query explaining the business question, the AI assistance used (if any), and how the result was independently checked.

## Data and confidentiality

All records are fictional and created solely for demonstration. No employer, customer, or confidential production data is included.

## Compatibility

Written for Microsoft SQL Server (T-SQL). Some syntax, such as `GO`, `DATEFROMPARTS` and `INCLUDE` indexes, is SQL Server-specific.
