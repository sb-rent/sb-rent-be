package com.sbrent.controller;

import com.sbrent.dto.PropertyRequest;
import com.sbrent.dto.PropertyResponse;
import com.sbrent.entity.Property;
import com.sbrent.service.PropertyService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/properties")
@RequiredArgsConstructor
public class PropertyController {

    private final PropertyService propertyService;

    @GetMapping
    public List<PropertyResponse> findAll(@RequestParam(required = false) Property.PropertyStatus status) {
        if (status != null) {
            return propertyService.findByStatus(status);
        }

        return propertyService.findAll();
    }

    @GetMapping("/active")
    public List<PropertyResponse> findActiveWithDetails() {
        return propertyService.findActiveWithDetails();
    }

    @GetMapping("/{id}")
    public PropertyResponse findById(@PathVariable UUID id) {
        return propertyService.findById(id);
    }

    @GetMapping("/slug/{slug}")
    public PropertyResponse findBySlug(@PathVariable String slug) {
        return propertyService.findBySlug(slug);
    }

    @GetMapping("/property-type/{propertyTypeId}")
    public List<PropertyResponse> findByPropertyType(@PathVariable UUID propertyTypeId) {
        return propertyService.findByPropertyType(propertyTypeId);
    }

    @GetMapping("/price-range")
    public List<PropertyResponse> findByPriceRange(
            @RequestParam Long minPrice,
            @RequestParam Long maxPrice,
            @RequestParam(defaultValue = "ACTIVE") Property.PropertyStatus status
    ) {
        return propertyService.findByPriceRange(minPrice, maxPrice, status);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PropertyResponse create(@Valid @RequestBody PropertyRequest request) {
        return propertyService.create(request);
    }

    @PutMapping("/{id}")
    public PropertyResponse update(@PathVariable UUID id, @Valid @RequestBody PropertyRequest request) {
        return propertyService.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID id) {
        propertyService.delete(id);
    }
}
