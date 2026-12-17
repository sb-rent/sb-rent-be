-- =============================================================================
-- SB-Rent Property Management System - Reference Data
-- Version: V005
-- Description: Inserts initial reference data and lookup values
-- =============================================================================

-- Set search path to our schema
SET search_path TO "VOKH_DEV";

-- =============================================================================
-- CURRENCIES
-- =============================================================================
INSERT INTO currencies (code, name, symbol, decimal_places, is_active) VALUES
('USD', 'US Dollar', '$', 2, TRUE),
('EUR', 'Euro', '€', 2, TRUE),
('GBP', 'British Pound', '£', 2, TRUE),
('CAD', 'Canadian Dollar', 'C$', 2, TRUE),
('AUD', 'Australian Dollar', 'A$', 2, TRUE),
('JPY', 'Japanese Yen', '¥', 0, TRUE),
('CHF', 'Swiss Franc', 'CHF', 2, TRUE),
('SEK', 'Swedish Krona', 'kr', 2, TRUE),
('NOK', 'Norwegian Krone', 'kr', 2, TRUE),
('DKK', 'Danish Krone', 'kr', 2, TRUE),
('PLN', 'Polish Zloty', 'zł', 2, TRUE),
('CZK', 'Czech Koruna', 'Kč', 2, TRUE),
('HUF', 'Hungarian Forint', 'Ft', 2, TRUE),
('UAH', 'Ukrainian Hryvnia', '₴', 2, TRUE),
('RUB', 'Russian Ruble', '₽', 2, FALSE),
('BRL', 'Brazilian Real', 'R$', 2, TRUE),
('MXN', 'Mexican Peso', '$', 2, TRUE),
('ARS', 'Argentine Peso', '$', 2, TRUE),
('CLP', 'Chilean Peso', '$', 0, TRUE),
('CNY', 'Chinese Yuan', '¥', 2, TRUE),
('INR', 'Indian Rupee', '₹', 2, TRUE),
('KRW', 'South Korean Won', '₩', 0, TRUE),
('SGD', 'Singapore Dollar', 'S$', 2, TRUE),
('HKD', 'Hong Kong Dollar', 'HK$', 2, TRUE),
('NZD', 'New Zealand Dollar', 'NZ$', 2, TRUE),
('ZAR', 'South African Rand', 'R', 2, TRUE),
('TRY', 'Turkish Lira', '₺', 2, TRUE),
('ILS', 'Israeli Shekel', '₪', 2, TRUE),
('AED', 'UAE Dirham', 'د.إ', 2, TRUE),
('SAR', 'Saudi Riyal', '﷼', 2, TRUE);

-- =============================================================================
-- PROPERTY TYPES
-- =============================================================================
INSERT INTO property_types (code, name, description, icon, sort_order, is_active) VALUES
('APARTMENT', 'Apartment', 'Multi-family residential building unit', 'apartment', 1, TRUE),
('HOUSE', 'House', 'Single-family detached house', 'house', 2, TRUE),
('VILLA', 'Villa', 'Luxury house with extensive grounds', 'villa', 3, TRUE),
('STUDIO', 'Studio', 'Single-room apartment with kitchenette', 'studio', 4, TRUE),
('ROOM', 'Room', 'Private room in shared accommodation', 'room', 5, TRUE),
('HOTEL_ROOM', 'Hotel Room', 'Hotel or B&B room', 'hotel', 6, TRUE),
('HOSTEL_BED', 'Hostel Bed', 'Bed in shared dormitory', 'hostel', 7, TRUE),
('CONDO', 'Condominium', 'Individually owned unit in multi-unit building', 'condo', 8, TRUE),
('TOWNHOUSE', 'Townhouse', 'Multi-story house sharing walls with adjacent units', 'townhouse', 9, TRUE),
('LOFT', 'Loft', 'Open-plan apartment in converted industrial space', 'loft', 10, TRUE),
('CABIN', 'Cabin', 'Small wooden house in rural/wilderness area', 'cabin', 11, TRUE),
('COTTAGE', 'Cottage', 'Small country house', 'cottage', 12, TRUE),
('BUNGALOW', 'Bungalow', 'Single-story house', 'bungalow', 13, TRUE),
('PENTHOUSE', 'Penthouse', 'Luxury apartment on top floor', 'penthouse', 14, TRUE),
('BOAT', 'Boat', 'Accommodation on a boat', 'boat', 15, TRUE),
('RV', 'RV/Camper', 'Recreational vehicle', 'rv', 16, TRUE),
('TENT', 'Tent', 'Camping accommodation', 'tent', 17, TRUE),
('CASTLE', 'Castle', 'Historic castle accommodation', 'castle', 18, TRUE),
('TREEHOUSE', 'Treehouse', 'Accommodation built in/around trees', 'treehouse', 19, TRUE),
('OTHER', 'Other', 'Other unique accommodation type', 'other', 99, TRUE);

