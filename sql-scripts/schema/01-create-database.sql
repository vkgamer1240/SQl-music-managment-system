-- ===============================================
-- Music Library Management System
-- Database Initialization Script
-- ===============================================
-- Author: vkgamer1240
-- License: MIT
-- Description: Creates the main database for music management
-- ===============================================

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS music_library
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

-- Use the database
USE music_library;

-- Set session variables for optimal performance
SET SESSION sql_mode = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION';
SET SESSION time_zone = '+00:00';

-- Create user for application (optional)
-- CREATE USER 'music_user'@'localhost' IDENTIFIED BY 'secure_password';
-- GRANT ALL PRIVILEGES ON music_library.* TO 'music_user'@'localhost';
-- FLUSH PRIVILEGES;

-- Display confirmation
SELECT 'Music Library Database initialized successfully!' AS Status;
