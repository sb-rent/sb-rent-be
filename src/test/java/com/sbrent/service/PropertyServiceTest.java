package com.sbrent.service;

import com.sbrent.dto.PropertyRequest;
import com.sbrent.dto.PropertyResponse;
import com.sbrent.entity.Property;
import com.sbrent.entity.PropertyType;
import com.sbrent.repository.PropertyRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PropertyServiceTest {

    @Mock
    private PropertyRepository propertyRepository;

    @Mock
    private PropertyTypeService propertyTypeService;

    @InjectMocks
    private PropertyService propertyService;

    @Test
    void createResolvesPropertyTypeAndAppliesDefaults() {
        UUID propertyTypeId = UUID.randomUUID();
        PropertyType propertyType = propertyType(propertyTypeId);
        PropertyRequest request = request(propertyTypeId, null, null);
        when(propertyTypeService.findRequired(propertyTypeId)).thenReturn(propertyType);
        when(propertyRepository.save(any(Property.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PropertyResponse response = propertyService.create(request);

        assertThat(response.title()).isEqualTo("Cozy apartment");
        assertThat(response.propertyTypeId()).isEqualTo(propertyTypeId);
        assertThat(response.propertyTypeCode()).isEqualTo("APARTMENT");
        assertThat(response.status()).isEqualTo(Property.PropertyStatus.DRAFT);
        assertThat(response.currency()).isEqualTo("USD");
    }

    @Test
    void updateModifiesExistingProperty() {
        UUID id = UUID.randomUUID();
        UUID propertyTypeId = UUID.randomUUID();
        Property property = property(id, propertyType(propertyTypeId));
        PropertyRequest request = request(propertyTypeId, Property.PropertyStatus.ACTIVE, "EUR");
        when(propertyRepository.findById(id)).thenReturn(Optional.of(property));
        when(propertyTypeService.findRequired(propertyTypeId)).thenReturn(propertyType(propertyTypeId));
        when(propertyRepository.save(any(Property.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PropertyResponse response = propertyService.update(id, request);

        assertThat(response.id()).isEqualTo(id);
        assertThat(response.status()).isEqualTo(Property.PropertyStatus.ACTIVE);
        assertThat(response.currency()).isEqualTo("EUR");
        assertThat(response.basePriceCents()).isEqualTo(500_00L);
    }

    @Test
    void findBySlugReturnsMappedProperty() {
        Property property = property(UUID.randomUUID(), propertyType(UUID.randomUUID()));
        when(propertyRepository.findBySlug("cozy-apartment")).thenReturn(Optional.of(property));

        PropertyResponse response = propertyService.findBySlug("cozy-apartment");

        assertThat(response.id()).isEqualTo(property.getId());
        assertThat(response.slug()).isEqualTo("cozy-apartment");
    }

    @Test
    void findByPriceRangeDelegatesToRepository() {
        Property property = property(UUID.randomUUID(), propertyType(UUID.randomUUID()));
        when(propertyRepository.findByPriceRange(100_00L, 500_00L, Property.PropertyStatus.ACTIVE))
                .thenReturn(List.of(property));

        List<PropertyResponse> responses = propertyService.findByPriceRange(
                100_00L,
                500_00L,
                Property.PropertyStatus.ACTIVE
        );

        assertThat(responses).hasSize(1);
        verify(propertyRepository).findByPriceRange(100_00L, 500_00L, Property.PropertyStatus.ACTIVE);
    }

    @Test
    void findByIdThrowsWhenMissing() {
        UUID id = UUID.randomUUID();
        when(propertyRepository.findById(id)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> propertyService.findById(id))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Property not found");
    }

    private PropertyRequest request(UUID propertyTypeId, Property.PropertyStatus status, String currency) {
        return new PropertyRequest(
                null,
                null,
                null,
                propertyTypeId,
                "Cozy apartment",
                "Short description",
                "Full description",
                status,
                BigDecimal.valueOf(42.5),
                2,
                1,
                4,
                4,
                2020,
                "cozy-apartment",
                "Meta title",
                "Meta description",
                500_00L,
                currency,
                null,
                null,
                UUID.randomUUID(),
                UUID.randomUUID()
        );
    }

    private Property property(UUID id, PropertyType propertyType) {
        Property property = new Property();
        property.setId(id);
        property.setOwnerId(UUID.randomUUID());
        property.setContactId(UUID.randomUUID());
        property.setLocationId(UUID.randomUUID());
        property.setPropertyType(propertyType);
        property.setTitle("Cozy apartment");
        property.setShortDescription("Short description");
        property.setFullDescription("Full description");
        property.setStatus(Property.PropertyStatus.ACTIVE);
        property.setAreaM2(BigDecimal.valueOf(42.5));
        property.setRoomsCount(2);
        property.setBathroomsCount(1);
        property.setFloorNumber(4);
        property.setMaxGuests(4);
        property.setYearBuilt(2020);
        property.setSlug("cozy-apartment");
        property.setMetaTitle("Meta title");
        property.setMetaDescription("Meta description");
        property.setBasePriceCents(500_00L);
        property.setCurrency("USD");
        property.setCreatedBy(UUID.randomUUID());
        property.setUpdatedBy(UUID.randomUUID());
        return property;
    }

    private PropertyType propertyType(UUID id) {
        PropertyType propertyType = new PropertyType();
        propertyType.setId(id);
        propertyType.setCode("APARTMENT");
        propertyType.setName("Apartment");
        return propertyType;
    }
}