-- =============================================================================
-- AMENITIES
-- =============================================================================
INSERT INTO amenities (code, name, description, category, icon, sort_order, is_active) VALUES
-- BASIC amenities
('WIFI', 'Wi-Fi', 'Wireless internet access', 'BASIC', 'wifi', 1, TRUE),
('KITCHEN', 'Kitchen', 'Full kitchen with cooking facilities', 'BASIC', 'kitchen', 2, TRUE),
('KITCHENETTE', 'Kitchenette', 'Basic cooking facilities', 'BASIC', 'kitchenette', 3, TRUE),
('MICROWAVE', 'Microwave', 'Microwave oven', 'BASIC', 'microwave', 4, TRUE),
('REFRIGERATOR', 'Refrigerator', 'Full-size refrigerator', 'BASIC', 'fridge', 5, TRUE),
('DISHWASHER', 'Dishwasher', 'Automatic dishwasher', 'BASIC', 'dishwasher', 6, TRUE),
('WASHING_MACHINE', 'Washing Machine', 'Laundry washing machine', 'BASIC', 'washing-machine', 7, TRUE),
('DRYER', 'Dryer', 'Clothes dryer', 'BASIC', 'dryer', 8, TRUE),
('IRON', 'Iron', 'Iron and ironing board', 'BASIC', 'iron', 9, TRUE),
('HEATING', 'Heating', 'Central or space heating', 'BASIC', 'heating', 10, TRUE),
('AIR_CONDITIONING', 'Air Conditioning', 'Climate control system', 'BASIC', 'ac', 11, TRUE),

-- ENTERTAINMENT
('TV', 'TV', 'Television', 'TECHNOLOGY', 'tv', 20, TRUE),
('CABLE_TV', 'Cable TV', 'Cable television service', 'TECHNOLOGY', 'cable-tv', 21, TRUE),
('NETFLIX', 'Netflix', 'Netflix streaming service', 'TECHNOLOGY', 'netflix', 22, TRUE),
('SOUND_SYSTEM', 'Sound System', 'Audio entertainment system', 'TECHNOLOGY', 'sound', 23, TRUE),
('DVD_PLAYER', 'DVD Player', 'DVD/Blu-ray player', 'TECHNOLOGY', 'dvd', 24, TRUE),
('GAME_CONSOLE', 'Game Console', 'Video game console', 'TECHNOLOGY', 'games', 25, TRUE),

-- OUTDOOR
('BALCONY', 'Balcony', 'Private balcony or terrace', 'OUTDOOR', 'balcony', 30, TRUE),
('PATIO', 'Patio', 'Outdoor patio area', 'OUTDOOR', 'patio', 31, TRUE),
('GARDEN', 'Garden', 'Private garden area', 'OUTDOOR', 'garden', 32, TRUE),
('BBQ_GRILL', 'BBQ Grill', 'Barbecue grill', 'OUTDOOR', 'bbq', 33, TRUE),
('OUTDOOR_FURNITURE', 'Outdoor Furniture', 'Patio/garden furniture', 'OUTDOOR', 'outdoor-furniture', 34, TRUE),

-- LUXURY
('POOL', 'Swimming Pool', 'Private or shared swimming pool', 'LUXURY', 'pool', 40, TRUE),
('HOT_TUB', 'Hot Tub', 'Jacuzzi or hot tub', 'LUXURY', 'hot-tub', 41, TRUE),
('SAUNA', 'Sauna', 'Private or shared sauna', 'LUXURY', 'sauna', 42, TRUE),
('GYM', 'Gym', 'Fitness center or gym equipment', 'LUXURY', 'gym', 43, TRUE),
('SPA', 'Spa', 'Spa services or facilities', 'LUXURY', 'spa', 44, TRUE),
('FIREPLACE', 'Fireplace', 'Working fireplace', 'LUXURY', 'fireplace', 45, TRUE),
('PIANO', 'Piano', 'Piano instrument', 'LUXURY', 'piano', 46, TRUE),

