package com.interiordesign.user.dto;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
public class UserProfileResponse {
    private UUID userId;
    private String email;
    private String firstName;
    private String lastName;
    private String phoneNumber;
    private String address;
    private String city;
    private String state;
    private String country;
    private String zipCode;
    private String bio;
    private String profileImageUrl;
    private String designPreferences;
    private Boolean active;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}