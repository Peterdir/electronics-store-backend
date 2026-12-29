package com.ecommerce.backend.config;

import org.hibernate.dialect.DatabaseVersion;
import org.hibernate.dialect.MySQLDialect;
import org.hibernate.dialect.MySQLServerConfiguration;
import org.hibernate.dialect.RowLockStrategy;
import org.hibernate.dialect.lock.internal.MySQLLockingSupport;
import org.hibernate.dialect.lock.spi.LockingSupport;
import org.hibernate.dialect.lock.spi.OuterJoinLockingType;
import org.hibernate.engine.jdbc.dialect.spi.DialectResolutionInfo;

/**
 * Custom MySQL dialect that disables alias-qualified row locking
 * ({@code FOR UPDATE OF <alias>}) and falls back to standard {@code FOR UPDATE}.
 *
 * <p>Hibernate 7's default {@link MySQLDialect} generates {@code for update of <alias>}
 * (e.g. {@code for update of cs1_0}), which fails with
 * {@code Table '<db>.<alias>' doesn't exist} on MySQL-compatible engines that do not
 * support alias-qualified {@code FOR UPDATE OF} clauses (such as TiDB, MariaDB, or
 * older MySQL versions).
 */
public class CompatibleMySQLDialect extends MySQLDialect {

    private final LockingSupport lockingSupport;

    public CompatibleMySQLDialect() {
        super();
        this.lockingSupport = createLockingSupport(getVersion());
    }

    public CompatibleMySQLDialect(DatabaseVersion version) {
        super(version);
        this.lockingSupport = createLockingSupport(getVersion());
    }

    public CompatibleMySQLDialect(DatabaseVersion version, int bytesPerCharacter) {
        super(version, bytesPerCharacter);
        this.lockingSupport = createLockingSupport(getVersion());
    }

    public CompatibleMySQLDialect(DatabaseVersion version, MySQLServerConfiguration serverConfiguration) {
        super(version, serverConfiguration);
        this.lockingSupport = createLockingSupport(getVersion());
    }

    public CompatibleMySQLDialect(DatabaseVersion version, int bytesPerCharacter, boolean noBackslashEscapes) {
        super(version, bytesPerCharacter, noBackslashEscapes);
        this.lockingSupport = createLockingSupport(getVersion());
    }

    public CompatibleMySQLDialect(DialectResolutionInfo info) {
        super(info);
        this.lockingSupport = createLockingSupport(getVersion());
    }

    private static LockingSupport createLockingSupport(DatabaseVersion version) {
        return new MySQLLockingSupport(version) {
            @Override
            public RowLockStrategy getWriteRowLockStrategy() {
                return RowLockStrategy.NONE;
            }

            @Override
            public OuterJoinLockingType getOuterJoinLockingType() {
                return OuterJoinLockingType.FULL;
            }
        };
    }

    @Override
    protected boolean supportsAliasLocks() {
        return false;
    }

    @Override
    public LockingSupport getLockingSupport() {
        return this.lockingSupport;
    }
}
