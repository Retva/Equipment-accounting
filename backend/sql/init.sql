CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS equipment (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    inventory_number VARCHAR(64) NOT NULL UNIQUE,
    barcode VARCHAR(64) NOT NULL DEFAULT '',
    category VARCHAR(100) NOT NULL,
    status VARCHAR(32) NOT NULL,
    condition VARCHAR(32) NOT NULL,
    priority VARCHAR(16) NOT NULL,
    location_kind VARCHAR(32) NOT NULL DEFAULT 'office',
    building VARCHAR(120) NOT NULL DEFAULT '',
    room VARCHAR(120) NOT NULL DEFAULT '',
    location VARCHAR(200) NOT NULL DEFAULT '',
    responsible VARCHAR(120) NOT NULL,
    purchase_date DATE NOT NULL,
    purchase_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
    next_maintenance DATE NULL,
    warranty_until DATE NULL,
    notes TEXT NOT NULL DEFAULT '',
    image_emoji VARCHAR(16) NOT NULL DEFAULT '🖥️',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS maintenance_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(200) NOT NULL,
    equipment_name VARCHAR(200) NOT NULL,
    event_date DATE NOT NULL,
    time_label VARCHAR(64) NOT NULL,
    event_type VARCHAR(64) NOT NULL,
    color_hex VARCHAR(16) NOT NULL DEFAULT '#D4FF00',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS operation_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    op_type VARCHAR(32) NOT NULL,
    equipment_id UUID NULL,
    equipment_name VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    actor VARCHAR(120) NOT NULL DEFAULT 'system',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_equipment_status ON equipment(status);
CREATE INDEX IF NOT EXISTS idx_equipment_barcode ON equipment(barcode);
CREATE INDEX IF NOT EXISTS idx_equipment_priority ON equipment(priority);
CREATE INDEX IF NOT EXISTS idx_maintenance_date ON maintenance_events(event_date);
CREATE INDEX IF NOT EXISTS idx_history_created ON operation_history(created_at DESC);
