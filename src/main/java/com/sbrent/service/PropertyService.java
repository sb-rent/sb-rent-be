package com.sbrent.service;

import com.sbrent.dto.PropertyRequest;
import com.sbrent.dto.PropertyResponse;
import com.sbrent.entity.Property;
import com.sbrent.entity.PropertyType;
import com.sbrent.repository.PropertyRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PropertyService {

    private final PropertyRepository propertyRepository;
    private final PropertyTypeService propertyTypeService;

    @Transactional(readOnly = true)
    public List<PropertyResponse> findAll() {
        return propertyRepository.findAll().stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PropertyResponse> findByStatus(Property.PropertyStatus status) {
        return propertyRepository.findByStatus(status).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PropertyResponse> findActiveWithDetails() {
        return propertyRepository.findActivePropertiesWithDetails(Property.PropertyStatus.ACTIVE).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PropertyResponse> findByPropertyType(UUID propertyTypeId) {
        return propertyRepository.findByPropertyTypeId(propertyTypeId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PropertyResponse> findByPriceRange(Long minPrice, Long maxPrice, Property.PropertyStatus status) {
        return propertyRepository.findByPriceRange(minPrice, maxPrice, status).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public PropertyResponse findById(UUID id) {
        return toResponse(findRequired(id));
    }

    @Transactional(readOnly = true)
    public PropertyResponse findBySlug(String slug) {
        return propertyRepository.findBySlug(slug)
                .map(this::toResponse)
                .orElseThrow(() -> new ResourceNotFoundException("Property not found by slug: " + slug));
    }

    @Transactional
    public PropertyResponse create(PropertyRequest request) {
        Property property = new Property();
        applyRequest(property, request);
        return toResponse(propertyRepository.save(property));
    }

    @Transactional
    public PropertyResponse update(UUID id, PropertyRequest request) {
        Property property = findRequired(id);
        applyRequest(property, request);
        return toResponse(propertyRepository.save(property));
    }

    @Transactional
    public void delete(UUID id) {
        propertyRepository.delete(findRequired(id));
    }

    Property findRequired(UUID id) {
        return propertyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Property not found: " + id));
    }

    private void applyRequest(Property property, PropertyRequest request) {
        PropertyType propertyType = propertyTypeService.findRequired(request.propertyTypeId());

        property.setOwnerId(request.ownerId());
        property.setContactId(request.contactId());
        property.setLocationId(request.locationId());
        property.setPropertyType(propertyType);
        property.setTitle(request.title());
        property.setShortDescription(request.shortDescription());
        property.setFullDescription(request.fullDescription());
        property.setStatus(request.status() == null ? Property.PropertyStatus.DRAFT : request.status());
        property.setAreaM2(request.areaM2());
        property.setRoomsCount(request.roomsCount());
        property.setBathroomsCount(request.bathroomsCount());
        property.setFloorNumber(request.floorNumber());
        property.setMaxGuests(request.maxGuests());
        property.setYearBuilt(request.yearBuilt());
        property.setSlug(request.slug());
        property.setMetaTitle(request.metaTitle());
        property.setMetaDescription(request.metaDescription());
        property.setBasePriceCents(request.basePriceCents());
        property.setCurrency(request.currency() == null ? "USD" : request.currency());
        property.setPublishedAt(request.publishedAt());
        property.setExpiresAt(request.expiresAt());
        property.setCreatedBy(request.createdBy());
        property.setUpdatedBy(request.updatedBy());
    }

    private PropertyResponse toResponse(Property property) {
        PropertyType propertyType = property.getPropertyType();

        return new PropertyResponse(
                property.getId(),
                property.getOwnerId(),
                property.getContactId(),
                property.getLocationId(),
                propertyType == null ? null : propertyType.getId(),
                propertyType == null ? null : propertyType.getCode(),
                propertyType == null ? null : propertyType.getName(),
                property.getTitle(),
                property.getShortDescription(),
                property.getFullDescription(),
                property.getStatus(),
                property.getAreaM2(),
                property.getRoomsCount(),
                property.getBathroomsCount(),
                property.getFloorNumber(),
                property.getMaxGuests(),
                property.getYearBuilt(),
                property.getSlug(),
                property.getMetaTitle(),
                property.getMetaDescription(),
                property.getBasePriceCents(),
                property.getCurrency(),
                property.getPublishedAt(),
                property.getExpiresAt(),
                property.getCreatedAt(),
                property.getUpdatedAt(),
                property.getCreatedBy(),
                property.getUpdatedBy()
        );
    }
}
