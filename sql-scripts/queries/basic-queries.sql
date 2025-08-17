-- ===============================================
-- Music Library Management System
-- Basic CRUD Operations and Common Queries
-- ===============================================
-- Author: vkgamer1240
-- License: MIT
-- Description: Essential queries for daily operations
-- ===============================================

-- =============================================
-- BASIC SELECT OPERATIONS
-- =============================================

-- Get all artists
SELECT * FROM artists ORDER BY name;

-- Get all albums with artist information
SELECT 
    a.title AS album_title,
    ar.name AS artist_name,
    a.release_date,
    a.genre
FROM albums a
JOIN artists ar ON a.artist_id = ar.id
ORDER BY a.release_date DESC;

-- Get all tracks with album and artist information
SELECT 
    t.title AS track_title,
    a.title AS album_title,
    ar.name AS artist_name,
    t.duration
FROM tracks t
JOIN albums a ON t.album_id = a.id
JOIN artists ar ON a.artist_id = ar.id
ORDER BY ar.name, a.title, t.track_number;

-- =============================================
-- USER AND PLAYLIST OPERATIONS
-- =============================================

-- Get user's playlists
SELECT 
    p.name AS playlist_name,
    p.description,
    p.created_date,
    COUNT(pt.track_id) AS track_count
FROM playlists p
LEFT JOIN playlist_tracks pt ON p.id = pt.playlist_id
WHERE p.user_id = 1
GROUP BY p.id, p.name, p.description, p.created_date
ORDER BY p.created_date DESC;

-- Get tracks in a specific playlist
SELECT 
    t.title AS track_title,
    ar.name AS artist_name,
    a.title AS album_title,
    pt.position
FROM playlist_tracks pt
JOIN tracks t ON pt.track_id = t.id
JOIN albums a ON t.album_id = a.id
JOIN artists ar ON a.artist_id = ar.id
WHERE pt.playlist_id = 1
ORDER BY pt.position;

-- =============================================
-- SEARCH OPERATIONS
-- =============================================

-- Search tracks by title
SELECT 
    t.title AS track_title,
    ar.name AS artist_name,
    a.title AS album_title
FROM tracks t
JOIN albums a ON t.album_id = a.id
JOIN artists ar ON a.artist_id = ar.id
WHERE t.title LIKE '%love%'
ORDER BY ar.name, a.title;

-- Search artists by name
SELECT * FROM artists 
WHERE name LIKE '%beatles%'
ORDER BY name;

-- =============================================
-- INSERT OPERATIONS
-- =============================================

-- Add new artist
INSERT INTO artists (name, country, formed_date, biography)
VALUES ('New Artist', 'USA', '2020-01-01', 'Emerging artist with unique sound');

-- Add new album
INSERT INTO albums (title, artist_id, release_date, genre)
VALUES ('New Album', 1, '2024-06-15', 'Pop');

-- Add new track
INSERT INTO tracks (title, album_id, track_number, duration)
VALUES ('New Song', 1, 1, '00:03:45');

-- =============================================
-- UPDATE OPERATIONS
-- =============================================

-- Update artist information
UPDATE artists 
SET biography = 'Updated biography with more details'
WHERE id = 1;

-- Update track duration
UPDATE tracks 
SET duration = '00:04:20'
WHERE id = 1;

-- =============================================
-- DELETE OPERATIONS
-- =============================================

-- Delete a playlist (cascade will handle playlist_tracks)
DELETE FROM playlists WHERE id = 1;

-- Delete a track (be careful with foreign key constraints)
DELETE FROM tracks WHERE id = 1;

-- =============================================
-- AGGREGATE FUNCTIONS
-- =============================================

-- Count tracks per artist
SELECT 
    ar.name AS artist_name,
    COUNT(t.id) AS track_count
FROM artists ar
LEFT JOIN albums a ON ar.id = a.artist_id
LEFT JOIN tracks t ON a.id = t.album_id
GROUP BY ar.id, ar.name
ORDER BY track_count DESC;

-- Average album length by artist
SELECT 
    ar.name AS artist_name,
    AVG(TIME_TO_SEC(t.duration)) / 60 AS avg_track_length_minutes
FROM artists ar
JOIN albums a ON ar.id = a.artist_id
JOIN tracks t ON a.id = t.album_id
GROUP BY ar.id, ar.name
ORDER BY avg_track_length_minutes DESC;
