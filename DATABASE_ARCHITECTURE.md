# SB-Rent Database Architecture

## Overview

Comprehensive PostgreSQL database schema for a scalable property rental platform supporting multiple property types (apartments, houses, villas, hotels, etc.) with advanced features for search, booking, and management.

## System Requirements

- **PostgreSQL**: 14+ (supports UUID extensions, JSONB, advanced indexing)
- **Java**: 21+ with Spring Boot 3.5.0
- **Flyway**: Database migration management
- **Future**: PostGIS extension for geospatial queries

## Architecture Principles

### 1. **Extensible Property Model**
- Dynamic property types via reference tables
- EAV pattern for flexible property features
- Support for future property types without schema changes

### 2. **Multi-tenant Ready** 
- UUID primary keys for distributed systems
- Audit trails with created_by/updated_by fields
- Scalable to multiple regions/markets

### 3. **Performance Optimized**
- Comprehensive indexing strategy
- Full-text search capabilities
- Optimized for 10M+ properties
- Prepared for horizontal partitioning

### 4. **Business Logic in Database**
- Triggers for data consistency
- Validation functions
- Auto-calculated fields
- Status change auditing

## Entity Relationship Diagram

```
┌─────────────┐    ┌──────────────┐    ┌─────────────┐
│   OWNERS    │    │  PROPERTIES  │    │  LOCATIONS  │
│             │◄───┤              ├────►│             │
│ - id        │    │ - id         │    │ - id        │
│ - name      │    │ - title      │    │ - country   │
│ - email     │    │ - status     │    │ - city      │
│ - phone     │    │ - type_id    │    │ - lat/lng   │
└─────────────┘    │ - owner_id   │    │ - geom      │
                   │ - location_id│    └─────────────┘
┌─────────────┐    │ - price_cents│
│  CONTACTS   │    └──────┬───────┘
│             │◄──────────┤
│ - id        │           │
│ - name      │           │
│ - email     │           │
│ - is_agency │           │
└─────────────┘           │
                          │
┌─────────────────┐       │       ┌──────────────────┐
│ PROPERTY_TYPES  │       │       │     MEDIA        │
│                 │       │       │                  │
│ - id            │◄──────┤       │ - id             │
│ - code          │       │       │ - property_id    │
│ - name          │       │       │ - media_type     │
│ - description   │       │       │ - url            │
└─────────────────┘       │       │ - is_cover       │
                          │       │ - sort_order     │
┌─────────────────┐       │       └────────┬─────────┘
│   AMENITIES     │       │                │
│                 │       │                │
│ - id            │       │       ┌────────▼─────────┐
│ - code          │       │       │ PHOTO_ALBUMS     │
│ - name          │       │       │                  │
│ - category      │       │       │ - id             │
└─────────────────┘       │       │ - property_id    │
          │               │       │ - name           │
          │               │       └──────────────────┘
          │               │
┌─────────▼─────────┐     │       ┌──────────────────┐
│PROPERTY_AMENITIES │     │       │PROPERTY_FEATURES │
│                   │     │       │                  │
│ - property_id     │─────┘       │ - property_id    │
│ - amenity_id      │             │ - feature_key    │
│ - is_highlighted  │             │ - feature_type   │
└───────────────────┘             │ - string_value   │
                                  │ - integer_value  │
┌─────────────────┐               │ - decimal_value  │
│     TAGS        │               │ - boolean_value  │
│                 │               │ - date_value     │
│ - id            │               └──────────────────┘
│ - name          │
│ - slug          │               ┌──────────────────┐
│ - category      │               │FEATURE_DEFINITIONS│
│ - usage_count   │               │                  │
└─────────────────┘               │ - key_name       │
          │                       │ - display_name   │
          │                       │ - data_type      │
┌─────────▼─────────┐             │ - is_searchable  │
│  PROPERTY_TAGS    │             │ - is_filterable  │
│                   │             └──────────────────┘
│ - property_id     │
│ - tag_id          │
└───────────────────┘
```

## Core Tables

### 1. Properties (`properties`)
**Main entity storing rental property information**

