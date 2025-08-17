# 🔄 API Documentation

## Database Connection API

### Connection Parameters

#### PostgreSQL Connection:
```python
import psycopg2
from sqlalchemy import create_engine

# Direct connection
conn = psycopg2.connect(
    host="localhost",
    database="music_library",
    user="music_user",
    password="your_password",
    port="5432"
)

# SQLAlchemy engine
engine = create_engine('postgresql://music_user:password@localhost:5432/music_library')
```

#### MySQL Connection:
```python
import mysql.connector
from sqlalchemy import create_engine

# Direct connection
conn = mysql.connector.connect(
    host="localhost",
    database="music_library",
    user="music_user",
    password="your_password",
    port="3306"
)

# SQLAlchemy engine
engine = create_engine('mysql+pymysql://music_user:password@localhost:3306/music_library')
```

## Core Database Operations

### Artist Management

#### Create Artist
```sql
-- SQL Query
INSERT INTO artists (name, bio, website, formed_date) 
VALUES ('Artist Name', 'Biography text', 'https://website.com', '2020-01-01');

-- Returns: artist_id
```

```python
# Python Implementation
def create_artist(cursor, name, bio=None, website=None, formed_date=None):
    query = """
    INSERT INTO artists (name, bio, website, formed_date) 
    VALUES (%s, %s, %s, %s) 
    RETURNING id;
    """
    cursor.execute(query, (name, bio, website, formed_date))
    return cursor.fetchone()[0]
```

#### Get Artist
```sql
-- Get artist by ID
SELECT * FROM artists WHERE id = ?;

-- Get artist by name
SELECT * FROM artists WHERE name ILIKE '%search_term%';

-- Get artist with album count
SELECT 
    a.*,
    COUNT(al.id) as album_count
FROM artists a
LEFT JOIN albums al ON a.id = al.artist_id
WHERE a.id = ?
GROUP BY a.id;
```

```python
# Python Implementation
def get_artist(cursor, artist_id):
    query = """
    SELECT 
        a.*,
        COUNT(al.id) as album_count,
        COUNT(t.id) as track_count
    FROM artists a
    LEFT JOIN albums al ON a.id = al.artist_id
    LEFT JOIN tracks t ON al.id = t.album_id
    WHERE a.id = %s
    GROUP BY a.id;
    """
    cursor.execute(query, (artist_id,))
    return cursor.fetchone()
```

#### Update Artist
```sql
UPDATE artists 
SET name = ?, bio = ?, website = ?, updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

#### Delete Artist
```sql
-- Cascade delete (removes albums and tracks)
DELETE FROM artists WHERE id = ?;
```

### Album Management

#### Create Album
```sql
INSERT INTO albums (title, artist_id, release_date, genre, total_tracks) 
VALUES ('Album Title', ?, '2023-01-01', 'Rock', 12);
```

```python
def create_album(cursor, title, artist_id, release_date=None, genre=None, total_tracks=None):
    query = """
    INSERT INTO albums (title, artist_id, release_date, genre, total_tracks) 
    VALUES (%s, %s, %s, %s, %s) 
    RETURNING id;
    """
    cursor.execute(query, (title, artist_id, release_date, genre, total_tracks))
    return cursor.fetchone()[0]
```

#### Get Albums
```sql
-- Get albums by artist
SELECT 
    al.*,
    a.name as artist_name,
    COUNT(t.id) as track_count
FROM albums al
JOIN artists a ON al.artist_id = a.id
LEFT JOIN tracks t ON al.id = t.album_id
WHERE al.artist_id = ?
GROUP BY al.id, a.name
ORDER BY al.release_date DESC;

-- Get album with tracks
SELECT 
    al.*,
    a.name as artist_name,
    json_agg(
        json_build_object(
            'id', t.id,
            'title', t.title,
            'track_number', t.track_number,
            'duration', t.duration
        ) ORDER BY t.track_number
    ) as tracks
FROM albums al
JOIN artists a ON al.artist_id = a.id
LEFT JOIN tracks t ON al.id = t.album_id
WHERE al.id = ?
GROUP BY al.id, a.name;
```

### Track Management

#### Create Track
```sql
INSERT INTO tracks (title, album_id, track_number, duration, file_path) 
VALUES ('Track Title', ?, 1, 240, '/music/track.mp3');
```

```python
def create_track(cursor, title, album_id, track_number=None, duration=None, file_path=None):
    query = """
    INSERT INTO tracks (title, album_id, track_number, duration, file_path) 
    VALUES (%s, %s, %s, %s, %s) 
    RETURNING id;
    """
    cursor.execute(query, (title, album_id, track_number, duration, file_path))
    return cursor.fetchone()[0]
