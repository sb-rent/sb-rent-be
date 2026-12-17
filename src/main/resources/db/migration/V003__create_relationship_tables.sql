-- =============================================================================
-- SB-Rent Property Management System - Relationship Tables
-- Version: V003
-- Description: Creates many-to-many relationship tables and junction entities
-- =============================================================================

-- Set search path to our schema
SET search_path TO "VOKH_DEV";

-- =============================================================================
-- PROPERTY AMENITIES (Many-to-Many)
-- =============================================================================
CREATE TABLE property_amenities (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    amenity_id        UUID NOT NULL REFERENCES amenities(id) ON DELETE CASCADE,
    is_highlighted    BOOLEAN DEFAULT FALSE NOT NULL, -- Show in property highlights
    notes             TEXT, -- Additional notes about this amenity for this property
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT property_amenities_unique UNIQUE (property_id, amenity_id)
);

-- =============================================================================
-- PROPERTY TAGS (Many-to-Many)
-- =============================================================================
CREATE TABLE property_tags (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    tag_id            UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT property_tags_unique UNIQUE (property_id, tag_id)
);

-- =============================================================================
-- PROPERTY PHOTOS (Extended Media with Albums)
-- =============================================================================
CREATE TABLE photo_albums (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    name              VARCHAR(255) NOT NULL,
    description       TEXT,
    sort_order        INTEGER DEFAULT 0 NOT NULL,
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Add album reference to media table
ALTER TABLE media ADD COLUMN album_id UUID REFERENCES photo_albums(id) ON DELETE SET NULL;

-- =============================================================================
-- SAVED PROPERTIES (User Favorites/Bookmarks)
-- =============================================================================
CREATE TABLE saved_properties (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    user_identifier   VARCHAR(255) NOT NULL, -- Could be user_id, session_id, or email
    user_type         VARCHAR(20) DEFAULT 'GUEST' CHECK (user_type IN ('GUEST', 'REGISTERED', 'OWNER')),
    notes             TEXT,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT saved_properties_unique UNIQUE (property_id, user_identifier)
);

-- =============================================================================
-- PROPERTY REVIEWS (Future module preparation)
-- =============================================================================
CREATE TABLE property_reviews (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    reviewer_name     VARCHAR(255) NOT NULL,
    reviewer_email    VARCHAR(255),
    reviewer_identifier VARCHAR(255), -- For anonymous/guest reviews
    
    -- Review content
    rating            INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title             VARCHAR(255),
    content           TEXT NOT NULL,
    
    -- Review categories
    location_rating   INTEGER CHECK (location_rating >= 1 AND location_rating <= 5),
    cleanliness_rating INTEGER CHECK (cleanliness_rating >= 1 AND cleanliness_rating <= 5),
    value_rating      INTEGER CHECK (value_rating >= 1 AND value_rating <= 5),
    communication_rating INTEGER CHECK (communication_rating >= 1 AND communication_rating <= 5),
    
    -- Status and moderation
    status            VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'HIDDEN')),
    is_verified       BOOLEAN DEFAULT FALSE,
    moderation_notes  TEXT,
    
    -- Timestamps
    stay_date         DATE, -- When did they stay (if applicable)
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    moderated_at      TIMESTAMP WITH TIME ZONE,
    moderated_by      UUID
);

-- =============================================================================
-- PROPERTY AVAILABILITY CALENDAR (Future booking module)
-- =============================================================================
CREATE TABLE property_availability (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    date              DATE NOT NULL,
    status            VARCHAR(20) DEFAULT 'AVAILABLE' CHECK (status IN ('AVAILABLE', 'BOOKED', 'BLOCKED', 'MAINTENANCE')),
    price_cents       BIGINT, -- Override base price for this date
    minimum_nights    INTEGER DEFAULT 1,
    notes             TEXT,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    
    CONSTRAINT property_availability_unique UNIQUE (property_id, date)
);

