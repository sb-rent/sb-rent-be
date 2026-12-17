# Relaxed Property Relations (MVP)

This document tracks database and API relations that were **turned off** so properties can be created from the admin UI before Owner, Location, and Contact management exists.

## Currently relaxed

| Relation | Layer | What changed | Re-enable steps |
|----------|-------|--------------|-----------------|
| `properties.owner_id` → `owners.id` | DB | FK dropped; column nullable (`V006__relax_property_relations.sql`) | 1. Implement Owner REST API. 2. Backfill `owner_id` for existing rows. 3. `ALTER COLUMN owner_id SET NOT NULL`. 4. Re-add FK: `REFERENCES owners(id) ON DELETE RESTRICT`. |
| `properties.location_id` → `locations.id` | DB | FK dropped; column nullable (`V006__relax_property_relations.sql`) | 1. Implement Location REST API. 2. Backfill `location_id`. 3. `SET NOT NULL`. 4. Re-add FK: `REFERENCES locations(id) ON DELETE RESTRICT`. |
| `properties.contact_id` → `contacts.id` | DB | FK dropped (column was already optional) | 1. Implement Contact REST API. 2. Re-add FK: `REFERENCES contacts(id) ON DELETE SET NULL`. |
| `ownerId` on create/update | API | `@NotNull` removed from `PropertyRequest` | Restore `@NotNull UUID ownerId` after Owner API + UI dropdown exist. |
| `locationId` on create/update | API | `@NotNull` removed from `PropertyRequest` | Restore `@NotNull UUID locationId` after Location API + UI dropdown exist. |

## Still required

| Relation | Notes |
|----------|-------|
| `properties.property_type_id` → `property_types.id` | Seeded in `V005`; exposed via `GET /api/property-types/active`. Admin form uses a property-type dropdown. |
| `properties.currency` → `currencies.code` | Default `USD` is seeded; keep valid currency codes when set. |
| `media.property_id` → `properties.id` | Required for photos; property must exist before upload. |

## Related code

- Migration: [`src/main/resources/db/migration/V006__relax_property_relations.sql`](src/main/resources/db/migration/V006__relax_property_relations.sql)
- DTO: [`PropertyRequest.java`](src/main/java/com/sbrent/dto/PropertyRequest.java)
- Entity: [`Property.java`](src/main/java/com/sbrent/entity/Property.java)
- Service: [`PropertyService.java`](src/main/java/com/sbrent/service/PropertyService.java)

## Suggested re-enable order

1. Owner API + admin owner picker → restore `owner_id` FK and validation.
2. Location API + admin location picker → restore `location_id` FK and validation.
3. Contact API (optional field) → restore `contact_id` FK.
4. Remove this MVP bypass from admin create form and delete or archive this file once all relations are enforced again.