```

#### Search Tracks
```sql
-- Search by title
SELECT 
    t.*,
    al.title as album_title,
    a.name as artist_name
FROM tracks t
JOIN albums al ON t.album_id = al.id
JOIN artists a ON al.artist_id = a.id
WHERE t.title ILIKE '%search_term%'
ORDER BY a.name, al.title, t.track_number;

-- Get tracks by duration range
SELECT 
    t.*,
    al.title as album_title,
    a.name as artist_name
FROM tracks t
JOIN albums al ON t.album_id = al.id
JOIN artists a ON al.artist_id = a.id
WHERE t.duration BETWEEN ? AND ?
ORDER BY t.duration;
```

### Playlist Management

#### Create Playlist
```sql
INSERT INTO playlists (name, description, created_by) 
VALUES ('My Playlist', 'Favorite songs', 'user123');
```

#### Add Tracks to Playlist
```sql
INSERT INTO playlist_tracks (playlist_id, track_id, position) 
VALUES (?, ?, ?);

-- Auto-increment position
INSERT INTO playlist_tracks (playlist_id, track_id, position) 
VALUES (?, ?, (
    SELECT COALESCE(MAX(position), 0) + 1 
    FROM playlist_tracks 
    WHERE playlist_id = ?
));
```

#### Get Playlist with Tracks
```sql
SELECT 
    p.*,
    json_agg(
        json_build_object(
            'track_id', t.id,
            'title', t.title,
            'artist', a.name,
            'album', al.title,
            'duration', t.duration,
            'position', pt.position
        ) ORDER BY pt.position
    ) as tracks
FROM playlists p
LEFT JOIN playlist_tracks pt ON p.id = pt.playlist_id
LEFT JOIN tracks t ON pt.track_id = t.id
LEFT JOIN albums al ON t.album_id = al.id
LEFT JOIN artists a ON al.artist_id = a.id
WHERE p.id = ?
GROUP BY p.id;
```

## Advanced Queries

### Analytics and Statistics

#### Get Library Statistics
```sql
SELECT 
    (SELECT COUNT(*) FROM artists) as total_artists,
    (SELECT COUNT(*) FROM albums) as total_albums,
    (SELECT COUNT(*) FROM tracks) as total_tracks,
    (SELECT COUNT(*) FROM playlists) as total_playlists,
    (SELECT SUM(duration) FROM tracks) as total_duration_seconds,
    (SELECT AVG(duration) FROM tracks) as avg_track_duration;
```

#### Most Popular Genres
```sql
SELECT 
    genre,
    COUNT(*) as album_count,
    COUNT(t.id) as track_count
FROM albums al
LEFT JOIN tracks t ON al.id = t.album_id
WHERE genre IS NOT NULL
GROUP BY genre
ORDER BY album_count DESC, track_count DESC;
```

#### Longest Albums
```sql
SELECT 
    al.title,
    a.name as artist,
    al.total_tracks,
    SUM(t.duration) as total_duration,
    AVG(t.duration) as avg_track_duration
FROM albums al
JOIN artists a ON al.artist_id = a.id
JOIN tracks t ON al.id = t.album_id
GROUP BY al.id, al.title, a.name, al.total_tracks
ORDER BY total_duration DESC
LIMIT 10;
```

### Search and Filtering

#### Full-Text Search
```sql
-- PostgreSQL with tsvector
SELECT 
    t.title,
    a.name as artist,
    al.title as album,
    ts_rank(
        to_tsvector('english', t.title || ' ' || a.name || ' ' || al.title),
        plainto_tsquery('english', ?)
    ) as rank
FROM tracks t
JOIN albums al ON t.album_id = al.id
JOIN artists a ON al.artist_id = a.id
WHERE to_tsvector('english', t.title || ' ' || a.name || ' ' || al.title) 
      @@ plainto_tsquery('english', ?)
ORDER BY rank DESC;

-- MySQL with MATCH AGAINST
SELECT 
    t.title,
    a.name as artist,
    al.title as album,
    MATCH(t.title, a.name, al.title) AGAINST(? IN NATURAL LANGUAGE MODE) as score
FROM tracks t
JOIN albums al ON t.album_id = al.id
JOIN artists a ON al.artist_id = a.id
WHERE MATCH(t.title, a.name, al.title) AGAINST(? IN NATURAL LANGUAGE MODE)
ORDER BY score DESC;
```

#### Advanced Filtering
```sql
-- Filter by multiple criteria
SELECT DISTINCT
    t.*,
    a.name as artist,
    al.title as album
