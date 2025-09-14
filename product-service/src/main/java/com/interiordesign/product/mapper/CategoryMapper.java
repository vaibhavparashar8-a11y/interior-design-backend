package com.interiordesign.product.mapper;

import com.interiordesign.product.dto.CategoryRequest;
import com.interiordesign.product.dto.CategoryResponse;
import com.interiordesign.product.entity.Category;
import org.mapstruct.Mapper;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

@Mapper(componentModel = "spring", nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface CategoryMapper {
    
    CategoryResponse toResponse(Category category);
    
    Category toEntity(CategoryRequest request);
    
    void updateEntityFromRequest(CategoryRequest request, @MappingTarget Category category);
}