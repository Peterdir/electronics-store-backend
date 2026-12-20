-- Migration script for Google Sign-In support on existing MySQL 8+ databases.
-- Note: Hibernate ddl-auto=update does NOT automatically relax NOT NULL -> NULL on existing columns.
-- Run this script once on existing databases before enabling Google Sign-In in production.

ALTER TABLE users
    MODIFY COLUMN password VARCHAR(255) NULL,
    ADD COLUMN google_id VARCHAR(128) NULL,
    ADD COLUMN auth_provider VARCHAR(20) NOT NULL DEFAULT 'LOCAL',
    ADD COLUMN avatar_url VARCHAR(500) NULL,
    ADD CONSTRAINT uk_users_google_id UNIQUE (google_id);
