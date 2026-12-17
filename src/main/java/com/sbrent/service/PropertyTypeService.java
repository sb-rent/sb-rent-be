package com.sbrent.service;

import com.sbrent.dto.PropertyTypeRequest;
import com.sbrent.dto.PropertyTypeResponse;
import com.sbrent.entity.PropertyType;
import com.sbrent.repository.PropertyTypeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PropertyTypeService {

    private final PropertyTypeRepository propertyTypeRepository;

    @Transactional(readOnly = true)
    public List<PropertyTypeResponse> findAll() {
        return propertyTypeRepository.findAll().stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PropertyTypeResponse> findActive() {
        return propertyTypeRepository.findByIsActiveTrueOrderBySortOrder().stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public PropertyTypeResponse findById(UUID id) {
        return toResponse(findRequired(id));
    }

    @Transactional(readOnly = true)
    public PropertyTypeResponse findByCode(String code) {
        return propertyTypeRepository.findByCode(code)
                .map(this::toResponse)
                .orElseThrow(() -> new ResourceNotFoundException("Property type not found by code: " + code));
    }

    @Transactional
    public PropertyTypeResponse create(PropertyTypeRequest request) {
        PropertyType propertyType = new PropertyType();
        applyRequest(propertyType, request);
        return toResponse(propertyTypeRepository.save(propertyType));
    }

    @Transactional
    public PropertyTypeResponse update(UUID id, PropertyTypeRequest request) {
        PropertyType propertyType = findRequired(id);
        applyRequest(propertyType, request);
        return toResponse(propertyTypeRepository.save(propertyType));
    }

    @Transactional
    public void delete(UUID id) {
        propertyTypeRepository.delete(findRequired(id));
    }

    PropertyType findRequired(UUID id) {
        return propertyTypeRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Property type not found: " + id));
    }

    private void applyRequest(PropertyType propertyType, PropertyTypeRequest request) {
        propertyType.setCode(request.code());
        propertyType.setName(request.name());
        propertyType.setDescription(request.description());
        propertyType.setIcon(request.icon());
        propertyType.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
        propertyType.setIsActive(request.isActive() == null || request.isActive());
    }

    private PropertyTypeResponse toResponse(PropertyType propertyType) {
        return new PropertyTypeResponse(
                propertyType.getId(),
                propertyType.getCode(),
                propertyType.getName(),
                propertyType.getDescription(),
                propertyType.getIcon(),
                propertyType.getSortOrder(),
                propertyType.getIsActive(),
                propertyType.getCreatedAt(),
                propertyType.getUpdatedAt()
        );
    }
}
