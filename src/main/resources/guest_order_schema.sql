-- Optional migration for deployments without Hibernate ddl-auto=update.
CREATE TABLE IF NOT EXISTS guest_order_tokens (
    token_hash VARCHAR(64) PRIMARY KEY,
    order_id BIGINT NOT NULL,
    email VARCHAR(254) NOT NULL,
    purpose VARCHAR(10) NOT NULL,
    expires_at DATETIME(6) NOT NULL,
    consumed_at DATETIME(6) NULL,
    INDEX idx_guest_token_expiry (expires_at)
);
CREATE TABLE IF NOT EXISTS order_email_outbox (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    email VARCHAR(254) NOT NULL,
    kind VARCHAR(10) NOT NULL,
    order_status VARCHAR(255),
    payment_status VARCHAR(255),
    created_at DATETIME(6) NOT NULL,
    next_attempt_at DATETIME(6) NOT NULL,
    delivered_at DATETIME(6) NULL,
    attempts INT NOT NULL DEFAULT 0,
    INDEX idx_order_email_due (delivered_at, next_attempt_at)
);
