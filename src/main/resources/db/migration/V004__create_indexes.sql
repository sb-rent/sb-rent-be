-- =============================================================================
-- SB-Rent Property Management System - Performance Indexes
-- Version: V004
-- Description: Advanced indexes for search, filtering, and performance optimization
-- =============================================================================

-- Set search path to our schema
SET search_path TO "VOKH_DEV";

-- =============================================================================
-- FULL-TEXT SEARCH INDEXES
-- =============================================================================

-- Create GIN indexes for full-text search on property descriptions
CREATE INDEX idx_properties_fulltext_title 
ON properties USING GIN (to_tsvector('english', title));

CREATE INDEX idx_properties_fulltext_description 
ON properties USING GIN (to_tsvector('english', coalesce(short_description, '') || ' ' || coalesce(full_description, '')));

-- Combined full-text search index
CREATE INDEX idx_properties_fulltext_combined 
ON properties USING GIN (to_tsvector('english', 
    title || ' ' || 
    coalesce(short_description, '') || ' ' || 
    coalesce(full_description, '')
));

-- =============================================================================
-- COMPOSITE INDEXES FOR COMMON QUERIES
-- =============================================================================

-- Property search and filtering
CREATE INDEX idx_properties_search_active 
ON properties (status, property_type_id, published_at) 
WHERE status = 'ACTIVE' AND published_at IS NOT NULL;

-- Location-based searches
CREATE INDEX idx_properties_location_search 
ON properties (location_id, status, property_type_id, base_price_cents);

-- Price range searches
CREATE INDEX idx_properties_price_range 
ON properties (base_price_cents, status) 
WHERE status = 'ACTIVE' AND base_price_cents IS NOT NULL;

-- Guest capacity searches
CREATE INDEX idx_properties_capacity 
ON properties (max_guests, status, property_type_id) 
WHERE status = 'ACTIVE' AND max_guests IS NOT NULL;

-- Room-based searches
CREATE INDEX idx_properties_rooms 
ON properties (rooms_count, bathrooms_count, status) 
WHERE status = 'ACTIVE';

-- Area-based searches
CREATE INDEX idx_properties_area 
ON properties (area_m2, status, property_type_id) 
WHERE status = 'ACTIVE' AND area_m2 IS NOT NULL;

-- =============================================================================
-- LOCATION SEARCH INDEXES
-- =============================================================================

-- Geographic location searches
CREATE INDEX idx_locations_country_region_city 
ON locations (country, region, city);

CREATE INDEX idx_locations_city_district 
ON locations (city, district) 
WHERE district IS NOT NULL;

-- Spatial index for coordinate-based searches (when using PostGIS)
-- CREATE INDEX idx_locations_geom_gist ON locations USING GIST (geom);

-- Coordinate box searches (without PostGIS)
CREATE INDEX idx_locations_coordinates_box 
ON locations (latitude, longitude) 
WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- =============================================================================
-- AMENITY AND TAG SEARCH INDEXES
-- =============================================================================

-- Popular amenities (for quick filtering)
CREATE INDEX idx_property_amenities_popular 
ON property_amenities (amenity_id, property_id) 
WHERE is_highlighted = TRUE;

-- Tag-based searches
CREATE INDEX idx_property_tags_popular 
ON property_tags (tag_id, property_id);

-- Tag usage for recommendations
CREATE INDEX idx_tags_popular 
ON tags (usage_count DESC, name) 
WHERE is_active = TRUE AND usage_count > 0;

-- =============================================================================
-- MEDIA AND PHOTO INDEXES
-- =============================================================================

-- Cover photo lookup
CREATE INDEX idx_media_cover_photos 
ON media (property_id, media_type, is_cover) 
WHERE is_cover = TRUE;

-- Photo gallery ordering
CREATE INDEX idx_media_gallery 
ON media (property_id, media_type, sort_order) 
WHERE media_type IN ('PHOTO', '360_PHOTO');

-- =============================================================================
-- BOOKING AND AVAILABILITY INDEXES
-- =============================================================================

-- Date range availability searches
CREATE INDEX idx_property_availability_range 
ON property_availability (property_id, date, status);

-- Available properties for date range
CREATE INDEX idx_availability_date_status 
ON property_availability (date, status, property_id) 
WHERE status = 'AVAILABLE';

-- Booking conflicts check
CREATE INDEX idx_bookings_date_conflicts 
ON bookings (property_id, check_in_date, check_out_date, status) 
WHERE status IN ('CONFIRMED', 'PENDING');

-- Guest booking history
CREATE INDEX idx_bookings_guest_history 
ON bookings (guest_email, created_at DESC, status);

-- =============================================================================
-- REVIEW AND RATING INDEXES
-- =============================================================================

