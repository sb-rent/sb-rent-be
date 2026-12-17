package com.sbrent.repository;

import com.sbrent.entity.Property;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository for Property entity
 */
@Repository
public interface PropertyRepository extends JpaRepository<Property, UUID> {

    /**
     * Find properties by status
     */
    List<Property> findByStatus(Property.PropertyStatus status);

    /**
     * Find property by slug
     */
    Optional<Property> findBySlug(String slug);

    /**
     * Find active properties with eager loading of property type and media
     */
    @Query("SELECT DISTINCT p FROM Property p " +
           "LEFT JOIN FETCH p.propertyType " +
           "LEFT JOIN FETCH p.media m " +
           "WHERE p.status = :status")
    List<Property> findActivePropertiesWithDetails(@Param("status") Property.PropertyStatus status);

    /**
     * Find properties by property type
     */
    List<Property> findByPropertyTypeId(UUID propertyTypeId);

    /**
     * Find properties with price range
     */
    @Query("SELECT p FROM Property p WHERE p.basePriceCents BETWEEN :minPrice AND :maxPrice AND p.status = :status")
    List<Property> findByPriceRange(@Param("minPrice") Long minPrice, 
                                   @Param("maxPrice") Long maxPrice, 
                                   @Param("status") Property.PropertyStatus status);
}