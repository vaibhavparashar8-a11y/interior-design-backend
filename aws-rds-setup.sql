-- AWS RDS Free Tier Database Setup Script
-- Connect to your RDS instance as the master user and run this script

-- Create individual databases for each microservice
-- This allows logical separation while using a single RDS instance

-- 1. Auth Service Database
CREATE DATABASE auth_db
    WITH 
    OWNER = interior_admin
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

-- 2. User Service Database
CREATE DATABASE user_db
    WITH 
    OWNER = interior_admin
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

-- 3. Product Service Database  
CREATE DATABASE product_db
    WITH 
    OWNER = interior_admin
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

-- 4. Order Service Database (for future use)
CREATE DATABASE order_db
    WITH 
    OWNER = interior_admin
    ENCODING = 'UTF8'
    LC_COLLATE = 'en_US.UTF-8'
    LC_CTYPE = 'en_US.UTF-8'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1;

-- Create a read-only user for monitoring (optional)
CREATE USER interior_readonly WITH PASSWORD 'ReadOnlyPassword123!';

-- Grant connect privileges
GRANT CONNECT ON DATABASE auth_db TO interior_readonly;
GRANT CONNECT ON DATABASE user_db TO interior_readonly;
GRANT CONNECT ON DATABASE product_db TO interior_readonly;
GRANT CONNECT ON DATABASE order_db TO interior_readonly;

-- Connect to each database and grant schema privileges
-- (Run these commands after connecting to each database individually)

-- For auth_db:
-- \c auth_db
-- GRANT USAGE ON SCHEMA public TO interior_readonly;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO interior_readonly;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO interior_readonly;

-- For user_db:
-- \c user_db  
-- GRANT USAGE ON SCHEMA public TO interior_readonly;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO interior_readonly;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO interior_readonly;

-- For product_db:
-- \c product_db
-- GRANT USAGE ON SCHEMA public TO interior_readonly;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO interior_readonly;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO interior_readonly;

-- For order_db:
-- \c order_db
-- GRANT USAGE ON SCHEMA public TO interior_readonly;  
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO interior_readonly;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO interior_readonly;

-- Verify databases were created
SELECT datname FROM pg_database WHERE datistemplate = false;

-- Check database sizes (useful for monitoring free tier limits)
SELECT 
    datname as "Database",
    pg_size_pretty(pg_database_size(datname)) as "Size"
FROM pg_database 
WHERE datistemplate = false
ORDER BY pg_database_size(datname) DESC;

-- Create extension for UUID generation in each database
-- (Connect to each database and run this)
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";