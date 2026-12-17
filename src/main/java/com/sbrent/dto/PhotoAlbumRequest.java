package com.sbrent.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record PhotoAlbumRequest(
        @NotNull UUID propertyId,
        @NotBlank String name,
        String description,
        Integer sortOrder,
        Boolean isActive
) {
}
