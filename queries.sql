-- ============================================================
-- Advanced SQL Queries, CTEs & Window Functions
-- Database: saas_management
-- MySQL Version: 8.0.46
--
-- This script contains 14 advanced analytical SQL queries.
-- Run this script after selecting the database:
-- USE saas_management;
--
-- Expected outputs are documented below each query as comments.
-- ============================================================

USE saas_management;

-- ------------------------------------------------------------
-- Query 1: CTE
-- Business question: How many users belong to each tenant?
-- ------------------------------------------------------------
WITH TenantUsers AS (
    SELECT tenant_id, COUNT(*) AS total_users
    FROM users
    GROUP BY tenant_id
)
SELECT
    t.tenant_name,
    tu.total_users
FROM tenants t
JOIN TenantUsers tu ON t.tenant_id = tu.tenant_id;

-- Expected output:
-- Tech Solutions | 2
-- Smart Services | 2
-- Digital World  | 2


-- ------------------------------------------------------------
-- Query 2: Multiple CTEs
-- Business question: How many users and projects does each tenant have?
-- ------------------------------------------------------------
WITH UserCount AS (
    SELECT tenant_id, COUNT(*) AS total_users
    FROM users
    GROUP BY tenant_id
),
ProjectCount AS (
    SELECT tenant_id, COUNT(*) AS total_projects
    FROM projects
    GROUP BY tenant_id
)
SELECT
    t.tenant_name,
    COALESCE(u.total_users, 0) AS total_users,
    COALESCE(p.total_projects, 0) AS total_projects
FROM tenants t
LEFT JOIN UserCount u ON t.tenant_id = u.tenant_id
LEFT JOIN ProjectCount p ON t.tenant_id = p.tenant_id;

-- Expected output:
-- Tech Solutions | 2 users | 2 projects
-- Smart Services | 2 users | 1 project
-- Digital World  | 2 users | 1 project


-- ------------------------------------------------------------
-- Query 3: ROW_NUMBER()
-- Business question: Number projects separately within each tenant.
-- ------------------------------------------------------------
SELECT
    project_name,
    tenant_id,
    status,
    ROW_NUMBER() OVER (
        PARTITION BY tenant_id
        ORDER BY project_id
    ) AS row_num
FROM projects;

-- Expected output:
-- Website Development | 1 | active    | 1
-- Mobile Application  | 1 | planned   | 2
-- Billing System      | 2 | active    | 1
-- Employee Portal     | 3 | completed | 1


-- ------------------------------------------------------------
-- Query 4: RANK()
-- Business question: Rank tenants according to their project count.
-- ------------------------------------------------------------
WITH ProjectCount AS (
    SELECT tenant_id, COUNT(*) AS total_projects
    FROM projects
    GROUP BY tenant_id
)
SELECT
    t.tenant_name,
    p.total_projects,
    RANK() OVER (ORDER BY p.total_projects DESC) AS project_rank
FROM tenants t
JOIN ProjectCount p ON t.tenant_id = p.tenant_id;

-- Expected output:
-- Tech Solutions | 2 | 1
-- Smart Services | 1 | 2
-- Digital World  | 1 | 2


-- ------------------------------------------------------------
-- Query 5: DENSE_RANK()
-- Business question: Rank users according to their assigned task count.
-- ------------------------------------------------------------
WITH UserTasks AS (
    SELECT
        u.user_id,
        u.user_name,
        COUNT(t.task_id) AS total_tasks
    FROM users u
    LEFT JOIN tasks t ON u.user_id = t.assigned_to
    GROUP BY u.user_id, u.user_name
)
SELECT
    user_name,
    total_tasks,
    DENSE_RANK() OVER (ORDER BY total_tasks DESC) AS task_rank
FROM UserTasks;

-- Expected output:
-- Arun    | 3 | 1
-- Priya   | 2 | 2
-- Karthik | 1 | 3
-- Divya   | 1 | 3
-- Rahul   | 1 | 3
-- Sneha   | 0 | 4


-- ------------------------------------------------------------
-- Query 6: LAG()
-- Business question: Compare each subscription amount with the previous one.
-- ------------------------------------------------------------
SELECT
    t.tenant_name,
    s.amount,
    LAG(s.amount) OVER (ORDER BY s.subscription_id) AS previous_amount
FROM subscriptions s
JOIN tenants t ON s.tenant_id = t.tenant_id;

-- Expected output:
-- Tech Solutions | 9999.00 | NULL
-- Smart Services | 4999.00 | 9999.00
-- Digital World  | 1999.00 | 4999.00


-- ------------------------------------------------------------
-- Query 7: LEAD()
-- Business question: Display the next subscription amount for comparison.
-- ------------------------------------------------------------
SELECT
    t.tenant_name,
    s.amount,
    LEAD(s.amount) OVER (ORDER BY s.subscription_id) AS next_amount
FROM subscriptions s
JOIN tenants t ON s.tenant_id = t.tenant_id;