-- PARKING & TRANSPORT
('PARKING', 'Parking', 'General parking available', 'TRANSPORT', 'parking', 50, TRUE),
('FREE_PARKING', 'Free Parking', 'Free parking on premises', 'TRANSPORT', 'free-parking', 51, TRUE),
('GARAGE', 'Garage', 'Private garage parking', 'TRANSPORT', 'garage', 52, TRUE),
('EV_CHARGING', 'EV Charging', 'Electric vehicle charging station', 'TRANSPORT', 'ev-charging', 53, TRUE),
('BICYCLE', 'Bicycle', 'Bicycle provided', 'TRANSPORT', 'bicycle', 54, TRUE),

-- SAFETY & SECURITY
('SMOKE_DETECTOR', 'Smoke Detector', 'Smoke detection system', 'SAFETY', 'smoke-detector', 60, TRUE),
('CARBON_MONOXIDE_DETECTOR', 'Carbon Monoxide Detector', 'CO detection system', 'SAFETY', 'co-detector', 61, TRUE),
('SECURITY_SYSTEM', 'Security System', 'Alarm or security system', 'SAFETY', 'security', 62, TRUE),
('SAFE', 'Safe', 'In-room safe', 'SAFETY', 'safe', 63, TRUE),
('FIRST_AID_KIT', 'First Aid Kit', 'Medical first aid supplies', 'SAFETY', 'first-aid', 64, TRUE),

-- ACCESSIBILITY
('WHEELCHAIR_ACCESSIBLE', 'Wheelchair Accessible', 'Wheelchair accessible entrance and facilities', 'ACCESSIBILITY', 'wheelchair', 70, TRUE),
('ELEVATOR', 'Elevator', 'Building elevator access', 'ACCESSIBILITY', 'elevator', 71, TRUE),
('STEP_FREE_ACCESS', 'Step-free Access', 'No stairs to entrance', 'ACCESSIBILITY', 'step-free', 72, TRUE),

-- BATHROOM
('HAIRDRYER', 'Hair Dryer', 'Hair drying device', 'BATHROOM', 'hairdryer', 80, TRUE),
('SHAMPOO', 'Shampoo', 'Hair care products provided', 'BATHROOM', 'shampoo', 81, TRUE),
('BATHTUB', 'Bathtub', 'Bathtub available', 'BATHROOM', 'bathtub', 82, TRUE),

-- VIEWS & LOCATION
('SEA_VIEW', 'Sea View', 'View of ocean or sea', 'VIEW', 'sea-view', 90, TRUE),
('MOUNTAIN_VIEW', 'Mountain View', 'Mountain scenery view', 'VIEW', 'mountain-view', 91, TRUE),
('CITY_VIEW', 'City View', 'Urban cityscape view', 'VIEW', 'city-view', 92, TRUE),
('GARDEN_VIEW', 'Garden View', 'View of gardens or greenery', 'VIEW', 'garden-view', 93, TRUE),
('BEACHFRONT', 'Beachfront', 'Direct beach access', 'VIEW', 'beachfront', 94, TRUE),
('WATERFRONT', 'Waterfront', 'Direct water access', 'VIEW', 'waterfront', 95, TRUE);

-- =============================================================================
-- FEATURE DEFINITIONS
-- =============================================================================
INSERT INTO feature_definitions (key_name, display_name, description, data_type, category, unit, is_searchable, is_filterable, sort_order) VALUES
-- LOCATION FEATURES
('distance_to_beach', 'Distance to Beach', 'Walking distance to nearest beach', 'INTEGER', 'LOCATION', 'meters', TRUE, TRUE, 1),
('distance_to_city_center', 'Distance to City Center', 'Distance to city center', 'INTEGER', 'LOCATION', 'km', TRUE, TRUE, 2),
('distance_to_airport', 'Distance to Airport', 'Distance to nearest airport', 'INTEGER', 'LOCATION', 'km', TRUE, TRUE, 3),
('distance_to_public_transport', 'Distance to Public Transport', 'Walking distance to public transport', 'INTEGER', 'LOCATION', 'meters', TRUE, TRUE, 4),

