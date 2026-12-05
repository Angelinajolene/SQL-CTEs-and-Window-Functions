# Advanced SQL Queries, CTEs & Window Functions

## Project Overview

This project demonstrates advanced analytical SQL queries using the
`saas_management` database. It uses Common Table Expressions (CTEs),
window functions, joins, subqueries, and aggregate functions to answer
business questions about tenants, users, projects, tasks, roles, and
subscriptions.

## Database Details

-   **Database:** `saas_management`
-   **Database engine:** MySQL
-   **MySQL version used:** 8.0.46

## Tables Used

The database contains the following eight tables:

  Table             Purpose
  ----------------- ----------------------------------------------------------
  `tenants`         Stores tenant/company information
  `users`           Stores users belonging to tenants
  `user_profiles`   Stores user profile information
  `roles`           Stores available user roles
  `user_roles`      Maps users to their assigned roles
  `subscriptions`   Stores tenant subscription details
  `projects`        Stores projects created by tenants
  `tasks`           Stores tasks belonging to projects and assigned to users

## SQL Concepts Covered

The `queries.sql` file contains 14 analytical queries covering:

1.  CTE using the `WITH` clause
2.  Multiple CTEs
3.  `ROW_NUMBER()`
4.  `RANK()`
5.  `DENSE_RANK()`
6.  `LAG()`
7.  `LEAD()`
8.  Running counts using `OVER (PARTITION BY)`
9.  `INNER JOIN`
10. `LEFT JOIN`
11. Full outer join equivalent using `LEFT JOIN`, `RIGHT JOIN`, and
    `UNION ALL`
12. Nested subqueries
13. Aggregate functions with `GROUP BY`
14. Combining CTEs and window functions

Each query includes an SQL comment describing the business question it
answers. Expected output notes are included in the SQL script.

## How to Run

1.  Install and open MySQL 8.0 or later.

2.  Open the MySQL command-line client or a MySQL query editor.

3.  Select the project database:

    ``` sql
    USE saas_management;
    ```

4.  Open `queries.sql`.

5.  Execute the queries one at a time, or run the complete script in a
    SQL editor that supports executing SQL files.

6.  Review the result sets returned by each query.

> Note: MySQL does not directly support `FULL OUTER JOIN`. Query 11
> demonstrates the equivalent result by combining a left join with
> unmatched rows from a right join using `UNION ALL`.

## Files in This Repository

  -----------------------------------------------------------------------
  File                                Description
  ----------------------------------- -----------------------------------
  `queries.sql`                       Contains the 14 advanced SQL
                                      queries and expected output notes

  `README.md`                         Project overview, concepts covered,
                                      and execution instructions
  -----------------------------------------------------------------------

## Deliverable

The main deliverable for this task is the `queries.sql` script
containing the advanced analytical SQL queries.
