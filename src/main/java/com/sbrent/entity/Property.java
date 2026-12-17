package com.sbrent.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

/**
 * Property Entity - main entity for rental properties
 */
@Entity
@Table(name = "properties", schema = "vokh_dev")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Property {

    @Id
    @GeneratedValue
    private UUID id;

    // Foreign key relationships
    @Column(name = "owner_id")
    private UUID ownerId;

    @Column(name = "contact_id")
    private UUID contactId;

    @Column(name = "location_id")
    private UUID locationId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "property_type_id", nullable = false)
    private PropertyType propertyType;

    // Basic information
    @Column(name = "title", nullable = false)
    private String title;

    @Column(name = "short_description")
    private String shortDescription;

    @Column(name = "full_description")
    private String fullDescription;

    // Status and lifecycle
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false)
    @Builder.Default
    private PropertyStatus status = PropertyStatus.DRAFT;

    // Property characteristics
    @Column(name = "area_m2", precision = 8, scale = 2)
    private BigDecimal areaM2;

    @Column(name = "rooms_count")
    private Integer roomsCount;

    @Column(name = "bathrooms_count")
    private Integer bathroomsCount;

    @Column(name = "floor_number")
    private Integer floorNumber;

    @Column(name = "max_guests")
    private Integer maxGuests;

    @Column(name = "year_built")
    private Integer yearBuilt;

    // SEO and metadata
    @Column(name = "slug", unique = true)
    private String slug;

    @Column(name = "meta_title")
    private String metaTitle;

    @Column(name = "meta_description")
    private String metaDescription;

    // Pricing (base daily rate in cents)
    @Column(name = "base_price_cents")
    private Long basePriceCents;

    @Column(name = "currency", length = 3)
    @Builder.Default
    private String currency = "USD";

    // Publishing
    @Column(name = "published_at")
    private OffsetDateTime publishedAt;

    @Column(name = "expires_at")
    private OffsetDateTime expiresAt;

    // Audit fields
    @CreationTimestamp
    @Column(name = "created_at", nullable = false)
    private OffsetDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private OffsetDateTime updatedAt;

    @Column(name = "created_by")
    private UUID createdBy;

    @Column(name = "updated_by")
    private UUID updatedBy;

    // Relationships
    @OneToMany(mappedBy = "property", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<Media> media;

    @OneToMany(mappedBy = "property", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<PhotoAlbum> photoAlbums;

    /**
     * Property status enum
     */
    public enum PropertyStatus {
        ACTIVE, INACTIVE, DRAFT, ARCHIVED
    }
}