Key fields:
- `id`: UUID primary key
- `title`, `short_description`, `full_description`: Property content
- `status`: ACTIVE, INACTIVE, DRAFT, ARCHIVED
- `property_type_id`: Reference to property type
- `base_price_cents`: Daily rate in cents (avoids floating-point issues)
- `area_m2`, `rooms_count`, `bathrooms_count`: Property specs
- `max_guests`: Capacity limit

### 2. Locations (`locations`)
**Geographic information with PostGIS support**

Key fields:
- `country`, `region`, `city`, `district`: Administrative divisions
- `latitude`, `longitude`: Coordinates for mapping
- `geom`: PostGIS geometry column (future)

### 3. Property Features (`property_features`)
**EAV pattern for dynamic property characteristics**

Supports multiple data types:
- `string_value`: Text features (e.g., "Ocean view", "Pet policy")
- `integer_value`: Numeric features (e.g., distance to beach in meters)
- `decimal_value`: Decimal features (e.g., exact distances)
- `boolean_value`: Yes/no features (e.g., pets allowed)
- `date_value`: Date features (e.g., last renovation)

### 4. Media (`media`)
**Property photos, videos, and virtual tours**

Features:
- Support for PHOTO, VIDEO, 360_PHOTO, FLOOR_PLAN
- Sortable ordering with cover image designation
- Album organization via `photo_albums`
- Metadata: file size, dimensions, duration

## Reference Tables

### Property Types
20 predefined types from studio to castle, easily extensible

### Amenities  
90+ amenities organized by categories:
- **BASIC**: WiFi, Kitchen, Heating, AC
- **LUXURY**: Pool, Hot Tub, Sauna, Spa
- **OUTDOOR**: Balcony, Garden, BBQ
- **TECHNOLOGY**: TV, Sound System, Game Console
- **TRANSPORT**: Parking, EV Charging, Bicycle

### Tags
Flexible tagging system with categories:
- **LOCATION**: Beachfront, City Center, Mountains
- **STYLE**: Modern, Luxury, Rustic, Boutique  
- **GUEST_TYPE**: Family Friendly, Pet Friendly, Business Travel
- **SPECIAL**: Unique Stay, Eco Friendly, Instant Book

## Advanced Features

### 1. Full-Text Search
```sql
-- Search in property titles and descriptions
SELECT * FROM properties 
WHERE to_tsvector('english', title || ' ' || description) 
      @@ to_tsquery('english', 'beachfront luxury villa');
```

### 2. Dynamic Pricing
- Base daily rates in `properties.base_price_cents`
- Date-specific overrides in `property_availability`
- Pricing rules for seasonality, discounts, surcharges

### 3. Availability Calendar
- Date-by-date availability tracking
- Status: AVAILABLE, BOOKED, BLOCKED, MAINTENANCE
- Integration with booking system

### 4. Review System
- 5-star overall rating plus category ratings
- Moderation workflow (PENDING → APPROVED/REJECTED)
- Verified reviews for completed bookings

## Performance Optimization

### Indexing Strategy

**Search Performance:**
```sql
-- Active properties with location and pricing
CREATE INDEX idx_properties_search_active 
ON properties (status, property_type_id, published_at) 
WHERE status = 'ACTIVE';

-- Full-text search
CREATE INDEX idx_properties_fulltext_combined 
ON properties USING GIN (to_tsvector('english', title || ' ' || description));

-- Location-based searches  
CREATE INDEX idx_locations_coordinates_box 
ON locations (latitude, longitude);
```

**Filter Performance:**
```sql
-- Price range filtering
CREATE INDEX idx_properties_price_range 
ON properties (base_price_cents, status);

-- Amenity filtering
CREATE INDEX idx_property_amenities_popular 
ON property_amenities (amenity_id, property_id);

-- Feature-based filtering
CREATE INDEX idx_property_features_boolean 
ON property_features (feature_key, boolean_value);
```

### Query Optimization Tips

1. **Always include status filter** for active properties
2. **Use partial indexes** for commonly filtered subsets
3. **Leverage expression indexes** for calculated fields
4. **Consider materialized views** for complex aggregations

## Scalability for 10M+ Properties