-- Property rating aggregations
CREATE INDEX idx_property_reviews_rating_calc 
ON property_reviews (property_id, rating, status) 
WHERE status = 'APPROVED';

-- Recent reviews
CREATE INDEX idx_property_reviews_recent 
ON property_reviews (property_id, created_at DESC, status) 
WHERE status = 'APPROVED';

-- =============================================================================
-- DYNAMIC FEATURES SEARCH INDEXES
-- =============================================================================

-- Numeric feature ranges (e.g., distance to beach, internet speed)
CREATE INDEX idx_property_features_numeric 
ON property_features (feature_key, integer_value) 
WHERE integer_value IS NOT NULL;

CREATE INDEX idx_property_features_decimal 
ON property_features (feature_key, decimal_value) 
WHERE decimal_value IS NOT NULL;

-- Boolean features (e.g., pets allowed, wheelchair accessible)
CREATE INDEX idx_property_features_boolean 
ON property_features (feature_key, boolean_value) 
WHERE boolean_value IS NOT NULL;

-- String features (e.g., parking type, bed configuration)
CREATE INDEX idx_property_features_string 
ON property_features (feature_key, string_value) 
WHERE string_value IS NOT NULL;

-- =============================================================================
-- AUDIT AND REPORTING INDEXES
-- =============================================================================

-- Owner portfolio analysis
CREATE INDEX idx_properties_owner_portfolio 
ON properties (owner_id, status, created_at);

-- Status change history analysis
CREATE INDEX idx_property_status_history_analysis 
ON property_status_history (new_status, changed_at);

-- =============================================================================
-- PERFORMANCE MONITORING INDEXES
-- =============================================================================

-- Most viewed/saved properties
CREATE INDEX idx_saved_properties_popular 
ON saved_properties (property_id, created_at);

-- =============================================================================
-- PARTIAL INDEXES FOR SPECIFIC BUSINESS RULES
-- =============================================================================

-- Simplified partial indexes without subqueries
CREATE INDEX idx_properties_active_with_price 
ON properties (id, status, property_type_id, base_price_cents) 
WHERE status = 'ACTIVE' AND base_price_cents IS NOT NULL;

-- =============================================================================
-- EXPRESSION INDEXES FOR CALCULATED FIELDS
-- =============================================================================

-- Simple indexes instead of complex expressions for now
-- Price per square meter can be calculated in application layer
-- Property age can be calculated in application layer

-- =============================================================================
-- CLUSTERING FOR FREQUENTLY ACCESSED DATA
-- =============================================================================

-- Cluster properties by location for location-based searches
-- Note: Clustering should be done periodically via maintenance scripts
-- CLUSTER properties USING idx_properties_location_search;

-- =============================================================================
-- STATISTICS TARGETS FOR BETTER QUERY PLANNING
-- =============================================================================

-- Increase statistics target for frequently filtered columns
ALTER TABLE properties ALTER COLUMN base_price_cents SET STATISTICS 1000;
ALTER TABLE properties ALTER COLUMN max_guests SET STATISTICS 500;
ALTER TABLE properties ALTER COLUMN rooms_count SET STATISTICS 500;
ALTER TABLE locations ALTER COLUMN country SET STATISTICS 500;
ALTER TABLE locations ALTER COLUMN city SET STATISTICS 1000;

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON INDEX idx_properties_fulltext_combined IS 'Full-text search across title and descriptions';
COMMENT ON INDEX idx_properties_search_active IS 'Primary index for active property searches';
COMMENT ON INDEX idx_properties_location_search IS 'Location-based property searches with price';
COMMENT ON INDEX idx_property_availability_range IS 'Date range availability queries';

-- =============================================================================
-- MAINTENANCE RECOMMENDATIONS
-- =============================================================================

/*
MAINTENANCE NOTES:

1. REINDEX SCHEDULE:
   - Full-text indexes: Weekly during low traffic
   - Location indexes: Monthly
   - Availability indexes: Daily for current date ranges

2. VACUUM ANALYZE SCHEDULE:
   - High-activity tables (property_availability, bookings): Daily
   - Property and location tables: Weekly
   - Reference tables: Monthly

3. STATISTICS UPDATE:
   - Run ANALYZE after bulk data imports
   - Update statistics targets based on data distribution

4. INDEX MONITORING:
   - Monitor index usage with pg_stat_user_indexes
   - Drop unused indexes identified over time
   - Consider partial indexes for specific business queries

5. PARTITIONING RECOMMENDATIONS (for 10M+ properties):
   - Partition properties by created_at (monthly/yearly)
   - Partition property_availability by date ranges
   - Partition property_status_history by changed_at

6. PostGIS MIGRATION:
   - Install PostGIS extension
   - Migrate latitude/longitude to geometry column
   - Create spatial indexes for radius searches
   - Implement geographic clustering

*/