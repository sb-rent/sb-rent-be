-- =============================================================================
-- SB-Rent Property Management System - Base Tables
-- Version: V001
-- Description: Creates core entities for property management system
-- =============================================================================

-- Create schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS "VOKH_DEV";

-- Set search path to our schema
SET search_path TO "VOKH_DEV";

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" SCHEMA "VOKH_DEV";

-- =============================================================================
-- OWNERS TABLE
-- =============================================================================
CREATE TABLE owners (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name              VARCHAR(255) NOT NULL,
    phone             VARCHAR(50),
    email             VARCHAR(255),
    telegram          VARCHAR(100),
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- CONTACTS TABLE
-- =============================================================================
CREATE TABLE contacts (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name              VARCHAR(255) NOT NULL,
    phone             VARCHAR(50),
    email             VARCHAR(255),
    telegram          VARCHAR(100),
    company_name      VARCHAR(255),
    is_agency         BOOLEAN DEFAULT FALSE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- LOCATIONS TABLE
-- =============================================================================
CREATE TABLE locations (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    country           VARCHAR(100) NOT NULL,
    region            VARCHAR(100),
    city              VARCHAR(100) NOT NULL,
    district          VARCHAR(100),
    street            VARCHAR(255),
    building          VARCHAR(50),
    postal_code       VARCHAR(20),
    latitude          DECIMAL(10, 8),
    longitude         DECIMAL(11, 8),
    -- Future PostGIS support (requires PostGIS extension)
    -- geom              GEOMETRY(POINT, 4326),
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- PROPERTIES TABLE
-- =============================================================================
CREATE TABLE properties (
    id                    UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    owner_id              UUID NOT NULL REFERENCES owners(id) ON DELETE RESTRICT,
    contact_id            UUID REFERENCES contacts(id) ON DELETE SET NULL,
    location_id           UUID NOT NULL REFERENCES locations(id) ON DELETE RESTRICT,
    property_type_id      UUID NOT NULL, -- FK will be added in V002
    
    -- Basic information
    title                 VARCHAR(255) NOT NULL,
    short_description     TEXT,
    full_description      TEXT,
    
    -- Status and lifecycle
    status                VARCHAR(20) DEFAULT 'DRAFT' NOT NULL 
                         CHECK (status IN ('ACTIVE', 'INACTIVE', 'DRAFT', 'ARCHIVED')),
    
    -- Property characteristics
    area_m2               DECIMAL(8, 2),
    rooms_count           INTEGER,
    bathrooms_count       INTEGER,
    floor_number          INTEGER,
    max_guests            INTEGER,
    year_built            INTEGER,
    
    -- SEO and metadata
    slug                  VARCHAR(255) UNIQUE,
    meta_title            VARCHAR(255),
    meta_description      TEXT,
    
    -- Pricing (base daily rate in cents)
    base_price_cents      BIGINT,
    currency              VARCHAR(3) DEFAULT 'USD',
    
    -- Publishing
    published_at          TIMESTAMP WITH TIME ZONE,
    expires_at            TIMESTAMP WITH TIME ZONE,
    
    -- Audit fields
    created_at            TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at            TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_by            UUID,
    updated_by            UUID
);

-- =============================================================================
-- MEDIA TABLE
-- =============================================================================
CREATE TABLE media (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    media_type        VARCHAR(20) NOT NULL CHECK (media_type IN ('PHOTO', 'VIDEO', '360_PHOTO', 'FLOOR_PLAN')),
    url               TEXT NOT NULL,
    file_name         VARCHAR(255),
    file_size_bytes   BIGINT,
    mime_type         VARCHAR(100),
    width             INTEGER,
    height            INTEGER,
    duration_seconds  INTEGER, -- For videos
    sort_order        INTEGER DEFAULT 0 NOT NULL,
    is_cover          BOOLEAN DEFAULT FALSE NOT NULL,
    alt_text          VARCHAR(255),
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- PROPERTY STATUS HISTORY TABLE
-- =============================================================================
CREATE TABLE property_status_history (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    old_status        VARCHAR(20),
    new_status        VARCHAR(20) NOT NULL,
    reason            TEXT,
    changed_by        UUID,
    changed_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- DYNAMIC PROPERTY FEATURES TABLE
-- =============================================================================
CREATE TABLE property_features (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    feature_key       VARCHAR(100) NOT NULL,
    feature_type      VARCHAR(20) NOT NULL CHECK (feature_type IN ('STRING', 'INTEGER', 'DECIMAL', 'BOOLEAN', 'DATE')),
    string_value      TEXT,
    integer_value     BIGINT,
    decimal_value     DECIMAL(15, 6),
    boolean_value     BOOLEAN,
    date_value        DATE,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT property_features_unique_key UNIQUE (property_id, feature_key),
    
    -- Ensure only one value type is set
    CONSTRAINT property_features_single_value CHECK (
        (string_value IS NOT NULL)::integer +
        (integer_value IS NOT NULL)::integer +
        (decimal_value IS NOT NULL)::integer +
        (boolean_value IS NOT NULL)::integer +
        (date_value IS NOT NULL)::integer = 1
    )
);

-- =============================================================================
-- UPDATE TRIGGERS
-- =============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply update triggers to all tables with updated_at column
CREATE TRIGGER update_owners_updated_at BEFORE UPDATE ON owners FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_contacts_updated_at BEFORE UPDATE ON contacts FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_locations_updated_at BEFORE UPDATE ON locations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_properties_updated_at BEFORE UPDATE ON properties FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_property_features_updated_at BEFORE UPDATE ON property_features FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- BASIC INDEXES
-- =============================================================================

-- Owners
CREATE INDEX idx_owners_email ON owners(email) WHERE email IS NOT NULL;
CREATE INDEX idx_owners_phone ON owners(phone) WHERE phone IS NOT NULL;

-- Contacts  
CREATE INDEX idx_contacts_email ON contacts(email) WHERE email IS NOT NULL;
CREATE INDEX idx_contacts_is_agency ON contacts(is_agency);

-- Locations
CREATE INDEX idx_locations_country_city ON locations(country, city);
CREATE INDEX idx_locations_coordinates ON locations(latitude, longitude) WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- Properties
CREATE INDEX idx_properties_owner_id ON properties(owner_id);
CREATE INDEX idx_properties_contact_id ON properties(contact_id);
CREATE INDEX idx_properties_location_id ON properties(location_id);
CREATE INDEX idx_properties_status ON properties(status);
CREATE INDEX idx_properties_property_type_id ON properties(property_type_id);
CREATE INDEX idx_properties_published_at ON properties(published_at) WHERE published_at IS NOT NULL;
CREATE INDEX idx_properties_created_at ON properties(created_at);
CREATE INDEX idx_properties_slug ON properties(slug) WHERE slug IS NOT NULL;

-- Media
CREATE INDEX idx_media_property_id ON media(property_id);
CREATE INDEX idx_media_property_sort ON media(property_id, sort_order);
CREATE INDEX idx_media_is_cover ON media(property_id, is_cover) WHERE is_cover = TRUE;

-- Property status history
CREATE INDEX idx_property_status_history_property_id ON property_status_history(property_id);
CREATE INDEX idx_property_status_history_changed_at ON property_status_history(changed_at);

-- Property features
CREATE INDEX idx_property_features_property_id ON property_features(property_id);
CREATE INDEX idx_property_features_key ON property_features(feature_key);
CREATE INDEX idx_property_features_string_value ON property_features(feature_key, string_value) WHERE string_value IS NOT NULL;
CREATE INDEX idx_property_features_integer_value ON property_features(feature_key, integer_value) WHERE integer_value IS NOT NULL;
CREATE INDEX idx_property_features_decimal_value ON property_features(feature_key, decimal_value) WHERE decimal_value IS NOT NULL;
CREATE INDEX idx_property_features_boolean_value ON property_features(feature_key, boolean_value) WHERE boolean_value IS NOT NULL;

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON TABLE owners IS 'Property owners - individuals or companies that own rental properties';
COMMENT ON TABLE contacts IS 'Contact information for property listings - can be different from owner (agents, agencies)';
COMMENT ON TABLE locations IS 'Geographic location information for properties with future PostGIS support';
COMMENT ON TABLE properties IS 'Main property entity storing all rental property information';
COMMENT ON TABLE media IS 'Property media files (photos, videos, floor plans, 360 photos)';
COMMENT ON TABLE property_status_history IS 'Audit trail for property status changes';
COMMENT ON TABLE property_features IS 'EAV pattern for dynamic property characteristics and features';

COMMENT ON COLUMN properties.base_price_cents IS 'Base daily rental price in cents to avoid floating point issues';
COMMENT ON COLUMN property_features.feature_type IS 'Data type of the feature value (STRING, INTEGER, DECIMAL, BOOLEAN, DATE)';
-- COMMENT ON COLUMN locations.geom IS 'PostGIS geometry column for spatial queries - requires PostGIS extension';