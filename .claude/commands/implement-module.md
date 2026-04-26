Implement a specific v2 feature module. The user will specify which module (e.g., "sales", "customer", "debt", "accounting", "payroll", "dashboard").

1. Read `documentation/v2/dev/design.md` for the full technical spec of the requested module.
2. Read `documentation/v2/dev/task.md` to find all tasks related to that module.
3. Implement backend first (entity, repository, service, controller, DTOs), then mobile (screens, API service methods, navigation).
4. Follow existing code patterns — check similar existing implementations for reference.
5. After each file, verify compilation: backend with `cd backend && mvn compile`, mobile with `cd mobile && flutter analyze`.
6. Update task.md marking completed tasks as `[x]`.
7. Report what was built and what remains.

$ARGUMENTS
