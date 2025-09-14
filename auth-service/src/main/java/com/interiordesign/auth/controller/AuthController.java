package com.interiordesign.auth.controller;

import com.interiordesign.auth.dto.AuthResponse;
import com.interiordesign.auth.dto.LoginRequest;
import com.interiordesign.auth.dto.RegisterRequest;
import com.interiordesign.auth.service.AuthService;
import com.interiordesign.common.dto.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.UUID;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Authentication", description = "Authentication and Authorization APIs")
public class AuthController {

    private final AuthService authService;

    @Operation(summary = "Register a new user")
    @PostMapping("/register")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.register(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("User registered successfully", response));
    }

    @Operation(summary = "Register a new admin user")
    @PostMapping("/register-admin")
    public ResponseEntity<ApiResponse<AuthResponse>> registerAdmin(@Valid @RequestBody RegisterRequest request) {
        AuthResponse response = authService.registerAdmin(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Admin user registered successfully", response));
    }

    @Operation(summary = "User login")
    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.login(request);
        return ResponseEntity.ok(ApiResponse.success("Login successful", response));
    }

    @Operation(summary = "Validate JWT token")
    @GetMapping("/validate")
    public ResponseEntity<ApiResponse<Boolean>> validateToken(@RequestParam String token) {
        boolean isValid = authService.validateToken(token);
        return ResponseEntity.ok(ApiResponse.success("Token validation result", isValid));
    }

    @Operation(summary = "Get user ID from token")
    @GetMapping("/user-id")
    public ResponseEntity<ApiResponse<UUID>> getUserIdFromToken(@RequestParam String token) {
        UUID userId = authService.getUserIdFromToken(token);
        return ResponseEntity.ok(ApiResponse.success("User ID retrieved", userId));
    }

    @Operation(summary = "Get user email from token")
    @GetMapping("/email")
    public ResponseEntity<ApiResponse<String>> getEmailFromToken(@RequestParam String token) {
        String email = authService.getEmailFromToken(token);
        return ResponseEntity.ok(ApiResponse.success("Email retrieved", email));
    }

    @Operation(summary = "Get user role from token")
    @GetMapping("/role")
    public ResponseEntity<ApiResponse<String>> getRoleFromToken(@RequestParam String token) {
        String role = authService.getRoleFromToken(token);
        return ResponseEntity.ok(ApiResponse.success("Role retrieved", role));
    }
}