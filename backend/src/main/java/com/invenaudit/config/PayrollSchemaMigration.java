package com.invenaudit.config;

import lombok.RequiredArgsConstructor;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@RequiredArgsConstructor
public class PayrollSchemaMigration implements ApplicationRunner {

    private final JdbcTemplate jdbcTemplate;

    @Override
    public void run(ApplicationArguments args) {
        migrateEffectiveDatedConfigTable("salary_configs", "uk_salary_user_effective");
        migrateEffectiveDatedConfigTable("commission_configs", "uk_commission_user_effective");
        migrateUserBankAccountColumns();
        migratePayrollTransferColumns();
    }

    private void migrateUserBankAccountColumns() {
        jdbcTemplate.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS bank_code varchar(20)");
        jdbcTemplate.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS bank_bin varchar(20)");
        jdbcTemplate.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS bank_name varchar(120)");
        jdbcTemplate.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS bank_account_number varchar(30)");
        jdbcTemplate.execute("ALTER TABLE users ADD COLUMN IF NOT EXISTS bank_account_name varchar(80)");
    }

    private void migratePayrollTransferColumns() {
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_status varchar(20)");
        jdbcTemplate.execute("UPDATE payroll_records SET transfer_status = 'PENDING' WHERE transfer_status IS NULL");
        jdbcTemplate.execute("ALTER TABLE payroll_records ALTER COLUMN transfer_status SET NOT NULL");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_bank_code varchar(20)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_bank_bin varchar(20)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_bank_name varchar(120)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_account_number varchar(30)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_account_name varchar(80)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_content varchar(50)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transferred_by bigint");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transferred_at timestamp without time zone");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_reference varchar(100)");
        jdbcTemplate.execute("ALTER TABLE payroll_records ADD COLUMN IF NOT EXISTS transfer_note text");
        addForeignKeyIfMissing("payroll_records", "fk_payroll_transferred_by", "transferred_by", "users", "id");
    }

    private void addForeignKeyIfMissing(String tableName, String constraintName, String columnName,
                                        String referencedTable, String referencedColumn) {
        Integer existingConstraintCount = jdbcTemplate.queryForObject("""
                SELECT COUNT(*)
                FROM pg_constraint c
                JOIN pg_class t ON t.oid = c.conrelid
                JOIN pg_namespace n ON n.oid = t.relnamespace
                WHERE n.nspname = 'public'
                  AND t.relname = ?
                  AND c.conname = ?
                """, Integer.class, tableName, constraintName);
        if (existingConstraintCount == null || existingConstraintCount == 0) {
            jdbcTemplate.execute("ALTER TABLE public." + tableName
                    + " ADD CONSTRAINT " + quoteIdentifier(constraintName)
                    + " FOREIGN KEY (" + quoteIdentifier(columnName) + ") REFERENCES public."
                    + referencedTable + "(" + quoteIdentifier(referencedColumn) + ")");
        }
    }

    private void migrateEffectiveDatedConfigTable(String tableName, String uniqueConstraintName) {
        if (!tableName.equals("salary_configs") && !tableName.equals("commission_configs")) {
            throw new IllegalArgumentException("Unsupported payroll config table: " + tableName);
        }
        if (!uniqueConstraintName.equals("uk_salary_user_effective")
                && !uniqueConstraintName.equals("uk_commission_user_effective")) {
            throw new IllegalArgumentException("Unsupported payroll config constraint: " + uniqueConstraintName);
        }

        jdbcTemplate.execute("ALTER TABLE " + tableName
                + " ADD COLUMN IF NOT EXISTS effective_date date");
        jdbcTemplate.execute("UPDATE " + tableName
                + " SET effective_date = CURRENT_DATE WHERE effective_date IS NULL");
        jdbcTemplate.execute("ALTER TABLE " + tableName
                + " ALTER COLUMN effective_date SET NOT NULL");

        jdbcTemplate.execute("ALTER TABLE " + tableName
                + " ADD COLUMN IF NOT EXISTS created_at timestamp without time zone");
        jdbcTemplate.execute("UPDATE " + tableName
                + " SET created_at = COALESCE(updated_at, CURRENT_TIMESTAMP) WHERE created_at IS NULL");
        jdbcTemplate.execute("ALTER TABLE " + tableName
                + " ALTER COLUMN created_at SET NOT NULL");

        List<String> oldUserUniqueConstraints = jdbcTemplate.queryForList("""
                SELECT c.conname
                FROM pg_constraint c
                JOIN pg_class t ON t.oid = c.conrelid
                JOIN pg_namespace n ON n.oid = t.relnamespace
                WHERE n.nspname = 'public'
                  AND t.relname = ?
                  AND c.contype = 'u'
                  AND pg_get_constraintdef(c.oid) = 'UNIQUE (user_id)'
                """, String.class, tableName);

        for (String constraintName : oldUserUniqueConstraints) {
            jdbcTemplate.execute("ALTER TABLE public." + tableName
                    + " DROP CONSTRAINT " + quoteIdentifier(constraintName));
        }

        Integer existingConstraintCount = jdbcTemplate.queryForObject("""
                SELECT COUNT(*)
                FROM pg_constraint c
                JOIN pg_class t ON t.oid = c.conrelid
                JOIN pg_namespace n ON n.oid = t.relnamespace
                WHERE n.nspname = 'public'
                  AND t.relname = ?
                  AND c.conname = ?
                """, Integer.class, tableName, uniqueConstraintName);

        if (existingConstraintCount == null || existingConstraintCount == 0) {
            jdbcTemplate.execute("ALTER TABLE public." + tableName
                    + " ADD CONSTRAINT " + quoteIdentifier(uniqueConstraintName)
                    + " UNIQUE (user_id, effective_date)");
        }
    }

    private String quoteIdentifier(String identifier) {
        if (!identifier.matches("[A-Za-z_][A-Za-z0-9_]*")) {
            throw new IllegalArgumentException("Unsafe SQL identifier: " + identifier);
        }
        return "\"" + identifier + "\"";
    }
}
