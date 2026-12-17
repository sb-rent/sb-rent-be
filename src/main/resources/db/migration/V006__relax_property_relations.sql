-- =============================================================================
-- SB-Rent - Relax property relations for MVP admin flow
-- Version: V006
-- Description: Makes owner/location/contact optional on properties until
--              dedicated Owner/Location APIs exist.
-- =============================================================================

SET search_path TO "VOKH_DEV";

ALTER TABLE properties DROP CONSTRAINT IF EXISTS properties_owner_id_fkey;
ALTER TABLE properties DROP CONSTRAINT IF EXISTS properties_location_id_fkey;
ALTER TABLE properties DROP CONSTRAINT IF EXISTS properties_contact_id_fkey;

ALTER TABLE properties ALTER COLUMN owner_id DROP NOT NULL;
ALTER TABLE properties ALTER COLUMN location_id DROP NOT NULL;

ALTER TABLE media DROP CONSTRAINT IF EXISTS media_media_type_check;
ALTER TABLE media ADD CONSTRAINT media_media_type_check
    CHECK (media_type IN ('PHOTO', 'VIDEO', 'PHOTO_360', 'FLOOR_PLAN'));

COMMENT ON COLUMN properties.owner_id IS 'Optional until Owner API is implemented (see RELAXED_PROPERTY_RELATIONS.md)';
COMMENT ON COLUMN properties.location_id IS 'Optional until Location API is implemented (see RELAXED_PROPERTY_RELATIONS.md)';
