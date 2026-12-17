package com.sbrent.controller;

import com.sbrent.dto.PhotoAlbumRequest;
import com.sbrent.dto.PhotoAlbumResponse;
import com.sbrent.service.PhotoAlbumService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/photo-albums")
@RequiredArgsConstructor
public class PhotoAlbumController {

    private final PhotoAlbumService photoAlbumService;

    @GetMapping
    public List<PhotoAlbumResponse> findAll() {
        return photoAlbumService.findAll();
    }

    @GetMapping("/{id}")
    public PhotoAlbumResponse findById(@PathVariable UUID id) {
        return photoAlbumService.findById(id);
    }

    @GetMapping("/property/{propertyId}")
    public List<PhotoAlbumResponse> findByProperty(@PathVariable UUID propertyId) {
        return photoAlbumService.findByProperty(propertyId);
    }

    @GetMapping("/property/{propertyId}/active")
    public List<PhotoAlbumResponse> findActiveByProperty(@PathVariable UUID propertyId) {
        return photoAlbumService.findActiveByProperty(propertyId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PhotoAlbumResponse create(@Valid @RequestBody PhotoAlbumRequest request) {
        return photoAlbumService.create(request);
    }

    @PutMapping("/{id}")
    public PhotoAlbumResponse update(@PathVariable UUID id, @Valid @RequestBody PhotoAlbumRequest request) {
        return photoAlbumService.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID id) {
        photoAlbumService.delete(id);
    }
}
