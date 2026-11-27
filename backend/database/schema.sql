CREATE TABLE IF NOT EXISTS users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS events (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    event_type VARCHAR(100) NOT NULL,
    budget NUMERIC(14, 2) NOT NULL CHECK (budget > 0),
    currency VARCHAR(3) NOT NULL DEFAULT 'PKR',
    guest_count INTEGER NOT NULL CHECK (guest_count > 0),
    location TEXT NOT NULL,
    event_date DATE NOT NULL,
    preferences JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS vendors (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    category VARCHAR(30) NOT NULL CHECK (
        category IN ('venue', 'catering', 'decoration', 'photography')
    ),
    description TEXT,
    location TEXT NOT NULL,
    price NUMERIC(14, 2) CHECK (price >= 0),
    capacity INTEGER CHECK (capacity > 0),
    rating NUMERIC(3, 2) CHECK (rating >= 0 AND rating <= 5),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS vendor_availability (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vendor_id BIGINT NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
    available_date DATE NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    updated_price NUMERIC(14, 2) CHECK (updated_price >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (vendor_id, available_date)
);

CREATE TABLE IF NOT EXISTS packages (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id BIGINT NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    package_type VARCHAR(20) NOT NULL CHECK (
        package_type IN ('Economy', 'Balanced', 'Luxury')
    ),
    total_cost NUMERIC(14, 2) NOT NULL CHECK (total_cost >= 0),
    satisfaction_score NUMERIC(5, 2) CHECK (
        satisfaction_score >= 0 AND satisfaction_score <= 100
    ),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (event_id, package_type)
);

CREATE TABLE IF NOT EXISTS package_items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    package_id BIGINT NOT NULL REFERENCES packages(id) ON DELETE CASCADE,
    vendor_id BIGINT REFERENCES vendors(id) ON DELETE SET NULL,
    category VARCHAR(30) NOT NULL CHECK (
        category IN ('venue', 'catering', 'decoration', 'photography')
    ),
    allocated_budget NUMERIC(14, 2) NOT NULL CHECK (allocated_budget >= 0),
    quoted_price NUMERIC(14, 2) CHECK (quoted_price >= 0),
    UNIQUE (package_id, category)
);

CREATE TABLE IF NOT EXISTS reviews (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vendor_id BIGINT NOT NULL REFERENCES vendors(id) ON DELETE CASCADE,
    user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    rating NUMERIC(2, 1) NOT NULL CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_events_user_id
    ON events(user_id);

CREATE INDEX IF NOT EXISTS idx_events_event_date
    ON events(event_date);

CREATE INDEX IF NOT EXISTS idx_vendors_category_location
    ON vendors(category, location);

CREATE INDEX IF NOT EXISTS idx_vendor_availability_date
    ON vendor_availability(available_date);

CREATE INDEX IF NOT EXISTS idx_packages_event_id
    ON packages(event_id);

CREATE INDEX IF NOT EXISTS idx_reviews_vendor_id
    ON reviews(vendor_id);