### Partitioning Strategy

**Properties Table:**
```sql
-- Partition by creation date (yearly)
CREATE TABLE properties_2024 PARTITION OF properties 
FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

-- Or partition by location for geographic distribution
CREATE TABLE properties_us PARTITION OF properties 
FOR VALUES IN ('US', 'CA', 'MX');
```

**Availability Calendar:**
```sql
-- Partition by date range (monthly)
CREATE TABLE property_availability_2024_01 PARTITION OF property_availability
FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');
```

### Horizontal Scaling

- **Read Replicas**: Route search queries to read replicas
- **Geographic Sharding**: Separate databases by region
- **CQRS Pattern**: Command/Query responsibility segregation

## PostGIS Integration

### Setup
```sql
-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Update locations table
ALTER TABLE locations 
ADD COLUMN geom GEOMETRY(POINT, 4326);

-- Create spatial index
CREATE INDEX idx_locations_geom_gist ON locations USING GIST (geom);
```

### Spatial Queries
```sql
-- Find properties within 5km radius
SELECT p.* FROM properties p
JOIN locations l ON p.location_id = l.id
WHERE ST_DWithin(l.geom, ST_MakePoint(lng, lat)::geography, 5000);

-- Polygon-based searches (neighborhood boundaries)
SELECT p.* FROM properties p
JOIN locations l ON p.location_id = l.id
WHERE ST_Within(l.geom, polygon_geom);
```

## Media Storage Recommendations

### S3/MinIO Integration

**Storage Strategy:**
```
/media/
  /properties/
    /{property_id}/
      /photos/
        /original/     # Full resolution
        /large/        # 1920px max
        /medium/       # 800px max  
        /thumb/        # 300px max
      /videos/
      /360/
      /documents/
```

**CDN Distribution:**
- Use CloudFront or equivalent for global delivery
- Implement progressive JPEG for faster loading
- Generate WebP format for modern browsers

## Future Enhancements

### Booking Module
- Tables: `bookings`, `booking_guests`, `booking_payments`
- Calendar synchronization with external platforms
- Multi-currency payment processing

### Multi-language Support
```sql
CREATE TABLE property_translations (
    property_id UUID REFERENCES properties(id),
    language_code VARCHAR(2),
    title VARCHAR(255),
    description TEXT,
    PRIMARY KEY (property_id, language_code)
);
```

### Agency/Multi-Owner Support
- User roles and permissions
- Property portfolio management
- Commission tracking

### Advanced Analytics
- Property performance metrics
- Revenue optimization recommendations
- Market trend analysis

## Migration Commands

### Run Migrations
```bash
# Via Spring Boot
./mvnw spring-boot:run

# Via Flyway CLI  
flyway -url=jdbc:postgresql://localhost:5432/mydb -schemas=VOKH_DEV migrate
```

### Rollback (if needed)
```bash
# Check migration history
flyway -url=jdbc:postgresql://localhost:5432/mydb -schemas=VOKH_DEV info

# Rollback to specific version
flyway -url=jdbc:postgresql://localhost:5432/mydb -schemas=VOKH_DEV undo
```

## Best Practices

### Data Integrity
1. **Use UUIDs** for distributed system compatibility
2. **Store prices in cents** to avoid floating-point errors  
3. **Implement audit trails** for compliance and debugging
4. **Use check constraints** for data validation
5. **Leverage triggers** for business rule enforcement

### Performance  
1. **Index frequently queried columns**
2. **Use partial indexes** for subset queries
3. **Monitor query performance** with pg_stat_statements
4. **Implement connection pooling** 
5. **Consider read replicas** for search-heavy workloads

### Security
1. **Use row-level security** for multi-tenant access
2. **Encrypt sensitive data** at rest and in transit
3. **Implement proper authentication** and authorization
4. **Regular security audits** and penetration testing
5. **Backup and disaster recovery** planning

---

## Contact & Support

For questions about the database architecture or implementation:
- Review migration files in `/src/main/resources/db/migration/`
- Check application logs for Flyway migration status
- Use PostgreSQL's `EXPLAIN ANALYZE` for query performance analysis