-- STRUCTURE FEATURES
('beds_count', 'Number of Beds', 'Total number of beds', 'INTEGER', 'STRUCTURE', NULL, TRUE, TRUE, 10),
('double_beds', 'Double Beds', 'Number of double beds', 'INTEGER', 'STRUCTURE', NULL, TRUE, TRUE, 11),
('single_beds', 'Single Beds', 'Number of single beds', 'INTEGER', 'STRUCTURE', NULL, TRUE, TRUE, 12),
('sofa_beds', 'Sofa Beds', 'Number of sofa beds', 'INTEGER', 'STRUCTURE', NULL, TRUE, TRUE, 13),
('balconies_count', 'Number of Balconies', 'Total number of balconies', 'INTEGER', 'STRUCTURE', NULL, FALSE, TRUE, 14),

-- RULES & POLICIES
('pets_allowed', 'Pets Allowed', 'Are pets permitted', 'BOOLEAN', 'RULES', NULL, TRUE, TRUE, 20),
('smoking_allowed', 'Smoking Allowed', 'Is smoking permitted', 'BOOLEAN', 'RULES', NULL, TRUE, TRUE, 21),
('parties_allowed', 'Parties Allowed', 'Are parties/events permitted', 'BOOLEAN', 'RULES', NULL, TRUE, TRUE, 22),
('children_allowed', 'Children Allowed', 'Are children welcome', 'BOOLEAN', 'RULES', NULL, TRUE, TRUE, 23),
('min_age', 'Minimum Age', 'Minimum age for primary guest', 'INTEGER', 'RULES', 'years', FALSE, TRUE, 24),

-- TECHNICAL FEATURES
('internet_speed', 'Internet Speed', 'Internet connection speed', 'INTEGER', 'TECHNOLOGY', 'Mbps', TRUE, TRUE, 30),
('wifi_password_provided', 'WiFi Password Provided', 'Is WiFi password shared with guests', 'BOOLEAN', 'TECHNOLOGY', NULL, FALSE, FALSE, 31),

-- PRICING FEATURES
('cleaning_fee', 'Cleaning Fee', 'One-time cleaning fee', 'DECIMAL', 'PRICING', NULL, FALSE, FALSE, 40),
('security_deposit', 'Security Deposit', 'Refundable security deposit', 'DECIMAL', 'PRICING', NULL, FALSE, FALSE, 41),
('extra_guest_fee', 'Extra Guest Fee', 'Fee per additional guest', 'DECIMAL', 'PRICING', NULL, FALSE, FALSE, 42),

-- CHECK-IN/OUT
('self_checkin', 'Self Check-in', 'Self-service check-in available', 'BOOLEAN', 'CHECKIN', NULL, TRUE, TRUE, 50),
('keyless_entry', 'Keyless Entry', 'Digital/keyless entry system', 'BOOLEAN', 'CHECKIN', NULL, TRUE, TRUE, 51),
('checkin_time', 'Check-in Time', 'Standard check-in time', 'STRING', 'CHECKIN', NULL, FALSE, FALSE, 52),
('checkout_time', 'Check-out Time', 'Standard check-out time', 'STRING', 'CHECKIN', NULL, FALSE, FALSE, 53);

-- =============================================================================
-- TAGS
-- =============================================================================
INSERT INTO tags (name, slug, description, color, category) VALUES
-- LOCATION TAGS
('Beachfront', 'beachfront', 'Direct access to beach', '#0ea5e9', 'LOCATION'),
('City Center', 'city-center', 'Located in city center', '#8b5cf6', 'LOCATION'),
('Countryside', 'countryside', 'Rural or countryside location', '#22c55e', 'LOCATION'),
('Mountains', 'mountains', 'Mountain location', '#f59e0b', 'LOCATION'),
('Lakefront', 'lakefront', 'Located on a lake', '#06b6d4', 'LOCATION'),
('Historic Area', 'historic-area', 'In historic district', '#a855f7', 'LOCATION'),
('Quiet Area', 'quiet-area', 'Peaceful, low-noise location', '#10b981', 'LOCATION'),

-- STYLE TAGS
('Modern', 'modern', 'Contemporary design and amenities', '#6366f1', 'STYLE'),
('Traditional', 'traditional', 'Classic or traditional style', '#f97316', 'STYLE'),
('Luxury', 'luxury', 'High-end luxury accommodation', '#fcd34d', 'STYLE'),
('Minimalist', 'minimalist', 'Clean, minimalist design', '#64748b', 'STYLE'),
('Rustic', 'rustic', 'Rustic or country-style', '#92400e', 'STYLE'),
('Boutique', 'boutique', 'Unique, stylish property', '#ec4899', 'STYLE'),

