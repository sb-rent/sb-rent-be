package com.sbrent.dto;

import jakarta.validation.constraints.NotBlank;

public record PropertyTypeRequest(
        @NotBlank String code,
        @NotBlank String name,
        String description,
        String icon,
        Integer sortOrder,
        Boolean isActive
) {
}
