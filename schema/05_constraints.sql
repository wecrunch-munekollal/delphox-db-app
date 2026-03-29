ALTER TABLE users
ADD CONSTRAINT users_phone_chk CHECK (length(phone) >= 10);
ALTER TABLE menu_items
ADD CONSTRAINT gst_price_non_negative CHECK (gst_price >= 0);
ALTER TABLE addons
ADD CONSTRAINT gst_price_non_negative CHECK (gst_price >= 0);

ALTER TABLE admin_users
ADD CONSTRAINT admin_users_role_check
CHECK (
  role IN (
    'SUPER_ADMIN',
    'OUTLET_ADMIN',
    'KITCHEN',
    'CASHIER',
    'VIEW_ONLY'
  )
);

ALTER TABLE admin_users
ADD CONSTRAINT admin_users_outlet_rule
CHECK (
  (role = 'SUPER_ADMIN' AND outlet_id IS NULL)
  OR
  (role <> 'SUPER_ADMIN' AND outlet_id IS NOT NULL)
);
