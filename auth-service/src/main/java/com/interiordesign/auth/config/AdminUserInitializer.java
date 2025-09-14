package com.interiordesign.auth.config;

import com.interiordesign.auth.entity.User;
import com.interiordesign.auth.repository.UserRepository;
import com.interiordesign.common.enums.UserRole;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
@Slf4j
public class AdminUserInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        createDefaultAdminUser();
    }

    private void createDefaultAdminUser() {
        String adminEmail = "admin@interiordesign.com";
        
        if (!userRepository.existsByEmail(adminEmail)) {
            User adminUser = new User();
            adminUser.setEmail(adminEmail);
            adminUser.setPassword(passwordEncoder.encode("Admin123!"));
            adminUser.setFirstName("System");
            adminUser.setLastName("Administrator");
            adminUser.setRole(UserRole.ADMIN);
            adminUser.setActive(true);

            userRepository.save(adminUser);
            log.info("Default admin user created successfully!");
            log.info("Admin Email: {}", adminEmail);
            log.info("Admin Password: Admin123!");
        } else {
            log.info("Admin user already exists with email: {}", adminEmail);
        }
    }
}