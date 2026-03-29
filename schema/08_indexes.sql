
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_email ON users(email);

---ADDRESSES---
CREATE INDEX idx_customer_addresses_user_id ON customer_addresses(user_id);
CREATE UNIQUE INDEX idx_customer_addresses_one_default
    ON customer_addresses(user_id) WHERE is_default = true;

CREATE INDEX idx_otp_requests_expires_at ON otp_requests(expires_at);

---ADMIN--
CREATE INDEX idx_admin_users_phone ON admin_users(phone);
CREATE INDEX idx_admin_users_role ON admin_users(role);

CREATE INDEX idx_admin_audit_logs_admin_id ON admin_audit_logs(admin_id);
CREATE INDEX idx_admin_audit_logs_entity ON admin_audit_logs(entity, entity_id);

---OUTLETS---
CREATE INDEX idx_outlets_is_active ON outlets(is_active);
CREATE INDEX idx_outlets_is_open ON outlets(is_open);

---CARTS--
CREATE INDEX idx_carts_user_outlet ON carts(user_id, outlet_id);
CREATE INDEX idx_cart_items_cart_id ON cart_items(cart_id);

--
CREATE INDEX idx_menu_categories_outlet ON menu_categories(outlet_id);
CREATE INDEX idx_menu_categories_active ON menu_categories(is_active);

CREATE INDEX idx_menu_items_outlet ON menu_items(outlet_id);
CREATE INDEX idx_menu_items_category ON menu_items(category_id);
CREATE INDEX idx_menu_items_available ON menu_items(is_available);
afer
---orders---
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_outlet_id ON orders(outlet_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_payment_status ON orders(payment_status);
CREATE INDEX idx_orders_created_at ON orders(created_at);

--addons-

CREATE INDEX idx_addons_outlet ON addons(outlet_id);
CREATE INDEX idx_addons_active ON addons(is_active);

--payments--
CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_payments_gateway_order_id ON payments(gateway_order_id);
CREATE INDEX idx_payments_status ON payments(status);

--
-- PK already covers (menu_item_id, addon_id)
CREATE INDEX idx_menu_item_addons_addon_id
ON menu_item_addons(addon_id);