-- =============================================================================
-- PROPERTY PRICING RULES (Future pricing module)
-- =============================================================================
CREATE TABLE pricing_rules (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    rule_type         VARCHAR(50) NOT NULL, -- 'SEASONAL', 'WEEKLY_DISCOUNT', 'MONTHLY_DISCOUNT', 'WEEKEND_SURCHARGE'
    priority          INTEGER DEFAULT 0 NOT NULL,
    
    -- Date range (optional for seasonal rules)
    start_date        DATE,
    end_date          DATE,
    
    -- Day of week rules (bit mask: Sunday=1, Monday=2, ... Saturday=64)
    days_of_week      INTEGER,
    
    -- Pricing adjustment
    adjustment_type   VARCHAR(20) NOT NULL CHECK (adjustment_type IN ('PERCENTAGE', 'FIXED_AMOUNT')),
    adjustment_value  DECIMAL(10, 4) NOT NULL,
    
    -- Minimum stay requirements
    minimum_nights    INTEGER,
    maximum_nights    INTEGER,
    
    is_active         BOOLEAN DEFAULT TRUE NOT NULL,
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- =============================================================================
-- BOOKINGS (Future booking module)
-- =============================================================================
CREATE TABLE bookings (
    id                UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    property_id       UUID NOT NULL REFERENCES properties(id) ON DELETE RESTRICT,
    
    -- Guest information
    guest_name        VARCHAR(255) NOT NULL,
    guest_email       VARCHAR(255) NOT NULL,
    guest_phone       VARCHAR(50),
    guest_count       INTEGER NOT NULL DEFAULT 1,
    
    -- Booking details
    check_in_date     DATE NOT NULL,
    check_out_date    DATE NOT NULL,
    nights_count      INTEGER GENERATED ALWAYS AS (check_out_date - check_in_date) STORED,
    
    -- Pricing
    base_amount_cents BIGINT NOT NULL,
    taxes_cents       BIGINT DEFAULT 0,
    fees_cents        BIGINT DEFAULT 0,
    discount_cents    BIGINT DEFAULT 0,
    total_amount_cents BIGINT NOT NULL,
    currency          VARCHAR(3) NOT NULL,
    
    -- Status
    status            VARCHAR(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED', 'NO_SHOW')),
    booking_source    VARCHAR(50), -- 'DIRECT', 'AIRBNB', 'BOOKING_COM', etc.
    
    -- Special requests and notes
    special_requests  TEXT,
    internal_notes    TEXT,
    
    -- Timestamps
    created_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at        TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL,
    confirmed_at      TIMESTAMP WITH TIME ZONE,
    cancelled_at      TIMESTAMP WITH TIME ZONE
);

-- =============================================================================
-- INDEXES FOR RELATIONSHIP TABLES
-- =============================================================================

-- Property amenities
CREATE INDEX idx_property_amenities_property_id ON property_amenities(property_id);
CREATE INDEX idx_property_amenities_amenity_id ON property_amenities(amenity_id);
CREATE INDEX idx_property_amenities_highlighted ON property_amenities(property_id, is_highlighted) WHERE is_highlighted = TRUE;

-- Property tags
CREATE INDEX idx_property_tags_property_id ON property_tags(property_id);
CREATE INDEX idx_property_tags_tag_id ON property_tags(tag_id);

-- Photo albums
CREATE INDEX idx_photo_albums_property_id ON photo_albums(property_id);
CREATE INDEX idx_photo_albums_sort_order ON photo_albums(property_id, sort_order);
CREATE INDEX idx_photo_albums_active ON photo_albums(is_active) WHERE is_active = TRUE;

-- Media album reference
CREATE INDEX idx_media_album_id ON media(album_id) WHERE album_id IS NOT NULL;

-- Saved properties
CREATE INDEX idx_saved_properties_property_id ON saved_properties(property_id);
CREATE INDEX idx_saved_properties_user_identifier ON saved_properties(user_identifier);
CREATE INDEX idx_saved_properties_user_type ON saved_properties(user_type);

-- Property reviews
CREATE INDEX idx_property_reviews_property_id ON property_reviews(property_id);
CREATE INDEX idx_property_reviews_rating ON property_reviews(property_id, rating);
CREATE INDEX idx_property_reviews_status ON property_reviews(status);
CREATE INDEX idx_property_reviews_created_at ON property_reviews(created_at);
CREATE INDEX idx_property_reviews_reviewer_email ON property_reviews(reviewer_email) WHERE reviewer_email IS NOT NULL;

-- Property availability
CREATE INDEX idx_property_availability_property_id ON property_availability(property_id);
CREATE INDEX idx_property_availability_date ON property_availability(property_id, date);
CREATE INDEX idx_property_availability_status ON property_availability(status);
CREATE INDEX idx_property_availability_date_range ON property_availability(date, status);

-- Pricing rules
CREATE INDEX idx_pricing_rules_property_id ON pricing_rules(property_id);
CREATE INDEX idx_pricing_rules_priority ON pricing_rules(property_id, priority);
CREATE INDEX idx_pricing_rules_active ON pricing_rules(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_pricing_rules_date_range ON pricing_rules(start_date, end_date) WHERE start_date IS NOT NULL;

-- Bookings
CREATE INDEX idx_bookings_property_id ON bookings(property_id);
CREATE INDEX idx_bookings_guest_email ON bookings(guest_email);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_check_in_date ON bookings(check_in_date);
CREATE INDEX idx_bookings_check_out_date ON bookings(check_out_date);
CREATE INDEX idx_bookings_date_range ON bookings(property_id, check_in_date, check_out_date);
CREATE INDEX idx_bookings_created_at ON bookings(created_at);

-- =============================================================================
-- UPDATE TRIGGERS
-- =============================================================================
CREATE TRIGGER update_photo_albums_updated_at BEFORE UPDATE ON photo_albums FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_property_reviews_updated_at BEFORE UPDATE ON property_reviews FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_property_availability_updated_at BEFORE UPDATE ON property_availability FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_pricing_rules_updated_at BEFORE UPDATE ON pricing_rules FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =============================================================================
-- BUSINESS LOGIC TRIGGERS
-- =============================================================================

-- Update tag usage count when property tags are added/removed
CREATE OR REPLACE FUNCTION update_tag_usage_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE tags SET usage_count = usage_count + 1 WHERE id = NEW.tag_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE tags SET usage_count = GREATEST(usage_count - 1, 0) WHERE id = OLD.tag_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER property_tags_usage_count_trigger 
    AFTER INSERT OR DELETE ON property_tags 
    FOR EACH ROW EXECUTE FUNCTION update_tag_usage_count();

-- Validate booking date constraints
CREATE OR REPLACE FUNCTION validate_booking_dates()
RETURNS TRIGGER AS $$
BEGIN
    -- Check that check-out is after check-in
    IF NEW.check_out_date <= NEW.check_in_date THEN
        RAISE EXCEPTION 'Check-out date must be after check-in date';
    END IF;
    
    -- Check that booking is not in the past (allow same day)
    IF NEW.check_in_date < CURRENT_DATE THEN
        RAISE EXCEPTION 'Cannot create booking for past dates';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE 'plpgsql';

CREATE TRIGGER validate_booking_dates_trigger 
    BEFORE INSERT OR UPDATE ON bookings 
    FOR EACH ROW EXECUTE FUNCTION validate_booking_dates();

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON TABLE property_amenities IS 'Many-to-many relationship between properties and amenities';
COMMENT ON TABLE property_tags IS 'Many-to-many relationship between properties and tags';
COMMENT ON TABLE photo_albums IS 'Organize property photos into albums (e.g., Interior, Exterior, Amenities)';
COMMENT ON TABLE saved_properties IS 'User favorites/bookmarks - supports both registered users and guest sessions';
COMMENT ON TABLE property_reviews IS 'Property reviews and ratings with moderation support';
COMMENT ON TABLE property_availability IS 'Calendar-based availability and pricing overrides';
COMMENT ON TABLE pricing_rules IS 'Dynamic pricing rules (seasonal, discounts, surcharges)';
COMMENT ON TABLE bookings IS 'Property bookings with guest information and payment tracking';

COMMENT ON COLUMN saved_properties.user_identifier IS 'Flexible identifier: user_id for registered users, session_id for guests';
COMMENT ON COLUMN property_availability.price_cents IS 'Per-night price override in cents, NULL uses property base price';
COMMENT ON COLUMN pricing_rules.days_of_week IS 'Bitmask for weekday rules: 1=Sun, 2=Mon, 4=Tue, 8=Wed, 16=Thu, 32=Fri, 64=Sat';
COMMENT ON COLUMN bookings.nights_count IS 'Computed column: number of nights between check-in and check-out';