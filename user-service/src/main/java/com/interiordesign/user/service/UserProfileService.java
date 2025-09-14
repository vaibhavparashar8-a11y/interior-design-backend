package com.interiordesign.user.service;

import com.interiordesign.common.events.UserEvent;
import com.interiordesign.common.exception.BusinessException;
import com.interiordesign.user.dto.UserProfileRequest;
import com.interiordesign.user.dto.UserProfileResponse;
import com.interiordesign.user.entity.UserProfile;
import com.interiordesign.user.mapper.UserProfileMapper;
import com.interiordesign.user.repository.UserProfileRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class UserProfileService {

    private final UserProfileRepository userProfileRepository;
    private final UserProfileMapper userProfileMapper;
    private final KafkaTemplate<String, Object> kafkaTemplate;

    @KafkaListener(topics = "user-events", groupId = "user-service-group")
    public void handleUserEvent(UserEvent userEvent) {
        log.info("Received user event: {}", userEvent);
        
        if ("USER_REGISTERED".equals(userEvent.getEventType())) {
            createUserProfile(userEvent);
        }
    }

    private void createUserProfile(UserEvent userEvent) {
        UserProfile userProfile = new UserProfile();
        userProfile.setUserId(userEvent.getUserId());
        userProfile.setEmail(userEvent.getEmail());
        
        // Use firstName and lastName directly from the event if available
        if (userEvent.getFirstName() != null) {
            userProfile.setFirstName(userEvent.getFirstName());
        }
        if (userEvent.getLastName() != null) {
            userProfile.setLastName(userEvent.getLastName());
        }
        
        // Fallback to parsing details if firstName/lastName are not set
        if (userProfile.getFirstName() == null && userEvent.getDetails() != null && userEvent.getDetails().contains(":")) {
            String namesPart = userEvent.getDetails().split(":")[1].trim();
            String[] nameParts = namesPart.split(" ");
            if (nameParts.length >= 2) {
                userProfile.setFirstName(nameParts[0]);
                userProfile.setLastName(nameParts[nameParts.length - 1]);
            } else if (nameParts.length == 1) {
                userProfile.setFirstName(nameParts[0]);
                userProfile.setLastName("");
            }
        }
        
        userProfile.setActive(true);
        
        userProfileRepository.save(userProfile);
        log.info("Created user profile for user ID: {} with name: {} {}", 
                userEvent.getUserId(), userProfile.getFirstName(), userProfile.getLastName());
    }

    public UserProfileResponse getUserProfile(UUID userId) {
        log.info("Fetching user profile for ID: {}", userId);
        
        UserProfile userProfile = userProfileRepository.findById(userId)
                .orElse(null);
        
        // If profile doesn't exist, create a basic one
        if (userProfile == null) {
            log.info("User profile not found for ID: {}, creating basic profile", userId);
            userProfile = new UserProfile();
            userProfile.setUserId(userId);
            userProfile.setEmail(""); // Will be populated later when user updates profile
            userProfile.setFirstName("");
            userProfile.setLastName("");
            userProfile.setActive(true);
            userProfile = userProfileRepository.save(userProfile);
            log.info("Created basic user profile for ID: {}", userId);
        }
        
        // Manual mapping to ensure data is correctly transferred
        UserProfileResponse response = new UserProfileResponse();
        response.setUserId(userProfile.getUserId());
        response.setEmail(userProfile.getEmail());
        response.setFirstName(userProfile.getFirstName());
        response.setLastName(userProfile.getLastName());
        response.setPhoneNumber(userProfile.getPhoneNumber());
        response.setAddress(userProfile.getAddress());
        response.setCity(userProfile.getCity());
        response.setState(userProfile.getState());
        response.setCountry(userProfile.getCountry());
        response.setZipCode(userProfile.getZipCode());
        response.setBio(userProfile.getBio());
        response.setProfileImageUrl(userProfile.getProfileImageUrl());
        response.setDesignPreferences(userProfile.getDesignPreferences());
        response.setActive(userProfile.getActive());
        response.setCreatedAt(userProfile.getCreatedAt());
        response.setUpdatedAt(userProfile.getUpdatedAt());
        
        log.info("Returning user profile for ID: {} with name: {} {}", 
                userId, response.getFirstName(), response.getLastName());
        
        return response;
    }

    @Transactional
    public UserProfileResponse updateUserProfile(UUID userId, UserProfileRequest request) {
        log.info("Updating user profile for ID: {}", userId);
        
        UserProfile userProfile = userProfileRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("User profile not found", "USER_NOT_FOUND", 404));
        
        // Manual field updates to handle null values properly
        if (request.getFirstName() != null && !request.getFirstName().trim().isEmpty()) {
            userProfile.setFirstName(request.getFirstName());
        }
        if (request.getLastName() != null && !request.getLastName().trim().isEmpty()) {
            userProfile.setLastName(request.getLastName());
        }
        if (request.getPhoneNumber() != null) {
            userProfile.setPhoneNumber(request.getPhoneNumber());
        }
        if (request.getAddress() != null) {
            userProfile.setAddress(request.getAddress());
        }
        if (request.getCity() != null) {
            userProfile.setCity(request.getCity());
        }
        if (request.getState() != null) {
            userProfile.setState(request.getState());
        }
        if (request.getCountry() != null) {
            userProfile.setCountry(request.getCountry());
        }
        if (request.getZipCode() != null) {
            userProfile.setZipCode(request.getZipCode());
        }
        if (request.getBio() != null) {
            userProfile.setBio(request.getBio());
        }
        if (request.getDesignPreferences() != null) {
            userProfile.setDesignPreferences(request.getDesignPreferences());
        }
        
        UserProfile savedProfile = userProfileRepository.save(userProfile);
        
        // Publish user updated event
        UserEvent userEvent = new UserEvent(
                savedProfile.getUserId(),
                "USER_UPDATED",
                savedProfile.getEmail(),
                savedProfile.getFirstName(),
                savedProfile.getLastName(),
                null, // Role is managed by auth service
                LocalDateTime.now(),
                "User profile updated: " + savedProfile.getFirstName() + " " + savedProfile.getLastName()
        );
        kafkaTemplate.send("user-events", userEvent);
        
        log.info("User profile updated successfully for ID: {}", userId);
        
        // Manual mapping for response
        UserProfileResponse response = new UserProfileResponse();
        response.setUserId(savedProfile.getUserId());
        response.setEmail(savedProfile.getEmail());
        response.setFirstName(savedProfile.getFirstName());
        response.setLastName(savedProfile.getLastName());
        response.setPhoneNumber(savedProfile.getPhoneNumber());
        response.setAddress(savedProfile.getAddress());
        response.setCity(savedProfile.getCity());
        response.setState(savedProfile.getState());
        response.setCountry(savedProfile.getCountry());
        response.setZipCode(savedProfile.getZipCode());
        response.setBio(savedProfile.getBio());
        response.setProfileImageUrl(savedProfile.getProfileImageUrl());
        response.setDesignPreferences(savedProfile.getDesignPreferences());
        response.setActive(savedProfile.getActive());
        response.setCreatedAt(savedProfile.getCreatedAt());
        response.setUpdatedAt(savedProfile.getUpdatedAt());
        
        return response;
    }

    @Transactional
    public void deactivateUserProfile(UUID userId) {
        log.info("Deactivating user profile for ID: {}", userId);
        
        UserProfile userProfile = userProfileRepository.findById(userId)
                .orElseThrow(() -> new BusinessException("User profile not found", "USER_NOT_FOUND", 404));
        
        userProfile.setActive(false);
        userProfileRepository.save(userProfile);
        
        // Publish user deactivated event
        UserEvent userEvent = new UserEvent(
                userProfile.getUserId(),
                "USER_DEACTIVATED",
                userProfile.getEmail(),
                null,
                LocalDateTime.now(),
                "User profile deactivated"
        );
        kafkaTemplate.send("user-events", userEvent);
        
        log.info("User profile deactivated successfully for ID: {}", userId);
    }

    public List<UserProfileResponse> getAllActiveUsers() {
        log.info("Fetching all active users");
        List<UserProfile> activeUsers = userProfileRepository.findByActiveTrue();
        return activeUsers.stream()
                .map(userProfileMapper::toResponse)
                .collect(Collectors.toList());
    }

    public Page<UserProfileResponse> getAllUsers(Pageable pageable) {
        log.info("Fetching all users with pagination");
        Page<UserProfile> userPage = userProfileRepository.findAll(pageable);
        return userPage.map(userProfileMapper::toResponse);
    }
}