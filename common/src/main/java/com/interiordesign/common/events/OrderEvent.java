package com.interiordesign.common.events;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.UUID;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class OrderEvent {
    private UUID orderId;
    private UUID userId;
    private String eventType; // ORDER_PLACED, ORDER_UPDATED, ORDER_CANCELLED
    private String orderStatus;
    private LocalDateTime timestamp;
    private String details;
}