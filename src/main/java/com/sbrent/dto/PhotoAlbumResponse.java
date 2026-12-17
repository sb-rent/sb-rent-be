package com.sbrent.dto;

import java.time.OffsetDateTime;
import java.util.UUID;

public record PhotoAlbumResponse(
        UUID id,
        UUID propertyId,
        String name,
        String description,
        Integer sortOrder,
        Boolean isActive,
        OffsetDateTime createdAt,
        OffsetDateTime updatedAt
) {
}
