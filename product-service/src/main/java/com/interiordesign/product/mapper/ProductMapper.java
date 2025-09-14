package com.interiordesign.product.mapper;

import com.interiordesign.product.dto.CategoryResponse;
import com.interiordesign.product.dto.ProductRequest;
import com.interiordesign.product.dto.ProductResponse;
import com.interiordesign.product.entity.Product;
import org.springframework.stereotype.Component;

@Component
public class ProductMapper {
    
    public ProductResponse toResponse(Product product) {
        if (product == null) {
            return null;
        }
        
        ProductResponse response = new ProductResponse();
        response.setId(product.getId());
        response.setName(product.getName());
        response.setDescription(product.getDescription());
        response.setPrice(product.getPrice());
        response.setStockQuantity(product.getStockQuantity());
        response.setSku(product.getSku());
        response.setBrand(product.getBrand());
        response.setImageUrls(product.getImageUrls());
        response.setTags(product.getTags());
        response.setSpecifications(product.getSpecifications());
        response.setDimensions(product.getDimensions());
        response.setColor(product.getColor());
        response.setMaterial(product.getMaterial());
        response.setActive(product.getActive());
        response.setFeatured(product.getFeatured());
        response.setCreatedAt(product.getCreatedAt());
        response.setUpdatedAt(product.getUpdatedAt());
        
        if (product.getCategory() != null) {
            CategoryResponse categoryResponse = new CategoryResponse();
            categoryResponse.setId(product.getCategory().getId());
            categoryResponse.setName(product.getCategory().getName());
            categoryResponse.setDescription(product.getCategory().getDescription());
            categoryResponse.setImageUrl(product.getCategory().getImageUrl());
            categoryResponse.setActive(product.getCategory().getActive());
            categoryResponse.setCreatedAt(product.getCategory().getCreatedAt());
            categoryResponse.setUpdatedAt(product.getCategory().getUpdatedAt());
            response.setCategory(categoryResponse);
        }
        
        return response;
    }
    
    public Product toEntity(ProductRequest request) {
        if (request == null) {
            return null;
        }
        
        Product product = new Product();
        product.setName(request.getName());
        product.setDescription(request.getDescription());
        product.setPrice(request.getPrice());
        product.setStockQuantity(request.getStockQuantity());
        product.setSku(request.getSku());
        product.setBrand(request.getBrand());
        product.setImageUrls(request.getImageUrls());
        product.setTags(request.getTags());
        product.setSpecifications(request.getSpecifications());
        product.setDimensions(request.getDimensions());
        product.setColor(request.getColor());
        product.setMaterial(request.getMaterial());
        product.setFeatured(request.getFeatured());
        product.setActive(true); // Default value
        
        return product;
    }
    
    public void updateEntityFromRequest(ProductRequest request, Product product) {
        if (request == null || product == null) {
            return;
        }
        
        if (request.getName() != null) {
            product.setName(request.getName());
        }
        if (request.getDescription() != null) {
            product.setDescription(request.getDescription());
        }
        if (request.getPrice() != null) {
            product.setPrice(request.getPrice());
        }
        if (request.getStockQuantity() != null) {
            product.setStockQuantity(request.getStockQuantity());
        }
        if (request.getSku() != null) {
            product.setSku(request.getSku());
        }
        if (request.getBrand() != null) {
            product.setBrand(request.getBrand());
        }
        if (request.getImageUrls() != null) {
            product.setImageUrls(request.getImageUrls());
        }
        if (request.getTags() != null) {
            product.setTags(request.getTags());
        }
        if (request.getSpecifications() != null) {
            product.setSpecifications(request.getSpecifications());
        }
        if (request.getDimensions() != null) {
            product.setDimensions(request.getDimensions());
        }
        if (request.getColor() != null) {
            product.setColor(request.getColor());
        }
        if (request.getMaterial() != null) {
            product.setMaterial(request.getMaterial());
        }
        if (request.getFeatured() != null) {
            product.setFeatured(request.getFeatured());
        }
    }
}