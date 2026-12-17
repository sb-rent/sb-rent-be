package com.sbrent.repository;

import com.sbrent.entity.Media;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository for Media entity
 */
@Repository
public interface MediaRepository extends JpaRepository<Media, UUID> {

    /**
     * Find media by property ID ordered by sort order
     */
    List<Media> findByPropertyIdOrderBySortOrder(UUID propertyId);

    /**
     * Find cover media for a property
     */
    Optional<Media> findByPropertyIdAndIsCoverTrue(UUID propertyId);

    /**
     * Find media by property and media type
     */
    List<Media> findByPropertyIdAndMediaTypeOrderBySortOrder(UUID propertyId, Media.MediaType mediaType);

    /**
     * Find media by album
     */
    List<Media> findByAlbumIdOrderBySortOrder(UUID albumId);

    /**
     * Find all photos for a property (excluding videos)
     */
    List<Media> findByPropertyIdAndMediaTypeInOrderBySortOrder(UUID propertyId, List<Media.MediaType> mediaTypes);
}