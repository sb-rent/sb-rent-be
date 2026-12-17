package com.sbrent.service;

import com.sbrent.dto.MediaRequest;
import com.sbrent.dto.MediaResponse;
import com.sbrent.entity.Media;
import com.sbrent.entity.PhotoAlbum;
import com.sbrent.entity.Property;
import com.sbrent.repository.MediaRepository;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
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
class MediaServiceTest {

    @Mock
    private MediaRepository mediaRepository;

    @Mock
    private PropertyService propertyService;

    @Mock
    private PhotoAlbumService photoAlbumService;

    @InjectMocks
    private MediaService mediaService;

    @Test
    void createResolvesRelationshipsAndAppliesDefaults() {
        UUID propertyId = UUID.randomUUID();
        UUID albumId = UUID.randomUUID();
        Property property = property(propertyId);
        PhotoAlbum album = album(albumId, property);
        MediaRequest request = request(propertyId, albumId, null, null);
        when(propertyService.findRequired(propertyId)).thenReturn(property);
        when(photoAlbumService.findRequired(albumId)).thenReturn(album);
        when(mediaRepository.save(any(Media.class))).thenAnswer(invocation -> invocation.getArgument(0));

        MediaResponse response = mediaService.create(request);

        assertThat(response.propertyId()).isEqualTo(propertyId);
        assertThat(response.albumId()).isEqualTo(albumId);
        assertThat(response.mediaType()).isEqualTo(Media.MediaType.PHOTO);
        assertThat(response.sortOrder()).isZero();
        assertThat(response.isCover()).isFalse();
    }

    @Test
    void createRejectsAlbumFromDifferentProperty() {
        UUID propertyId = UUID.randomUUID();
        UUID albumId = UUID.randomUUID();
        Property property = property(propertyId);
        PhotoAlbum album = album(albumId, property(UUID.randomUUID()));
        MediaRequest request = request(propertyId, albumId, 1, true);
        when(propertyService.findRequired(propertyId)).thenReturn(property);
        when(photoAlbumService.findRequired(albumId)).thenReturn(album);

        assertThatThrownBy(() -> mediaService.create(request))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Album does not belong to property");
    }

    @Test
    void updateModifiesExistingMedia() {
        UUID id = UUID.randomUUID();
        UUID propertyId = UUID.randomUUID();
        Media media = media(id, property(propertyId), null);
        MediaRequest request = request(propertyId, null, 5, true);
        when(mediaRepository.findById(id)).thenReturn(Optional.of(media));
        when(propertyService.findRequired(propertyId)).thenReturn(property(propertyId));
        when(mediaRepository.save(any(Media.class))).thenAnswer(invocation -> invocation.getArgument(0));

        MediaResponse response = mediaService.update(id, request);

        assertThat(response.id()).isEqualTo(id);
        assertThat(response.sortOrder()).isEqualTo(5);
        assertThat(response.isCover()).isTrue();
        assertThat(response.albumId()).isNull();
    }

    @Test
    @SuppressWarnings("unchecked")
    void findPhotosByPropertyUsesPhotoMediaTypes() {
        UUID propertyId = UUID.randomUUID();
        ArgumentCaptor<List<Media.MediaType>> mediaTypesCaptor = ArgumentCaptor.forClass(List.class);
        when(mediaRepository.findByPropertyIdAndMediaTypeInOrderBySortOrder(any(), any())).thenReturn(List.of());

        mediaService.findPhotosByProperty(propertyId);

        verify(mediaRepository).findByPropertyIdAndMediaTypeInOrderBySortOrder(
                org.mockito.ArgumentMatchers.eq(propertyId),
                mediaTypesCaptor.capture()
        );
        assertThat(mediaTypesCaptor.getValue()).containsExactly(Media.MediaType.PHOTO, Media.MediaType.PHOTO_360);
    }

    @Test
    void findCoverByPropertyThrowsWhenMissing() {
        UUID propertyId = UUID.randomUUID();
        when(mediaRepository.findByPropertyIdAndIsCoverTrue(propertyId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> mediaService.findCoverByProperty(propertyId))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("Cover media not found");
    }

    @Test
    void deleteRemovesExistingMedia() {
        UUID id = UUID.randomUUID();
        Media media = media(id, property(UUID.randomUUID()), null);
        when(mediaRepository.findById(id)).thenReturn(Optional.of(media));

        mediaService.delete(id);

        verify(mediaRepository).delete(media);
    }

    private MediaRequest request(UUID propertyId, UUID albumId, Integer sortOrder, Boolean isCover) {
        return new MediaRequest(
                propertyId,
                albumId,
                Media.MediaType.PHOTO,
                "https://example.com/photo.jpg",
                "photo.jpg",
                1024L,
                "image/jpeg",
                800,
                600,
                null,
                sortOrder,
                isCover,
                "Alt text"
        );
    }

    private Media media(UUID id, Property property, PhotoAlbum album) {
        Media media = new Media();
        media.setId(id);
        media.setProperty(property);
        media.setAlbum(album);
        media.setMediaType(Media.MediaType.PHOTO);
        media.setUrl("https://example.com/photo.jpg");
        media.setFileName("photo.jpg");
        media.setFileSizeBytes(1024L);
        media.setMimeType("image/jpeg");
        media.setWidth(800);
        media.setHeight(600);
        media.setSortOrder(1);
        media.setIsCover(false);
        media.setAltText("Alt text");
        return media;
    }

    private PhotoAlbum album(UUID id, Property property) {
        PhotoAlbum album = new PhotoAlbum();
        album.setId(id);
        album.setProperty(property);
        return album;
    }

    private Property property(UUID id) {
        Property property = new Property();
        property.setId(id);
        return property;
    }
}