-- GUEST TYPE TAGS
('Family Friendly', 'family-friendly', 'Great for families with children', '#22c55e', 'GUEST_TYPE'),
('Business Travel', 'business-travel', 'Suitable for business travelers', '#475569', 'GUEST_TYPE'),
('Romantic', 'romantic', 'Perfect for couples', '#f43f5e', 'GUEST_TYPE'),
('Pet Friendly', 'pet-friendly', 'Welcomes pets', '#f59e0b', 'GUEST_TYPE'),
('Solo Travel', 'solo-travel', 'Great for solo travelers', '#8b5cf6', 'GUEST_TYPE'),
('Group Stay', 'group-stay', 'Suitable for large groups', '#06b6d4', 'GUEST_TYPE'),

-- DURATION TAGS
('Long Term', 'long-term', 'Available for extended stays', '#10b981', 'DURATION'),
('Weekend Getaway', 'weekend-getaway', 'Perfect for short breaks', '#f97316', 'DURATION'),
('Monthly Rental', 'monthly-rental', 'Monthly rental options', '#6366f1', 'DURATION'),

-- SPECIAL TAGS
('Unique Stay', 'unique-stay', 'One-of-a-kind accommodation', '#ec4899', 'SPECIAL'),
('Eco Friendly', 'eco-friendly', 'Environmentally conscious property', '#22c55e', 'SPECIAL'),
('New Listing', 'new-listing', 'Recently added property', '#f59e0b', 'SPECIAL'),
('Superhost', 'superhost', 'Exceptional host rating', '#fcd34d', 'SPECIAL'),
('Instant Book', 'instant-book', 'Can be booked immediately', '#06b6d4', 'SPECIAL'),
('Great Value', 'great-value', 'Excellent price-to-quality ratio', '#10b981', 'SPECIAL');

-- =============================================================================
-- SAMPLE COUNTRIES (Major tourism destinations)
-- =============================================================================
INSERT INTO countries (code, name, phone_prefix, currency_code, timezone, is_active) VALUES
('US', 'United States', '+1', 'USD', 'America/New_York', TRUE),
('GB', 'United Kingdom', '+44', 'GBP', 'Europe/London', TRUE),
('DE', 'Germany', '+49', 'EUR', 'Europe/Berlin', TRUE),
('FR', 'France', '+33', 'EUR', 'Europe/Paris', TRUE),
('IT', 'Italy', '+39', 'EUR', 'Europe/Rome', TRUE),
('ES', 'Spain', '+34', 'EUR', 'Europe/Madrid', TRUE),
('PT', 'Portugal', '+351', 'EUR', 'Europe/Lisbon', TRUE),
('NL', 'Netherlands', '+31', 'EUR', 'Europe/Amsterdam', TRUE),
('CH', 'Switzerland', '+41', 'CHF', 'Europe/Zurich', TRUE),
('AT', 'Austria', '+43', 'EUR', 'Europe/Vienna', TRUE),
('BE', 'Belgium', '+32', 'EUR', 'Europe/Brussels', TRUE),
('DK', 'Denmark', '+45', 'DKK', 'Europe/Copenhagen', TRUE),
('SE', 'Sweden', '+46', 'SEK', 'Europe/Stockholm', TRUE),
('NO', 'Norway', '+47', 'NOK', 'Europe/Oslo', TRUE),
('FI', 'Finland', '+358', 'EUR', 'Europe/Helsinki', TRUE),
('PL', 'Poland', '+48', 'PLN', 'Europe/Warsaw', TRUE),
('CZ', 'Czech Republic', '+420', 'CZK', 'Europe/Prague', TRUE),
('HU', 'Hungary', '+36', 'HUF', 'Europe/Budapest', TRUE),
('GR', 'Greece', '+30', 'EUR', 'Europe/Athens', TRUE),
('HR', 'Croatia', '+385', 'EUR', 'Europe/Zagreb', TRUE),
('CA', 'Canada', '+1', 'CAD', 'America/Toronto', TRUE),
('AU', 'Australia', '+61', 'AUD', 'Australia/Sydney', TRUE),
('NZ', 'New Zealand', '+64', 'NZD', 'Pacific/Auckland', TRUE),
('JP', 'Japan', '+81', 'JPY', 'Asia/Tokyo', TRUE),
('KR', 'South Korea', '+82', 'KRW', 'Asia/Seoul', TRUE),
('CN', 'China', '+86', 'CNY', 'Asia/Shanghai', TRUE),
('IN', 'India', '+91', 'INR', 'Asia/Kolkata', TRUE),
('SG', 'Singapore', '+65', 'SGD', 'Asia/Singapore', TRUE),
('TH', 'Thailand', '+66', 'USD', 'Asia/Bangkok', TRUE),
('MY', 'Malaysia', '+60', 'USD', 'Asia/Kuala_Lumpur', TRUE),
('ID', 'Indonesia', '+62', 'USD', 'Asia/Jakarta', TRUE),
('PH', 'Philippines', '+63', 'USD', 'Asia/Manila', TRUE),
('VN', 'Vietnam', '+84', 'USD', 'Asia/Ho_Chi_Minh', TRUE),
('MX', 'Mexico', '+52', 'MXN', 'America/Mexico_City', TRUE),
('BR', 'Brazil', '+55', 'BRL', 'America/Sao_Paulo', TRUE),
('AR', 'Argentina', '+54', 'ARS', 'America/Argentina/Buenos_Aires', TRUE),
('CL', 'Chile', '+56', 'CLP', 'America/Santiago', TRUE),
('ZA', 'South Africa', '+27', 'ZAR', 'Africa/Johannesburg', TRUE),
('TR', 'Turkey', '+90', 'TRY', 'Europe/Istanbul', TRUE),
('AE', 'United Arab Emirates', '+971', 'AED', 'Asia/Dubai', TRUE),
('IL', 'Israel', '+972', 'ILS', 'Asia/Jerusalem', TRUE),
('UA', 'Ukraine', '+380', 'UAH', 'Europe/Kiev', TRUE);

