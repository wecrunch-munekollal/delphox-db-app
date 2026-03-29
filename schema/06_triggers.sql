GRANT CONNECT ON DATABASE delphox_app TO delphox_app_user, delphox_app_admin;
GRANT USAGE ON SCHEMA public TO delphox_app_user, delphox_app_admin;

GRANT SELECT, INSERT, UPDATE
ON users, outlets
TO delphox_app_user;

GRANT SELECT
ON ALL TABLES IN SCHEMA public
TO delphox_app_admin;

-- Prevent updates to admin audit logs
CREATE OR REPLACE FUNCTION prevent_admin_audit_update()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'admin_audit_logs are append-only';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER admin_audit_no_update
BEFORE UPDATE OR DELETE ON admin_audit_logs
FOR EACH ROW
EXECUTE FUNCTION prevent_admin_audit_update();

-- Prevent updates to admin users
CREATE OR REPLACE FUNCTION restrict_admin_user_update()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.username <> NEW.username THEN
        RAISE EXCEPTION 'Admin username cannot be changed';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER admin_users_update_guard
BEFORE UPDATE ON admin_users
FOR EACH ROW
EXECUTE FUNCTION restrict_admin_user_update();

-- Update cart timestamp on update
CREATE OR REPLACE FUNCTION update_cart_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER carts_update_timestamp
BEFORE UPDATE ON carts
FOR EACH ROW
EXECUTE FUNCTION update_cart_timestamp();

-- Prevent updates to order items
CREATE OR REPLACE FUNCTION prevent_order_items_modification()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'order_items are immutable once created';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER order_items_no_update
BEFORE UPDATE OR DELETE ON order_items
FOR EACH ROW
EXECUTE FUNCTION prevent_order_items_modification();

-- Order status guard

CREATE OR REPLACE FUNCTION enforce_order_status_flow()
RETURNS TRIGGER AS $$
BEGIN
    -- Final states cannot change
    IF OLD.status IN ('DELIVERED', 'CANCELLED') THEN
        RAISE EXCEPTION 'Final order state cannot be modified';
    END IF;

    -- Prevent backward movement
    IF OLD.status = 'READY' AND NEW.status NOT IN ('DELIVERED', 'CANCELLED') THEN
        RAISE EXCEPTION 'Invalid status transition';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER order_status_guard
BEFORE UPDATE ON orders
FOR EACH ROW
EXECUTE FUNCTION enforce_order_status_flow();
-- Prevent updates to payments

CREATE OR REPLACE FUNCTION prevent_payment_modification()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'payments are immutable and cannot be modified';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER payments_no_update
BEFORE UPDATE OR DELETE ON payments
FOR EACH ROW
EXECUTE FUNCTION prevent_payment_modification();


-- Prevent updates to refunds

CREATE OR REPLACE FUNCTION prevent_refund_modification()
RETURNS TRIGGER AS $$
BEGIN
    RAISE EXCEPTION 'refunds are immutable and cannot be modified';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER refunds_no_update
BEFORE UPDATE OR DELETE ON refunds
FOR EACH ROW
EXECUTE FUNCTION prevent_refund_modification();
-- Update loyalty wallet timestamp
CREATE OR REPLACE FUNCTION update_loyalty_wallet_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER loyalty_wallet_update_ts
BEFORE UPDATE ON loyalty_wallet
FOR EACH ROW
EXECUTE FUNCTION update_loyalty_wallet_timestamp();
