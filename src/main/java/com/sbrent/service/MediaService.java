package com.sbrent.service;

import com.sbrent.dto.MediaRequest;
import com.sbrent.dto.MediaResponse;
import com.sbrent.entity.Media;
import com.sbrent.entity.PhotoAlbum;
import com.sbrent.entity.Property;
import com.sbrent.repository.MediaRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class MediaService {

    private final MediaRepository mediaRepository;
    private final PropertyService propertyService;
    private final PhotoAlbumService photoAlbumService;
    private final FileStorageService fileStorageService;

    @Transactional(readOnly = true)
    public List<MediaResponse> findAll() {
        return mediaRepository.findAll().stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<MediaResponse> findByProperty(UUID propertyId) {
        return mediaRepository.findByPropertyIdOrderBySortOrder(propertyId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public MediaResponse findCoverByProperty(UUID propertyId) {
        return mediaRepository.findByPropertyIdAndIsCoverTrue(propertyId)
                .map(this::toResponse)
                .orElseThrow(() -> new ResourceNotFoundException("Cover media not found for property: " + propertyId));
    }

    @Transactional(readOnly = true)
    public List<MediaResponse> findByPropertyAndType(UUID propertyId, Media.MediaType mediaType) {
        return mediaRepository.findByPropertyIdAndMediaTypeOrderBySortOrder(propertyId, mediaType).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<MediaResponse> findPhotosByProperty(UUID propertyId) {
        return mediaRepository.findByPropertyIdAndMediaTypeInOrderBySortOrder(
                        propertyId,
                        List.of(Media.MediaType.PHOTO, Media.MediaType.PHOTO_360)
                ).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<MediaResponse> findByAlbum(UUID albumId) {
        return mediaRepository.findByAlbumIdOrderBySortOrder(albumId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public MediaResponse findById(UUID id) {
        return toResponse(findRequired(id));
    }

    @Transactional
    public MediaResponse create(MediaRequest request) {
        Media media = new Media();
        applyRequest(media, request);
        return toResponse(mediaRepository.save(media));
    }

    @Transactional
    public MediaResponse uploadPhoto(
            UUID propertyId,
            MultipartFile file,
            Boolean isCover,
            Integer sortOrder,
            String altText
    ) {
        Property property = propertyService.findRequired(propertyId);
        FileStorageService.StoredFile storedFile = fileStorageService.storeImage(file);

        Media media = new Media();
        media.setProperty(property);
        media.setMediaType(Media.MediaType.PHOTO);
        media.setUrl(storedFile.publicUrl());
        media.setFileName(storedFile.originalFileName());
        media.setFileSizeBytes(storedFile.fileSizeBytes());
        media.setMimeType(storedFile.mimeType());
        media.setSortOrder(sortOrder == null ? 0 : sortOrder);
        media.setIsCover(isCover != null && isCover);
        media.setAltText(altText);

        if (Boolean.TRUE.equals(isCover)) {
            mediaRepository.findByPropertyIdAndIsCoverTrue(propertyId)
                    .ifPresent(existingCover -> {
                        existingCover.setIsCover(false);
                        mediaRepository.save(existingCover);
                    });
        }

        return toResponse(mediaRepository.save(media));
    }

    @Transactional
    public MediaResponse update(UUID id, MediaRequest request) {
        Media media = findRequired(id);
        applyRequest(media, request);
        return toResponse(mediaRepository.save(media));
    }

    @Transactional
    public void delete(UUID id) {
        mediaRepository.delete(findRequired(id));
    }

    private Media findRequired(UUID id) {
        return mediaRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Media not found: " + id));
    }

    private void applyRequest(Media media, MediaRequest request) {
        Property property = propertyService.findRequired(request.propertyId());
        PhotoAlbum album = request.albumId() == null ? null : photoAlbumService.findRequired(request.albumId());

        if (album != null && !album.getProperty().getId().equals(property.getId())) {
            throw new IllegalArgumentException("Album does not belong to property: " + property.getId());
        }

        media.setProperty(property);
        media.setAlbum(album);
        media.setMediaType(request.mediaType());
        media.setUrl(request.url());
        media.setFileName(request.fileName());
        media.setFileSizeBytes(request.fileSizeBytes());
        media.setMimeType(request.mimeType());
        media.setWidth(request.width());
        media.setHeight(request.height());
        media.setDurationSeconds(request.durationSeconds());
        media.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
        media.setIsCover(request.isCover() != null && request.isCover());
        media.setAltText(request.altText());
    }

    private MediaResponse toResponse(Media media) {
        Property property = media.getProperty();
        PhotoAlbum album = media.getAlbum();

        return new MediaResponse(
                media.getId(),
                property == null ? null : property.getId(),
                album == null ? null : album.getId(),
                media.getMediaType(),
                media.getUrl(),
                media.getFileName(),
                media.getFileSizeBytes(),
                media.getMimeType(),
                media.getWidth(),
                media.getHeight(),
                media.getDurationSeconds(),
                media.getSortOrder(),
                media.getIsCover(),
                media.getAltText(),
                media.getCreatedAt()
        );
    }
}
