
CREATE TABLE IF NOT EXISTS otp_requests (
    phone VARCHAR(15) PRIMARY KEY,
    otp_hash TEXT NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    attempts INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE outlets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT now(),
    updated_at TIMESTAMP DEFAULT now(),
    -- Contact & legal details
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(255),
    gstin VARCHAR(15),
    fssai VARCHAR(20),
    -- Address details (for bill / invoice)
    address_line1 TEXT NOT NULL,
    area VARCHAR(100),
    city VARCHAR(50) NOT NULL,
    stateName VARCHAR(50) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    -- Business hours
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    open_time TIME NOT NULL,
    close_time TIME NOT NULL
);


CREATE TABLE IF NOT EXISTS admin_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role VARCHAR(30) NOT NULL,  -- SUPER_ADMIN, MANAGER, STAFF
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS admin_audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    admin_id UUID REFERENCES admin_users(id),
    action VARCHAR(100),
    entity VARCHAR(50),
    entity_id UUID,
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    outlet_id UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    updated_at TIMESTAMP DEFAULT now(),
    UNIQUE (user_id, outlet_id)
);


CREATE TABLE IF NOT EXISTS menu_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    image_url TEXT,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT true,
    UNIQUE (outlet_id, name)
);


CREATE TABLE IF NOT EXISTS menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES menu_categories(id) ON DELETE CASCADE,

    name VARCHAR(150) NOT NULL,
    description TEXT,
    price NUMERIC(10,2) NOT NULL,
    gst_price NUMERIC(10,2) NOT NULL,   

    gst_percentage NUMERIC(5,2) NOT NULL DEFAULT 0,
    is_gst_applicable BOOLEAN NOT NULL DEFAULT true,

    image_url TEXT,
    sort_order INT NOT NULL DEFAULT 0,

    is_available BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    is_exclusive_deal BOOLEAN NOT NULL DEFAULT false,
    is_dip BOOLEAN NOT NULL DEFAULT false,

    UNIQUE (outlet_id, name)
);


CREATE TABLE IF NOT EXISTS cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    menu_item_id UUID NOT NULL REFERENCES menu_items(id) ON DELETE RESTRICT,
    quantity INT NOT NULL CHECK (quantity > 0),
    addons JSONB,
    UNIQUE (cart_id, menu_item_id)
);


CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    outlet_id UUID NOT NULL REFERENCES outlets(id) ON DELETE RESTRICT,
    invoice_no VARCHAR(50) NOT NULL UNIQUE,
    total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount > 0),
    status VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    packaging_charges NUMERIC(10,2) NOT NULL DEFAULT 0
CHECK (packaging_charges >= 0);
    created_at TIMESTAMP DEFAULT now(),
    CHECK (status IN (
        'CREATED',
        'PAID',
        'PREPARING',
        'READY',
        'DELIVERED',
        'CANCELLED'
    )),
    CHECK (payment_status IN (
        'PENDING',
        'SUCCESS',
        'FAILED',
        'REFUNDED'
    )),
    order_type VARCHAR(20) NOT NULL
      CHECK (order_type IN ('DINE_IN', 'TAKEAWAY', 'DELIVERY')),
);


CREATE TABLE IF NOT EXISTS order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    item_id UUID REFERENCES menu_items(id),
    item_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    quantity INT NOT NULL CHECK (quantity > 0),
    addons JSONB
);

CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    order_id UUID NOT NULL
      REFERENCES orders(id) ON DELETE RESTRICT,

    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),

    payment_method VARCHAR(30) NOT NULL
      CHECK (payment_method IN ('UPI','CARD','CASH')),

    gateway VARCHAR(50),                   -- Razorpay, Stripe
    gateway_order_id VARCHAR(100),         -- IMPORTANT (for webhook)
    gateway_payment_id VARCHAR(100),

    status VARCHAR(20) NOT NULL
      CHECK (status IN ('INITIATED','SUCCESS','FAILED')),

    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS refunds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_id UUID NOT NULL REFERENCES payments(id) ON DELETE RESTRICT,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    reason VARCHAR(100),
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT now(),
    CHECK (status IN ('INITIATED', 'SUCCESS', 'FAILED'))
);
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(15) NOT NULL,
    email VARCHAR(255),
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    UNIQUE (phone),
    UNIQUE (email),
    CHECK (length(phone) >= 10)
);

CREATE TABLE IF NOT EXISTS customer_addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    address_line1 TEXT NOT NULL,
    address_line2 TEXT,
    area VARCHAR(100),
    city VARCHAR(50) NOT NULL,
    state_name VARCHAR(50) NOT NULL,
    pincode VARCHAR(10) NOT NULL,
    landmark TEXT,
    latitude NUMERIC(10,7),
    longitude NUMERIC(10,7),
    is_default BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    updated_at TIMESTAMP DEFAULT now()
);

-- Current loyalty balance (fast reads)
CREATE TABLE IF NOT EXISTS loyalty_wallet (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE RESTRICT,
    points INT NOT NULL DEFAULT 0 CHECK (points >= 0),
    updated_at TIMESTAMP DEFAULT now()
);

-- Loyalty history (audit)
CREATE TABLE IF NOT EXISTS loyalty_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    points_change INT NOT NULL,
    reason VARCHAR(100),
    created_at TIMESTAMP DEFAULT now()
);


CREATE TABLE IF NOT EXISTS addons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    outlet_id UUID NOT NULL REFERENCES outlets(id) ON DELETE CASCADE,

    name VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    gst_price NUMERIC(10,2) NOT NULL,

    image_url TEXT,
    sort_order INT NOT NULL DEFAULT 0,

    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT now(),

    UNIQUE (outlet_id, name)
);


CREATE TABLE IF NOT EXISTS menu_item_addons (
    menu_item_id UUID NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    addon_id UUID NOT NULL REFERENCES addons(id) ON DELETE CASCADE,
    PRIMARY KEY (menu_item_id, addon_id)
);