FROM tracks t
JOIN albums al ON t.album_id = al.id
JOIN artists a ON al.artist_id = a.id
WHERE 
    (? IS NULL OR al.genre = ?)
    AND (? IS NULL OR al.release_date >= ?)
    AND (? IS NULL OR al.release_date <= ?)
    AND (? IS NULL OR t.duration >= ?)
    AND (? IS NULL OR t.duration <= ?)
    AND (? IS NULL OR (t.title ILIKE ? OR a.name ILIKE ? OR al.title ILIKE ?))
ORDER BY a.name, al.release_date, t.track_number;
```

## Python API Wrapper Example

```python
class MusicLibraryAPI:
    def __init__(self, connection_string):
        self.engine = create_engine(connection_string)
        
    def get_connection(self):
        return self.engine.connect()
        
    def search_music(self, query, limit=50):
        with self.get_connection() as conn:
            result = conn.execute("""
                SELECT 
                    t.id,
                    t.title,
                    a.name as artist,
                    al.title as album,
                    t.duration
                FROM tracks t
                JOIN albums al ON t.album_id = al.id
                JOIN artists a ON al.artist_id = a.id
                WHERE 
                    t.title ILIKE %s 
                    OR a.name ILIKE %s 
                    OR al.title ILIKE %s
                ORDER BY a.name, al.title, t.track_number
                LIMIT %s
            """, (f'%{query}%', f'%{query}%', f'%{query}%', limit))
            
            return [dict(row) for row in result]
    
    def get_artist_discography(self, artist_id):
        with self.get_connection() as conn:
            result = conn.execute("""
                SELECT 
                    al.*,
                    COUNT(t.id) as track_count,
                    SUM(t.duration) as total_duration
                FROM albums al
                LEFT JOIN tracks t ON al.id = t.album_id
                WHERE al.artist_id = %s
                GROUP BY al.id
                ORDER BY al.release_date
            """, (artist_id,))
            
            return [dict(row) for row in result]
    
    def create_playlist_from_search(self, name, search_query, max_tracks=50):
        tracks = self.search_music(search_query, max_tracks)
        
        with self.get_connection() as conn:
            # Create playlist
            playlist_result = conn.execute("""
                INSERT INTO playlists (name, description) 
                VALUES (%s, %s) 
                RETURNING id
            """, (name, f'Auto-generated from search: {search_query}'))
            
            playlist_id = playlist_result.fetchone()[0]
            
            # Add tracks
            for i, track in enumerate(tracks):
                conn.execute("""
                    INSERT INTO playlist_tracks (playlist_id, track_id, position)
                    VALUES (%s, %s, %s)
                """, (playlist_id, track['id'], i + 1))
            
            conn.commit()
            return playlist_id

# Usage example
api = MusicLibraryAPI('postgresql://user:pass@localhost/music_library')
results = api.search_music('rock')
playlist_id = api.create_playlist_from_search('Rock Collection', 'rock', 25)
```

## Error Handling

### Common SQL Errors

```python
import psycopg2
from psycopg2 import errors

try:
    cursor.execute(query, params)
except errors.UniqueViolation:
    # Handle duplicate entries
    return {'error': 'Artist already exists'}
except errors.ForeignKeyViolation:
    # Handle invalid references
    return {'error': 'Referenced artist does not exist'}
except errors.NotNullViolation:
    # Handle missing required fields
    return {'error': 'Required field is missing'}
except Exception as e:
    # Handle other database errors
    return {'error': f'Database error: {str(e)}'}
```

## Performance Optimization

### Query Optimization Tips

1. **Use Indexes**: Ensure proper indexes on frequently queried columns
2. **Limit Results**: Always use LIMIT for large datasets
3. **Avoid N+1 Queries**: Use JOINs instead of multiple separate queries
4. **Use Connection Pooling**: For high-traffic applications
5. **Cache Frequent Queries**: Cache artist/album metadata

### Recommended Indexes

```sql
-- Performance indexes
CREATE INDEX idx_albums_artist_id ON albums(artist_id);
CREATE INDEX idx_albums_genre ON albums(genre);
CREATE INDEX idx_albums_release_date ON albums(release_date);
CREATE INDEX idx_tracks_album_id ON tracks(album_id);
CREATE INDEX idx_tracks_title ON tracks(title);
CREATE INDEX idx_tracks_duration ON tracks(duration);
CREATE INDEX idx_playlist_tracks_playlist_id ON playlist_tracks(playlist_id);
CREATE INDEX idx_playlist_tracks_track_id ON playlist_tracks(track_id);

-- Full-text search indexes (PostgreSQL)
CREATE INDEX idx_artists_name_fts ON artists USING gin(to_tsvector('english', name));
CREATE INDEX idx_tracks_title_fts ON tracks USING gin(to_tsvector('english', title));
```
