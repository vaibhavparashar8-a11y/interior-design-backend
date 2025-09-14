package com.interiordesign.product.service;

import com.interiordesign.common.exception.BusinessException;
import com.interiordesign.product.dto.CategoryRequest;
import com.interiordesign.product.dto.CategoryResponse;
import com.interiordesign.product.entity.Category;
import com.interiordesign.product.mapper.CategoryMapper;
import com.interiordesign.product.repository.CategoryRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CategoryService {

    private final CategoryRepository categoryRepository;
    private final CategoryMapper categoryMapper;

    @Transactional
    public CategoryResponse createCategory(CategoryRequest request) {
        log.info("Creating new category: {}", request.getName());
        
        if (categoryRepository.existsByName(request.getName())) {
            throw new BusinessException("Category with this name already exists", "CATEGORY_EXISTS", 409);
        }
        
        Category category = categoryMapper.toEntity(request);
        category.setActive(true);
        
        Category savedCategory = categoryRepository.save(category);
        log.info("Category created successfully with ID: {}", savedCategory.getId());
        
        return categoryMapper.toResponse(savedCategory);
    }

    public CategoryResponse getCategoryById(UUID categoryId) {
        log.info("Fetching category with ID: {}", categoryId);
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new BusinessException("Category not found", "CATEGORY_NOT_FOUND", 404));
        
        return categoryMapper.toResponse(category);
    }

    public List<CategoryResponse> getAllActiveCategories() {
        log.info("Fetching all active categories");
        List<Category> categories = categoryRepository.findByActiveTrue();
        return categories.stream()
                .map(categoryMapper::toResponse)
                .collect(Collectors.toList());
    }

    public Page<CategoryResponse> getAllCategories(Pageable pageable) {
        log.info("Fetching all categories with pagination");
        Page<Category> categoryPage = categoryRepository.findAll(pageable);
        return categoryPage.map(categoryMapper::toResponse);
    }

    @Transactional
    public CategoryResponse updateCategory(UUID categoryId, CategoryRequest request) {
        log.info("Updating category with ID: {}", categoryId);
        
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new BusinessException("Category not found", "CATEGORY_NOT_FOUND", 404));
        
        // Check if name is being changed and if new name already exists
        if (!category.getName().equals(request.getName()) && 
            categoryRepository.existsByName(request.getName())) {
            throw new BusinessException("Category with this name already exists", "CATEGORY_EXISTS", 409);
        }
        
        categoryMapper.updateEntityFromRequest(request, category);
        Category savedCategory = categoryRepository.save(category);
        
        log.info("Category updated successfully with ID: {}", categoryId);
        return categoryMapper.toResponse(savedCategory);
    }

    @Transactional
    public void deleteCategory(UUID categoryId) {
        log.info("Deleting category with ID: {}", categoryId);
        
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new BusinessException("Category not found", "CATEGORY_NOT_FOUND", 404));
        
        // Soft delete by setting active to false
        category.setActive(false);
        categoryRepository.save(category);
        
        log.info("Category deleted successfully with ID: {}", categoryId);
    }
}