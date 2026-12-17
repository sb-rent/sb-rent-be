package com.sbrent.service;

import com.sbrent.dto.PhotoAlbumRequest;
import com.sbrent.dto.PhotoAlbumResponse;
import com.sbrent.entity.PhotoAlbum;
import com.sbrent.entity.Property;
import com.sbrent.repository.PhotoAlbumRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PhotoAlbumService {

    private final PhotoAlbumRepository photoAlbumRepository;
    private final PropertyService propertyService;

    @Transactional(readOnly = true)
    public List<PhotoAlbumResponse> findAll() {
        return photoAlbumRepository.findAll().stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PhotoAlbumResponse> findByProperty(UUID propertyId) {
        return photoAlbumRepository.findByPropertyIdOrderBySortOrder(propertyId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PhotoAlbumResponse> findActiveByProperty(UUID propertyId) {
        return photoAlbumRepository.findByPropertyIdAndIsActiveTrueOrderBySortOrder(propertyId).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public PhotoAlbumResponse findById(UUID id) {
        return toResponse(findRequired(id));
    }

    @Transactional
    public PhotoAlbumResponse create(PhotoAlbumRequest request) {
        PhotoAlbum photoAlbum = new PhotoAlbum();
        applyRequest(photoAlbum, request);
        return toResponse(photoAlbumRepository.save(photoAlbum));
    }

    @Transactional
    public PhotoAlbumResponse update(UUID id, PhotoAlbumRequest request) {
        PhotoAlbum photoAlbum = findRequired(id);
        applyRequest(photoAlbum, request);
        return toResponse(photoAlbumRepository.save(photoAlbum));
    }

    @Transactional
    public void delete(UUID id) {
        photoAlbumRepository.delete(findRequired(id));
    }

    PhotoAlbum findRequired(UUID id) {
        return photoAlbumRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Photo album not found: " + id));
    }

    private void applyRequest(PhotoAlbum photoAlbum, PhotoAlbumRequest request) {
        Property property = propertyService.findRequired(request.propertyId());

        photoAlbum.setProperty(property);
        photoAlbum.setName(request.name());
        photoAlbum.setDescription(request.description());
        photoAlbum.setSortOrder(request.sortOrder() == null ? 0 : request.sortOrder());
        photoAlbum.setIsActive(request.isActive() == null || request.isActive());
    }

    private PhotoAlbumResponse toResponse(PhotoAlbum photoAlbum) {
        Property property = photoAlbum.getProperty();

        return new PhotoAlbumResponse(
                photoAlbum.getId(),
                property == null ? null : property.getId(),
                photoAlbum.getName(),
                photoAlbum.getDescription(),
                photoAlbum.getSortOrder(),
                photoAlbum.getIsActive(),
                photoAlbum.getCreatedAt(),
                photoAlbum.getUpdatedAt()
        );
    }
}
