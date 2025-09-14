package com.interiordesign.product.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Data
public class ProductResponse {
    private UUID id;
    private String name;
    private String description;
    private BigDecimal price;
    private Integer stockQuantity;
    private String sku;
    private String brand;
    private List<String> imageUrls;
    private List<String> tags;
    private String specifications;
    private String dimensions;
    private String color;
    private String material;
    private Boolean active;
    private Boolean featured;
    private CategoryResponse category;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}