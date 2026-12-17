package com.sbrent.controller;

import com.sbrent.dto.MediaRequest;
import com.sbrent.dto.MediaResponse;
import com.sbrent.entity.Media;
import com.sbrent.service.MediaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/media")
@RequiredArgsConstructor
public class MediaController {

    private final MediaService mediaService;

    @GetMapping
    public List<MediaResponse> findAll() {
        return mediaService.findAll();
    }

    @GetMapping("/{id}")
    public MediaResponse findById(@PathVariable UUID id) {
        return mediaService.findById(id);
    }

    @GetMapping("/property/{propertyId}")
    public List<MediaResponse> findByProperty(@PathVariable UUID propertyId) {
        return mediaService.findByProperty(propertyId);
    }

    @GetMapping("/property/{propertyId}/cover")
    public MediaResponse findCoverByProperty(@PathVariable UUID propertyId) {
        return mediaService.findCoverByProperty(propertyId);
    }

    @GetMapping("/property/{propertyId}/type/{mediaType}")
    public List<MediaResponse> findByPropertyAndType(
            @PathVariable UUID propertyId,
            @PathVariable Media.MediaType mediaType
    ) {
        return mediaService.findByPropertyAndType(propertyId, mediaType);
    }

    @GetMapping("/property/{propertyId}/photos")
    public List<MediaResponse> findPhotosByProperty(@PathVariable UUID propertyId) {
        return mediaService.findPhotosByProperty(propertyId);
    }

    @GetMapping("/album/{albumId}")
    public List<MediaResponse> findByAlbum(@PathVariable UUID albumId) {
        return mediaService.findByAlbum(albumId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public MediaResponse create(@Valid @RequestBody MediaRequest request) {
        return mediaService.create(request);
    }

    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public MediaResponse uploadPhoto(
            @RequestParam UUID propertyId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(required = false, defaultValue = "false") Boolean isCover,
            @RequestParam(required = false, defaultValue = "0") Integer sortOrder,
            @RequestParam(required = false) String altText
    ) {
        return mediaService.uploadPhoto(propertyId, file, isCover, sortOrder, altText);
    }

    @PutMapping("/{id}")
    public MediaResponse update(@PathVariable UUID id, @Valid @RequestBody MediaRequest request) {
        return mediaService.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID id) {
        mediaService.delete(id);
    }
}
