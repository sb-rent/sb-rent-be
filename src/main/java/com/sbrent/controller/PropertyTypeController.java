package com.sbrent.controller;

import com.sbrent.dto.PropertyTypeRequest;
import com.sbrent.dto.PropertyTypeResponse;
import com.sbrent.service.PropertyTypeService;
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
@RequestMapping("/api/property-types")
@RequiredArgsConstructor
public class PropertyTypeController {

    private final PropertyTypeService propertyTypeService;

    @GetMapping
    public List<PropertyTypeResponse> findAll() {
        return propertyTypeService.findAll();
    }

    @GetMapping("/active")
    public List<PropertyTypeResponse> findActive() {
        return propertyTypeService.findActive();
    }

    @GetMapping("/{id}")
    public PropertyTypeResponse findById(@PathVariable UUID id) {
        return propertyTypeService.findById(id);
    }

    @GetMapping("/code/{code}")
    public PropertyTypeResponse findByCode(@PathVariable String code) {
        return propertyTypeService.findByCode(code);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public PropertyTypeResponse create(@Valid @RequestBody PropertyTypeRequest request) {
        return propertyTypeService.create(request);
    }

    @PutMapping("/{id}")
    public PropertyTypeResponse update(@PathVariable UUID id, @Valid @RequestBody PropertyTypeRequest request) {
        return propertyTypeService.update(id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable UUID id) {
        propertyTypeService.delete(id);
    }
}
