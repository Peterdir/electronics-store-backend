package com.ecommerce.backend.config;

import org.hibernate.LockMode;
import org.hibernate.LockOptions;
import org.hibernate.Timeouts;
import org.hibernate.dialect.RowLockStrategy;
import org.hibernate.dialect.lock.spi.OuterJoinLockingType;
import org.hibernate.sql.ast.spi.LockingClauseStrategy;
import org.hibernate.sql.ast.spi.SqlAppender;
import org.hibernate.sql.ast.tree.select.QuerySpec;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class CompatibleMySQLDialectTest {

    @Test
    void shouldUsePlainForUpdateWithoutAliasQualification() {
        CompatibleMySQLDialect dialect = new CompatibleMySQLDialect();

        assertThat(dialect.getWriteRowLockStrategy()).isEqualTo(RowLockStrategy.NONE);
        assertThat(dialect.getReadRowLockStrategy()).isEqualTo(RowLockStrategy.NONE);
        assertThat(dialect.getLockingSupport().getMetadata().getOuterJoinLockingType())
                .isEqualTo(OuterJoinLockingType.FULL);

        assertThat(dialect.getForUpdateString("cs1_0")).isEqualTo(" for update");
        assertThat(dialect.getWriteLockString("cs1_0", Timeouts.WAIT_FOREVER)).isEqualTo(" for update");

        QuerySpec querySpec = new QuerySpec(true);
        LockOptions lockOptions = new LockOptions(LockMode.PESSIMISTIC_WRITE);
        LockingClauseStrategy strategy = dialect.getLockingClauseStrategy(querySpec, lockOptions);

        StringBuilder sql = new StringBuilder();
        SqlAppender appender = new SqlAppender() {
            @Override
            public void appendSql(String fragment) {
                sql.append(fragment);
            }

            @Override
            public void appendSql(char fragment) {
                sql.append(fragment);
            }

            @Override
            public void appendSql(int value) {
                sql.append(value);
            }

            @Override
            public void appendSql(long value) {
                sql.append(value);
            }

            @Override
            public void appendSql(boolean value) {
                sql.append(value);
            }

            @Override
            public SqlAppender append(CharSequence csq) {
                sql.append(csq);
                return this;
            }

            @Override
            public SqlAppender append(CharSequence csq, int start, int end) {
                sql.append(csq, start, end);
                return this;
            }

            @Override
            public SqlAppender append(char c) {
                sql.append(c);
                return this;
            }
        };

        strategy.render(appender);

        assertThat(sql.toString()).isEqualTo(" for update");
        assertThat(sql.toString()).doesNotContain(" of ");
    }
}
