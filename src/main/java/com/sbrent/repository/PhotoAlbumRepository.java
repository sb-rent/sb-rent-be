package com.sbrent.repository;

import com.sbrent.entity.PhotoAlbum;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

/**
 * Repository for PhotoAlbum entity
 */
@Repository
public interface PhotoAlbumRepository extends JpaRepository<PhotoAlbum, UUID> {

    /**
     * Find photo albums by property ID ordered by sort order
     */
    List<PhotoAlbum> findByPropertyIdOrderBySortOrder(UUID propertyId);

    /**
     * Find active photo albums by property ID
     */
    List<PhotoAlbum> findByPropertyIdAndIsActiveTrueOrderBySortOrder(UUID propertyId);

    /**
     * Find photo album by property and name
     */
    PhotoAlbum findByPropertyIdAndName(UUID propertyId, String name);
}