package com.sbrent.dto;

import com.sbrent.entity.Property;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

public record PropertyResponse(
        UUID id,
        UUID ownerId,
        UUID contactId,
        UUID locationId,
        UUID propertyTypeId,
        String propertyTypeCode,
        String propertyTypeName,
        String title,
        String shortDescription,
        String fullDescription,
        Property.PropertyStatus status,
        BigDecimal areaM2,
        Integer roomsCount,
        Integer bathroomsCount,
        Integer floorNumber,
        Integer maxGuests,
        Integer yearBuilt,
        String slug,
        String metaTitle,
        String metaDescription,
        Long basePriceCents,
        String currency,
        OffsetDateTime publishedAt,
        OffsetDateTime expiresAt,
        OffsetDateTime createdAt,
        OffsetDateTime updatedAt,
        UUID createdBy,
        UUID updatedBy
) {
}
