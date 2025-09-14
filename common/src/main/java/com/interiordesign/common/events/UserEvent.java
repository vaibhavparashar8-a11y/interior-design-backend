package com.interiordesign.common.events;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class UserEvent {
    private UUID userId;
    private String eventType; // USER_REGISTERED, USER_UPDATED, USER_DELETED
    private String email;
    private String firstName;
    private String lastName;
    private String role;
    private LocalDateTime timestamp;
    private String details;
    
    // Constructor for backward compatibility
    public UserEvent(UUID userId, String eventType, String email, String role, LocalDateTime timestamp, String details) {
        this.userId = userId;
        this.eventType = eventType;
        this.email = email;
        this.role = role;
        this.timestamp = timestamp;
        this.details = details;
    }
}