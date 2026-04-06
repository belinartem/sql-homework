-- Задача 1
WITH RECURSIVE hierarchy AS (
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    WHERE e.EmployeeID = 1

    UNION ALL

    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    JOIN hierarchy h ON e.ManagerID = h.EmployeeID
),
project_agg AS (
    SELECT
        DepartmentID,
        STRING_AGG(ProjectName, ', ' ORDER BY ProjectName) AS ProjectNames
    FROM Projects
    GROUP BY DepartmentID
),
task_agg AS (
    SELECT
        AssignedTo AS EmployeeID,
        STRING_AGG(TaskName, ', ' ORDER BY TaskName) AS TaskNames
    FROM Tasks
    GROUP BY AssignedTo
)
SELECT
    h.EmployeeID,
    h.Name AS EmployeeName,
    h.ManagerID,
    d.DepartmentName,
    r.RoleName,
    pa.ProjectNames,
    ta.TaskNames
FROM hierarchy h
LEFT JOIN Departments d ON d.DepartmentID = h.DepartmentID
LEFT JOIN Roles r ON r.RoleID = h.RoleID
LEFT JOIN project_agg pa ON pa.DepartmentID = h.DepartmentID
LEFT JOIN task_agg ta ON ta.EmployeeID = h.EmployeeID
ORDER BY h.Name ASC;


-- Задача 2
WITH RECURSIVE hierarchy AS (
    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    WHERE e.EmployeeID = 1

    UNION ALL

    SELECT
        e.EmployeeID,
        e.Name,
        e.ManagerID,
        e.DepartmentID,
        e.RoleID
    FROM Employees e
    JOIN hierarchy h ON e.ManagerID = h.EmployeeID
),
project_agg AS (
    SELECT
        DepartmentID,
        STRING_AGG(ProjectName, ', ' ORDER BY ProjectName) AS ProjectNames
    FROM Projects
    GROUP BY DepartmentID
),
task_agg AS (
    SELECT
        AssignedTo AS EmployeeID,
        STRING_AGG(TaskName, ', ' ORDER BY TaskName) AS TaskNames,
        COUNT(*) AS TotalTasks
    FROM Tasks
    GROUP BY AssignedTo
),
direct_subordinates AS (
    SELECT
        ManagerID AS EmployeeID,
        COUNT(*) AS TotalSubordinates
    FROM Employees
    WHERE ManagerID IS NOT NULL
    GROUP BY ManagerID
)
SELECT
    h.EmployeeID,
    h.Name AS EmployeeName,
    h.ManagerID,
    d.DepartmentName,
    r.RoleName,
    pa.ProjectNames,
    ta.TaskNames,
    COALESCE(ta.TotalTasks, 0) AS TotalTasks,
    COALESCE(ds.TotalSubordinates, 0) AS TotalSubordinates
FROM hierarchy h
LEFT JOIN Departments d ON d.DepartmentID = h.DepartmentID
LEFT JOIN Roles r ON r.RoleID = h.RoleID
LEFT JOIN project_agg pa ON pa.DepartmentID = h.DepartmentID
LEFT JOIN task_agg ta ON ta.EmployeeID = h.EmployeeID
LEFT JOIN direct_subordinates ds ON ds.EmployeeID = h.EmployeeID
ORDER BY h.Name ASC;


-- Задача 3
WITH RECURSIVE sub_tree AS (
    SELECT
        e.EmployeeID AS manager_id,
        e.EmployeeID AS subordinate_id
    FROM Employees e

    UNION ALL

    SELECT
        st.manager_id,
        e.EmployeeID AS subordinate_id
    FROM sub_tree st
    JOIN Employees e ON e.ManagerID = st.subordinate_id
),
total_subordinates AS (
    SELECT
        manager_id AS EmployeeID,
        COUNT(*) - 1 AS TotalSubordinates
    FROM sub_tree
    GROUP BY manager_id
    HAVING COUNT(*) - 1 > 0
),
project_agg AS (
    SELECT
        DepartmentID,
        STRING_AGG(ProjectName, ', ' ORDER BY ProjectName) AS ProjectNames
    FROM Projects
    GROUP BY DepartmentID
),
task_agg AS (
    SELECT
        AssignedTo AS EmployeeID,
        STRING_AGG(TaskName, ', ' ORDER BY TaskName) AS TaskNames
    FROM Tasks
    GROUP BY AssignedTo
)
SELECT
    e.EmployeeID,
    e.Name AS EmployeeName,
    e.ManagerID,
    d.DepartmentName,
    r.RoleName,
    pa.ProjectNames,
    ta.TaskNames,
    ts.TotalSubordinates
FROM Employees e
JOIN Roles r ON r.RoleID = e.RoleID
JOIN total_subordinates ts ON ts.EmployeeID = e.EmployeeID
LEFT JOIN Departments d ON d.DepartmentID = e.DepartmentID
LEFT JOIN project_agg pa ON pa.DepartmentID = e.DepartmentID
LEFT JOIN task_agg ta ON ta.EmployeeID = e.EmployeeID
WHERE r.RoleName = 'Менеджер'
ORDER BY e.Name ASC;
