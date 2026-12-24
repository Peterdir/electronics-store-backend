-- Optional migration for Phase 3 & Phase 4 upgrades when not using Hibernate ddl-auto=update.
ALTER TABLE orders
    ADD COLUMN payment_due_at DATETIME(6) NULL;

CREATE INDEX idx_orders_vnpay_due
    ON orders (payment_method, payment_status, order_status, payment_due_at);

ALTER TABLE return_requests
    ADD COLUMN refund_amount DECIMAL(19, 2) NULL;

ALTER TABLE coupons
    ADD COLUMN usage_limit_per_user INT DEFAULT 1;
