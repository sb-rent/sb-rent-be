package com.sbrent.service;

import com.sbrent.dto.PropertyTypeRequest;
import com.sbrent.dto.PropertyTypeResponse;
import com.sbrent.entity.PropertyType;
import com.sbrent.repository.PropertyTypeRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PropertyTypeServiceTest {

    @Mock
    private PropertyTypeRepository propertyTypeRepository;

    @InjectMocks
    private PropertyTypeService propertyTypeService;

    @Test
    void findActiveReturnsMappedResponses() {
        PropertyType propertyType = propertyType(UUID.randomUUID(), "APARTMENT", "Apartment");
        when(propertyTypeRepository.findByIsActiveTrueOrderBySortOrder()).thenReturn(List.of(propertyType));

        List<PropertyTypeResponse> responses = propertyTypeService.findActive();

        assertThat(responses).hasSize(1);
        assertThat(responses.getFirst().id()).isEqualTo(propertyType.getId());
        assertThat(responses.getFirst().code()).isEqualTo("APARTMENT");
        assertThat(responses.getFirst().name()).isEqualTo("Apartment");
    }

    @Test
    void createAppliesDefaultsAndSaves() {
        PropertyTypeRequest request = new PropertyTypeRequest(
                "HOUSE",
                "House",
                "Detached house",
                "home",
                null,
                null
        );
        when(propertyTypeRepository.save(any(PropertyType.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PropertyTypeResponse response = propertyTypeService.create(request);

        assertThat(response.code()).isEqualTo("HOUSE");
        assertThat(response.name()).isEqualTo("House");
        assertThat(response.sortOrder()).isZero();
        assertThat(response.isActive()).isTrue();
    }

    @Test
    void updateModifiesExistingPropertyType() {
        UUID id = UUID.randomUUID();
        PropertyType propertyType = propertyType(id, "OLD", "Old");
        PropertyTypeRequest request = new PropertyTypeRequest(
                "VILLA",
                "Villa",
                "Luxury villa",
                "villa",
                10,
                false
        );
        when(propertyTypeRepository.findById(id)).thenReturn(Optional.of(propertyType));
        when(propertyTypeRepository.save(any(PropertyType.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PropertyTypeResponse response = propertyTypeService.update(id, request);

        assertThat(response.id()).isEqualTo(id);
        assertThat(response.code()).isEqualTo("VILLA");
        assertThat(response.sortOrder()).isEqualTo(10);
        assertThat(response.isActive()).isFalse();
    }

    @Test
    void findByCodeThrowsWhenMissing() {
        when(propertyTypeRepository.findByCode("UNKNOWN")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> propertyTypeService.findByCode("UNKNOWN"))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Property type not found by code");
    }

    @Test
    void deleteRemovesExistingPropertyType() {
        UUID id = UUID.randomUUID();
        PropertyType propertyType = propertyType(id, "STUDIO", "Studio");
        when(propertyTypeRepository.findById(id)).thenReturn(Optional.of(propertyType));

        propertyTypeService.delete(id);

        verify(propertyTypeRepository).delete(propertyType);
    }

    private PropertyType propertyType(UUID id, String code, String name) {
        PropertyType propertyType = new PropertyType();
        propertyType.setId(id);
        propertyType.setCode(code);
        propertyType.setName(name);
        propertyType.setDescription("Description");
        propertyType.setIcon("icon");
        propertyType.setSortOrder(1);
        propertyType.setIsActive(true);
        return propertyType;
    }
}