-- Expected output:
-- Tech Solutions | 9999.00 | 4999.00
-- Smart Services | 4999.00 | 1999.00
-- Digital World  | 1999.00 | NULL


-- ------------------------------------------------------------
-- Query 8: Running total with OVER (PARTITION BY)
-- Business question: Calculate the running task count within each project.
-- ------------------------------------------------------------
SELECT
    project_id,
    task_title,
    status,
    COUNT(*) OVER (
        PARTITION BY project_id
        ORDER BY task_id
    ) AS running_task_count
FROM tasks;

-- Expected output:
-- Project 1: Design Homepage (1), Develop Login Page (2),
--            Connect Database (3)
-- Project 2: Design Mobile UI (1), Develop App Features (2)
-- Project 3: Create Billing Module (1), Test Payment System (2)
-- Project 4: Develop Employee Dashboard (1)


-- ------------------------------------------------------------
-- Query 9: INNER JOIN
-- Business question: Display users along with their assigned roles.
-- ------------------------------------------------------------
SELECT
    u.user_name,
    r.role_name,
    ur.assigned_at
FROM users u
INNER JOIN user_roles ur ON u.user_id = ur.user_id
INNER JOIN roles r ON ur.role_id = r.role_id
ORDER BY u.user_id, ur.role_id;

-- Expected output:
-- Arun    | Admin
-- Arun    | Manager
-- Priya   | Employee
-- Karthik | Admin
-- Divya   | Manager
-- Rahul   | Employee
-- Sneha   | Employee


-- ------------------------------------------------------------
-- Query 10: LEFT JOIN
-- Business question: Display all projects and their tasks, if any.
-- ------------------------------------------------------------
SELECT
    p.project_name,
    t.task_title,
    t.status AS task_status
FROM projects p
LEFT JOIN tasks t ON p.project_id = t.project_id
ORDER BY p.project_id, t.task_id;

-- Expected output:
-- Website Development | Design Homepage
-- Website Development | Develop Login Page
-- Website Development | Connect Database
-- Mobile Application  | Design Mobile UI
-- Mobile Application  | Develop App Features
-- Billing System      | Create Billing Module
-- Billing System      | Test Payment System
-- Employee Portal     | Develop Employee Dashboard


-- ------------------------------------------------------------
-- Query 11: FULL OUTER JOIN equivalent in MySQL
-- Business question: Display all users and profiles, including unmatched rows.
-- MySQL does not directly support FULL OUTER JOIN. Combine LEFT JOIN
-- with the unmatched rows from RIGHT JOIN using UNION ALL.
-- ------------------------------------------------------------
SELECT
    u.user_id,
    u.user_name,
    up.profile_id
FROM users u
LEFT JOIN user_profiles up ON u.user_id = up.user_id

UNION ALL

SELECT
    u.user_id,
    u.user_name,
    up.profile_id
FROM users u
RIGHT JOIN user_profiles up ON u.user_id = up.user_id
WHERE u.user_id IS NULL;

-- Expected output:
-- Six matching user/profile rows (user IDs 1 through 6).
-- No unmatched rows are present in the supplied data.


-- ------------------------------------------------------------
-- Query 12: Nested subquery
-- Business question: Find tenants with more projects than the average.
-- ------------------------------------------------------------
SELECT
    tenant_name,
    tenant_id
FROM tenants
WHERE tenant_id IN (
    SELECT tenant_id
    FROM projects
    GROUP BY tenant_id
    HAVING COUNT(*) > (
        SELECT AVG(project_count)
        FROM (
            SELECT COUNT(*) AS project_count
            FROM projects
            GROUP BY tenant_id
        ) AS project_average
    )
);

-- Expected output:
-- Tech Solutions | 1


-- ------------------------------------------------------------
-- Query 13: Aggregation
-- Business question: Count tasks in each status.
-- ------------------------------------------------------------
SELECT
    status,
    COUNT(*) AS total_tasks
FROM tasks
GROUP BY status
ORDER BY total_tasks DESC, status;

-- Expected output:
-- done        | 3
-- in_progress | 3
-- todo        | 2


-- ------------------------------------------------------------
-- Query 14: CTE + Window Function
-- Business question: Rank tenants by the number of tasks in their projects.
-- ------------------------------------------------------------
WITH TenantTasks AS (
    SELECT
        t.tenant_id,
        t.tenant_name,
        COUNT(ts.task_id) AS total_tasks
    FROM tenants t
    JOIN projects p ON t.tenant_id = p.tenant_id
    LEFT JOIN tasks ts ON p.project_id = ts.project_id
    GROUP BY t.tenant_id, t.tenant_name
)
SELECT
    tenant_name,
    total_tasks,
    DENSE_RANK() OVER (ORDER BY total_tasks DESC) AS tenant_rank
FROM TenantTasks;

-- Expected output:
-- Tech Solutions | 5 | 1
-- Smart Services | 2 | 2
-- Digital World  | 1 | 3

-- End of Advanced SQL assignment.
