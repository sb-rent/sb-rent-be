package com.sbrent.dto;

import com.sbrent.entity.Media;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record MediaRequest(
        @NotNull UUID propertyId,
        UUID albumId,
        @NotNull Media.MediaType mediaType,
        @NotBlank String url,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Integer width,
        Integer height,
        Integer durationSeconds,
        Integer sortOrder,
        Boolean isCover,
        String altText
) {
}
