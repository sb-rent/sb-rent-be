package com.sbrent.dto;

import com.sbrent.entity.Property;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

public record PropertyRequest(
        UUID ownerId,
        UUID contactId,
        UUID locationId,
        @NotNull UUID propertyTypeId,
        @NotBlank String title,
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
        UUID createdBy,
        UUID updatedBy
) {
}
