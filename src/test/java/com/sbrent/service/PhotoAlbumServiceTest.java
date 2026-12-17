package com.sbrent.service;

import com.sbrent.dto.PhotoAlbumRequest;
import com.sbrent.dto.PhotoAlbumResponse;
import com.sbrent.entity.PhotoAlbum;
import com.sbrent.entity.Property;
import com.sbrent.repository.PhotoAlbumRepository;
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
class PhotoAlbumServiceTest {

    @Mock
    private PhotoAlbumRepository photoAlbumRepository;

    @Mock
    private PropertyService propertyService;

    @InjectMocks
    private PhotoAlbumService photoAlbumService;

    @Test
    void createResolvesPropertyAndAppliesDefaults() {
        UUID propertyId = UUID.randomUUID();
        Property property = property(propertyId);
        PhotoAlbumRequest request = new PhotoAlbumRequest(propertyId, "Interior", "Inside photos", null, null);
        when(propertyService.findRequired(propertyId)).thenReturn(property);
        when(photoAlbumRepository.save(any(PhotoAlbum.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PhotoAlbumResponse response = photoAlbumService.create(request);

        assertThat(response.propertyId()).isEqualTo(propertyId);
        assertThat(response.name()).isEqualTo("Interior");
        assertThat(response.sortOrder()).isZero();
        assertThat(response.isActive()).isTrue();
    }

    @Test
    void updateModifiesExistingAlbum() {
        UUID id = UUID.randomUUID();
        UUID propertyId = UUID.randomUUID();
        PhotoAlbum album = album(id, property(propertyId));
        PhotoAlbumRequest request = new PhotoAlbumRequest(propertyId, "Exterior", "Outside photos", 3, false);
        when(photoAlbumRepository.findById(id)).thenReturn(Optional.of(album));
        when(propertyService.findRequired(propertyId)).thenReturn(property(propertyId));
        when(photoAlbumRepository.save(any(PhotoAlbum.class))).thenAnswer(invocation -> invocation.getArgument(0));

        PhotoAlbumResponse response = photoAlbumService.update(id, request);

        assertThat(response.id()).isEqualTo(id);
        assertThat(response.name()).isEqualTo("Exterior");
        assertThat(response.sortOrder()).isEqualTo(3);
        assertThat(response.isActive()).isFalse();
    }

    @Test
    void findActiveByPropertyReturnsMappedAlbums() {
        UUID propertyId = UUID.randomUUID();
        PhotoAlbum album = album(UUID.randomUUID(), property(propertyId));
        when(photoAlbumRepository.findByPropertyIdAndIsActiveTrueOrderBySortOrder(propertyId))
                .thenReturn(List.of(album));

        List<PhotoAlbumResponse> responses = photoAlbumService.findActiveByProperty(propertyId);

        assertThat(responses).hasSize(1);
        assertThat(responses.getFirst().propertyId()).isEqualTo(propertyId);
    }

    @Test
    void deleteThrowsWhenAlbumIsMissing() {
        UUID id = UUID.randomUUID();
        when(photoAlbumRepository.findById(id)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> photoAlbumService.delete(id))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Photo album not found");
    }

    @Test
    void deleteRemovesExistingAlbum() {
        UUID id = UUID.randomUUID();
        PhotoAlbum album = album(id, property(UUID.randomUUID()));
        when(photoAlbumRepository.findById(id)).thenReturn(Optional.of(album));

        photoAlbumService.delete(id);

        verify(photoAlbumRepository).delete(album);
    }

    private PhotoAlbum album(UUID id, Property property) {
        PhotoAlbum album = new PhotoAlbum();
        album.setId(id);
        album.setProperty(property);
        album.setName("Interior");
        album.setDescription("Inside photos");
        album.setSortOrder(1);
        album.setIsActive(true);
        return album;
    }

    private Property property(UUID id) {
        Property property = new Property();
        property.setId(id);
        return property;
    }
}