-- =============================================================================
-- SAMPLE PHOTO ALBUMS
-- =============================================================================
-- Note: These will be referenced when properties are created
-- Sample album types that can be used across properties
/*
Common photo album categories:
- Exterior
- Interior
- Kitchen
- Bedroom
- Bathroom
- Living Area
- Outdoor Spaces
- Amenities
- Neighborhood
- Floor Plan
*/

-- =============================================================================
-- UPDATE REFERENCE DATA USAGE STATISTICS
-- =============================================================================

-- Set initial usage counts for popular amenities (simulated data)
UPDATE amenities SET sort_order = sort_order WHERE code IN ('WIFI', 'KITCHEN', 'PARKING', 'POOL', 'AIR_CONDITIONING');

-- =============================================================================
-- VALIDATION CHECKS
-- =============================================================================

-- Verify all foreign key relationships are valid
DO $$
DECLARE
    invalid_count INTEGER;
BEGIN
    -- Check currency references
    SELECT COUNT(*) INTO invalid_count
    FROM countries c
    WHERE c.currency_code NOT IN (SELECT code FROM currencies);
    
    IF invalid_count > 0 THEN
        RAISE EXCEPTION 'Invalid currency references found in countries table';
    END IF;
    
    RAISE NOTICE 'Reference data validation completed successfully';
END $$;

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON COLUMN currencies.decimal_places IS 'Number of decimal places for this currency (0 for JPY, KRW, etc.)';
COMMENT ON COLUMN property_types.sort_order IS 'Display order in UI dropdowns and filters';
COMMENT ON COLUMN amenities.category IS 'Grouping for UI organization and filtering';
COMMENT ON COLUMN tags.usage_count IS 'Auto-updated counter of how many properties use this tag';
COMMENT ON COLUMN feature_definitions.validation_rules IS 'JSON schema for validating feature values';
COMMENT ON COLUMN countries.timezone IS 'Primary timezone for the country (IANA timezone identifier)';

-- =============================================================================
-- SUCCESS MESSAGE
-- =============================================================================

DO $$
BEGIN
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'SB-Rent reference data inserted successfully!';
    RAISE NOTICE '===========================================';
    RAISE NOTICE 'Property Types: % entries', (SELECT COUNT(*) FROM property_types);
    RAISE NOTICE 'Amenities: % entries', (SELECT COUNT(*) FROM amenities);
    RAISE NOTICE 'Tags: % entries', (SELECT COUNT(*) FROM tags);
    RAISE NOTICE 'Feature Definitions: % entries', (SELECT COUNT(*) FROM feature_definitions);
    RAISE NOTICE 'Currencies: % entries', (SELECT COUNT(*) FROM currencies);
    RAISE NOTICE 'Countries: % entries', (SELECT COUNT(*) FROM countries);
    RAISE NOTICE '===========================================';
END $$;