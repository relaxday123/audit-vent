Create or update a database migration for InvenAudit v2.

1. Read `documentation/v2/dev/design.md` Section 3 for the target schema.
2. Check what tables already exist by examining backend entity files in `backend/src/main/java/com/invenaudit/entity/`.
3. For any missing tables or columns, generate the appropriate SQL DDL.
4. If using Flyway/Liquibase, create a migration file. Otherwise, provide the SQL to run manually.
5. Update the corresponding JPA entity if it doesn't match the schema.

$ARGUMENTS
