package com.sbrent.dto;

import com.sbrent.entity.Media;

import java.time.OffsetDateTime;
import java.util.UUID;

public record MediaResponse(
        UUID id,
        UUID propertyId,
        UUID albumId,
        Media.MediaType mediaType,
        String url,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Integer width,
        Integer height,
        Integer durationSeconds,
        Integer sortOrder,
        Boolean isCover,
        String altText,
        OffsetDateTime createdAt
) {
}
