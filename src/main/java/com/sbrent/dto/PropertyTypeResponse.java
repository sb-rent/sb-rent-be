package com.sbrent.dto;

import java.time.OffsetDateTime;
import java.util.UUID;

public record PropertyTypeResponse(
        UUID id,
        String code,
        String name,
        String description,
        String icon,
        Integer sortOrder,
        Boolean isActive,
        OffsetDateTime createdAt,
        OffsetDateTime updatedAt
) {
}
