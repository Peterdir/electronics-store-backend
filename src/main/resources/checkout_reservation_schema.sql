-- Optional migration for deployments without Hibernate ddl-auto=update.
ALTER TABLE inventories
    ADD COLUMN reserved_quantity BIGINT NOT NULL DEFAULT 0;

ALTER TABLE inventories
    ADD CONSTRAINT chk_inventory_reserved_bounds
        CHECK (reserved_quantity >= 0 AND reserved_quantity <= quantity);

CREATE TABLE IF NOT EXISTS checkout_sessions (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NULL,
    guest_token_hash VARCHAR(64) NULL,
    source_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    items_fingerprint VARCHAR(64) NOT NULL,
    order_id BIGINT NULL UNIQUE,
    idempotency_key VARCHAR(64) NULL,
    expires_at DATETIME(6) NOT NULL,
    created_at DATETIME(6) NOT NULL,
    updated_at DATETIME(6) NOT NULL,
    INDEX idx_checkout_session_status_expires (status, expires_at),
    INDEX idx_checkout_session_user_status (user_id, status),
    INDEX idx_checkout_session_guest_status (guest_token_hash, status),
    CONSTRAINT fk_checkout_sessions_user FOREIGN KEY (user_id) REFERENCES users (id)
);

CREATE TABLE IF NOT EXISTS checkout_session_items (
    id BIGINT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    product_variant_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(19, 2) NOT NULL,
    product_name VARCHAR(255) NULL,
    variant_sku VARCHAR(255) NULL,
    image_url VARCHAR(500) NULL,
    UNIQUE KEY uk_checkout_session_item_variant (session_id, product_variant_id),
    CONSTRAINT fk_checkout_session_items_session FOREIGN KEY (session_id) REFERENCES checkout_sessions (id) ON DELETE CASCADE,
    CONSTRAINT fk_checkout_session_items_variant FOREIGN KEY (product_variant_id) REFERENCES product_variants (id)
);
