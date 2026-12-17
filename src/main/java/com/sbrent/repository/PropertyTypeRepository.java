package com.sbrent.repository;

import com.sbrent.entity.PropertyType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository for PropertyType entity
 */
@Repository
public interface PropertyTypeRepository extends JpaRepository<PropertyType, UUID> {

    /**
     * Find property type by code
     */
    Optional<PropertyType> findByCode(String code);

    /**
     * Find all active property types ordered by sort order
     */
    List<PropertyType> findByIsActiveTrueOrderBySortOrder();

    /**
     * Find property type by name (case insensitive)
     */
    Optional<PropertyType> findByNameIgnoreCase(String name);
}