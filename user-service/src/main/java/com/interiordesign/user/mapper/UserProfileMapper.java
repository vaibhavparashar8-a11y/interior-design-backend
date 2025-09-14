package com.interiordesign.user.mapper;

import com.interiordesign.user.dto.UserProfileRequest;
import com.interiordesign.user.dto.UserProfileResponse;
import com.interiordesign.user.entity.UserProfile;
import org.mapstruct.Mapper;
import org.mapstruct.MappingTarget;
import org.mapstruct.NullValuePropertyMappingStrategy;

@Mapper(componentModel = "spring", nullValuePropertyMappingStrategy = NullValuePropertyMappingStrategy.IGNORE)
public interface UserProfileMapper {
    
    UserProfileResponse toResponse(UserProfile userProfile);
    
    UserProfile toEntity(UserProfileRequest request);
    
    void updateEntityFromRequest(UserProfileRequest request, @MappingTarget UserProfile userProfile);
}