-- Optional migration for environments that do not run Hibernate ddl-auto=update.
-- Collection saves a coupon to an account. It does not reserve or consume usage.
CREATE TABLE IF NOT EXISTS collected_coupons (
    id BIGINT NOT NULL PRIMARY KEY,
    user_id BIGINT NOT NULL,
    coupon_id BIGINT NOT NULL,
    collected_at DATETIME(6) NOT NULL,
    CONSTRAINT uk_collected_coupon_user UNIQUE (user_id, coupon_id),
    CONSTRAINT fk_collected_coupon_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_collected_coupon_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(id)
);
