package com.interiordesign.product.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

@Data
public class ProductRequest {
    
    @NotBlank(message = "Product name is required")
    @Size(min = 2, max = 200, message = "Product name must be between 2 and 200 characters")
    private String name;
    
    @Size(max = 2000, message = "Description must not exceed 2000 characters")
    private String description;
    
    @NotNull(message = "Price is required")
    @DecimalMin(value = "0.0", inclusive = false, message = "Price must be greater than 0")
    @Digits(integer = 8, fraction = 2, message = "Price must be a valid amount")
    private BigDecimal price;
    
    @NotNull(message = "Stock quantity is required")
    @Min(value = 0, message = "Stock quantity must be 0 or greater")
    private Integer stockQuantity;
    
    private String sku;
    
    @Size(max = 100, message = "Brand must not exceed 100 characters")
    private String brand;
    
    private List<String> imageUrls;
    
    private List<String> tags;
    
    @Size(max = 2000, message = "Specifications must not exceed 2000 characters")
    private String specifications;
    
    @Size(max = 100, message = "Dimensions must not exceed 100 characters")
    private String dimensions;
    
    @Size(max = 50, message = "Color must not exceed 50 characters")
    private String color;
    
    @Size(max = 50, message = "Material must not exceed 50 characters")
    private String material;
    
    private Boolean featured = false;
    
    @NotNull(message = "Category ID is required")
    private UUID categoryId;
}