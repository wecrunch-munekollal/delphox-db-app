-- Admin can read audit logs
GRANT SELECT ON admin_audit_logs TO delphox_app_admin;

-- Admin backend can insert audit entries
GRANT INSERT ON admin_audit_logs TO delphox_app_admin;

-- App users must NEVER touch admin audit logs
REVOKE ALL ON admin_audit_logs FROM delphox_app_user;


-- Admin backend access
GRANT SELECT, INSERT, UPDATE
ON admin_users
TO delphox_app_admin;

-- App users must NEVER access admin users
REVOKE ALL
ON admin_users
FROM delphox_app_user;

-- Give user app role access to OTP table
GRANT INSERT, SELECT, UPDATE, DELETE
ON TABLE otp_requests
TO delphox_app_user;

GRANT SELECT
ON TABLE otp_requests
TO delphox_app_admin;

-- Admin can view carts (support / debugging)
GRANT SELECT ON cart_items TO delphox_app_admin;

-- App user manages cart items
GRANT SELECT, INSERT, UPDATE ON cart_items TO delphox_app_user;

-- Admin read-only
GRANT SELECT ON carts TO delphox_app_admin;

-- App manages carts
GRANT SELECT, INSERT, UPDATE ON carts TO delphox_app_user;

-- Admin manages categories
GRANT SELECT, INSERT, UPDATE ON menu_categories TO delphox_app_admin;

-- App can only read categories
GRANT SELECT ON menu_categories TO delphox_app_user;

-- Admin manages menu items
GRANT SELECT, INSERT, UPDATE ON menu_items TO delphox_app_admin;

-- App can only read menu items
GRANT SELECT ON menu_items TO delphox_app_user;


-- Admin can view order items
GRANT SELECT ON order_items TO delphox_app_admin;

-- App can insert order items only (no updates)
GRANT INSERT, SELECT ON order_items TO delphox_app_user;
-- App can create orders and read them
GRANT INSERT, SELECT ON orders TO delphox_app_user;

-- App CANNOT arbitrarily update orders
REVOKE UPDATE ON orders FROM delphox_app_user;

-- Admin can view orders
GRANT SELECT ON orders TO delphox_app_admin;

-- Admin can change order status ONLY
GRANT UPDATE (status) ON orders TO delphox_app_admin;
-- Admin can view outlets
GRANT SELECT ON outlets TO delphox_app_admin;

-- App can view outlets
GRANT SELECT ON outlets TO delphox_app_user;
-- App can only insert and read payments
GRANT INSERT, SELECT ON payments TO delphox_app_user;

-- Admin can only read payments
GRANT SELECT ON payments TO delphox_app_admin;
-- App can insert and read refunds
GRANT INSERT, SELECT ON refunds TO delphox_app_user;

-- Admin can read refunds
GRANT SELECT ON refunds TO delphox_app_admin;
-- Admin can view users (support / ops)
GRANT SELECT ON users TO delphox_app_admin;

-- App can create and update users (login/profile)
GRANT INSERT, SELECT, UPDATE ON users TO delphox_app_user;

-- Admin manages addons
GRANT SELECT, INSERT, UPDATE ON addons TO delphox_app_admin;
GRANT SELECT, INSERT, DELETE ON menu_item_addons TO delphox_app_admin;

-- App can read addons
GRANT SELECT ON addons TO delphox_app_user;
GRANT SELECT ON menu_item_addons TO delphox_app_user;
GRANT UPDATE ON TABLE outlets TO delphox_app_admin;
GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE customer_addresses
TO delphox_app_user;