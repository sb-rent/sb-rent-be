-- =============================================================================
-- SB-Rent Property Management System - Reference Tables
-- Version: V002
-- Description: Creates lookup tables and reference data structures
-- =============================================================================

-- Set search path to our schema
SET search_path TO "VOKH_DEV";

-- =============================================================================
-- PROPERTY TYPES TABLE
-- =============================================================================
CREATE TABLE property_types (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code              VARCHAR(50) UNIQUE NOT NULL,
    name              VARCHAR(100) NOT NULL,
    description       TEXT,
    icon              VARCHAR(100), -- Icon class or identifier
    sort_order        INTEGER DEFAULT 0 NOT NULL,
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- AMENITIES TABLE
-- =============================================================================
CREATE TABLE amenities (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code              VARCHAR(50) UNIQUE NOT NULL,
    name              VARCHAR(100) NOT NULL,
    description       TEXT,
    category          VARCHAR(50), -- 'BASIC', 'LUXURY', 'OUTDOOR', 'KITCHEN', 'BATHROOM', 'TECHNOLOGY'
    icon              VARCHAR(100),
    sort_order        INTEGER DEFAULT 0 NOT NULL,
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- TAGS TABLE
-- =============================================================================
CREATE TABLE tags (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name              VARCHAR(50) UNIQUE NOT NULL,
    slug              VARCHAR(50) UNIQUE NOT NULL,
    description       TEXT,
    color             VARCHAR(7), -- Hex color code
    category          VARCHAR(50), -- 'LOCATION', 'STYLE', 'GUEST_TYPE', 'DURATION', 'SPECIAL'
    usage_count       INTEGER DEFAULT 0 NOT NULL,
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- FEATURE DEFINITIONS TABLE
-- =============================================================================
CREATE TABLE feature_definitions (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    key_name          VARCHAR(100) UNIQUE NOT NULL,
    display_name      VARCHAR(255) NOT NULL,
    description       TEXT,
    data_type         VARCHAR(20) NOT NULL CHECK (data_type IN ('STRING', 'INTEGER', 'DECIMAL', 'BOOLEAN', 'DATE')),
    category          VARCHAR(50), -- 'LOCATION', 'AMENITIES', 'RULES', 'CAPACITY', 'STRUCTURE'
    unit              VARCHAR(20), -- 'm', 'km', 'minutes', etc.
    is_searchable     BOOLEAN DEFAULT FALSE NOT NULL,
    is_filterable     BOOLEAN DEFAULT FALSE NOT NULL,
    is_required       BOOLEAN DEFAULT FALSE NOT NULL,
    sort_order        INTEGER DEFAULT 0 NOT NULL,
    validation_rules  JSONB, -- JSON schema for validation rules
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- CURRENCIES TABLE
-- =============================================================================
CREATE TABLE currencies (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code              VARCHAR(3) UNIQUE NOT NULL, -- ISO 4217
    name              VARCHAR(100) NOT NULL,
    symbol            VARCHAR(10) NOT NULL,
    decimal_places    INTEGER DEFAULT 2 NOT NULL,
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- COUNTRIES TABLE
-- =============================================================================
CREATE TABLE countries (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code              VARCHAR(2) UNIQUE NOT NULL, -- ISO 3166-1 alpha-2
    name              VARCHAR(100) NOT NULL,
    name_local        VARCHAR(100),
    phone_prefix      VARCHAR(10),
    currency_code     VARCHAR(3),
    timezone          VARCHAR(50),
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT fk_countries_currency FOREIGN KEY (currency_code) REFERENCES currencies(code)
);

-- =============================================================================
-- ADD FOREIGN KEY CONSTRAINTS TO EXISTING TABLES
-- =============================================================================

-- Add FK constraint to properties table for property_type_id
ALTER TABLE properties 
ADD CONSTRAINT fk_properties_property_type 
FOREIGN KEY (property_type_id) REFERENCES property_types(id) ON DELETE RESTRICT;

-- Add FK constraint for currency
ALTER TABLE properties 
ADD CONSTRAINT fk_properties_currency 
FOREIGN KEY (currency) REFERENCES currencies(code) ON DELETE RESTRICT;

-- =============================================================================
-- UPDATE TRIGGERS FOR NEW TABLES
-- =============================================================================
CREATE TRIGGER update_property_types_updated_at BEFORE UPDATE ON property_types FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_amenities_updated_at BEFORE UPDATE ON amenities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_tags_updated_at BEFORE UPDATE ON tags FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_feature_definitions_updated_at BEFORE UPDATE ON feature_definitions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_currencies_updated_at BEFORE UPDATE ON currencies FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_countries_updated_at BEFORE UPDATE ON countries FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- INDEXES FOR REFERENCE TABLES
-- =============================================================================

-- Property types
CREATE INDEX idx_property_types_code ON property_types(code);
CREATE INDEX idx_property_types_active ON property_types(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_property_types_sort_order ON property_types(sort_order);

-- Amenities
CREATE INDEX idx_amenities_code ON amenities(code);
CREATE INDEX idx_amenities_category ON amenities(category);
CREATE INDEX idx_amenities_active ON amenities(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_amenities_sort_order ON amenities(sort_order);

-- Tags
CREATE INDEX idx_tags_name ON tags(name);
CREATE INDEX idx_tags_slug ON tags(slug);
CREATE INDEX idx_tags_category ON tags(category);
CREATE INDEX idx_tags_usage_count ON tags(usage_count DESC);
CREATE INDEX idx_tags_active ON tags(is_active) WHERE is_active = TRUE;

-- Feature definitions
CREATE INDEX idx_feature_definitions_key_name ON feature_definitions(key_name);
CREATE INDEX idx_feature_definitions_data_type ON feature_definitions(data_type);
CREATE INDEX idx_feature_definitions_category ON feature_definitions(category);
CREATE INDEX idx_feature_definitions_searchable ON feature_definitions(is_searchable) WHERE is_searchable = TRUE;
CREATE INDEX idx_feature_definitions_filterable ON feature_definitions(is_filterable) WHERE is_filterable = TRUE;
CREATE INDEX idx_feature_definitions_active ON feature_definitions(is_active) WHERE is_active = TRUE;

-- Currencies
CREATE INDEX idx_currencies_code ON currencies(code);
CREATE INDEX idx_currencies_active ON currencies(is_active) WHERE is_active = TRUE;

-- Countries
CREATE INDEX idx_countries_code ON countries(code);
CREATE INDEX idx_countries_active ON countries(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_countries_currency_code ON countries(currency_code);

-- =============================================================================
-- VALIDATION FUNCTIONS
-- =============================================================================

-- Function to validate tag slug format
CREATE OR REPLACE FUNCTION validate_tag_slug()
RETURNS TRIGGER AS $$
BEGIN
    -- Ensure slug is lowercase and contains only alphanumeric characters and hyphens
    IF NEW.slug !~ '^[a-z0-9]+(-[a-z0-9]+)*$' THEN
        RAISE EXCEPTION 'Tag slug must contain only lowercase letters, numbers, and hyphens';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER validate_tag_slug_trigger 
    BEFORE INSERT OR UPDATE ON tags 
    FOR EACH ROW EXECUTE FUNCTION validate_tag_slug();

-- Function to automatically generate slug from tag name
CREATE OR REPLACE FUNCTION generate_tag_slug()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.slug IS NULL OR NEW.slug = '' THEN
        NEW.slug := lower(regexp_replace(regexp_replace(NEW.name, '[^a-zA-Z0-9\s-]', '', 'g'), '\s+', '-', 'g'));
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER generate_tag_slug_trigger 
    BEFORE INSERT OR UPDATE ON tags 
    FOR EACH ROW EXECUTE FUNCTION generate_tag_slug();

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON TABLE property_types IS 'Reference table for property types (apartment, house, villa, etc.)';
COMMENT ON TABLE amenities IS 'Reference table for property amenities and features';
COMMENT ON TABLE tags IS 'User-defined tags for property categorization and search';
COMMENT ON TABLE feature_definitions IS 'Schema for dynamic property features - defines available feature keys and their data types';
COMMENT ON TABLE currencies IS 'Supported currencies for property pricing';
COMMENT ON TABLE countries IS 'Country reference data with localization support';

COMMENT ON COLUMN amenities.category IS 'Amenity grouping: BASIC, LUXURY, OUTDOOR, KITCHEN, BATHROOM, TECHNOLOGY';
COMMENT ON COLUMN tags.category IS 'Tag grouping: LOCATION, STYLE, GUEST_TYPE, DURATION, SPECIAL';
COMMENT ON COLUMN feature_definitions.validation_rules IS 'JSONB field containing validation schema (min/max values, regex patterns, etc.)';
COMMENT ON COLUMN countries.phone_prefix IS 'International dialing prefix (e.g., +1 for US)';