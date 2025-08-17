# 🚀 Installation Guide

## System Requirements

### Database Systems
- **PostgreSQL** 12.0 or higher (Recommended)
- **MySQL** 8.0 or higher
- **MariaDB** 10.5 or higher

### Tools
- Database administration tool (pgAdmin, MySQL Workbench, DBeaver)
- SQL client or command line access
- Git (for repository cloning)

## Installation Steps

### 1. Prerequisites Setup

#### For PostgreSQL:
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install postgresql postgresql-contrib

# macOS with Homebrew
brew install postgresql

# Windows
# Download from https://www.postgresql.org/download/windows/
```

#### For MySQL:
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install mysql-server

# macOS with Homebrew
brew install mysql

# Windows
# Download from https://dev.mysql.com/downloads/mysql/
```

### 2. Clone Repository
```bash
git clone https://github.com/vkgamer1240/SQl-music-managment-system.git
cd SQl-music-managment-system
```

### 3. Database Setup

#### PostgreSQL Setup:
```sql
-- Connect to PostgreSQL as superuser
sudo -u postgres psql

-- Create database
CREATE DATABASE music_library;

-- Create user (optional)
CREATE USER music_user WITH PASSWORD 'your_secure_password';
GRANT ALL PRIVILEGES ON DATABASE music_library TO music_user;

-- Connect to the new database
\c music_library;
```

#### MySQL Setup:
```sql
-- Connect to MySQL as root
mysql -u root -p

-- Create database
CREATE DATABASE music_library CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Create user (optional)
CREATE USER 'music_user'@'localhost' IDENTIFIED BY 'your_secure_password';
GRANT ALL PRIVILEGES ON music_library.* TO 'music_user'@'localhost';
FLUSH PRIVILEGES;

-- Use the database
USE music_library;
```

### 4. Execute SQL Scripts

#### Automatic Installation (PostgreSQL):
```bash
# Navigate to the project directory
cd sql-scripts

# Execute scripts in order
psql -d music_library -f schema/01-create-database.sql
psql -d music_library -f schema/02-create-tables.sql
psql -d music_library -f schema/03-create-indexes.sql
psql -d music_library -f data/sample-data.sql
```

#### Automatic Installation (MySQL):
```bash
# Navigate to the project directory
cd sql-scripts

# Execute scripts in order
mysql -u music_user -p music_library < schema/01-create-database.sql
mysql -u music_user -p music_library < schema/02-create-tables.sql
mysql -u music_user -p music_library < schema/03-create-indexes.sql
mysql -u music_user -p music_library < data/sample-data.sql
```

#### Manual Installation:
1. Open your database administration tool
2. Connect to your database server
3. Execute the following files in order:
   - `sql-scripts/schema/01-create-database.sql`
   - `sql-scripts/schema/02-create-tables.sql`
   - `sql-scripts/schema/03-create-indexes.sql`
   - `sql-scripts/data/sample-data.sql`

### 5. Verification

#### Test Basic Functionality:
```sql
-- Check if tables were created
SHOW TABLES; -- MySQL
\dt         -- PostgreSQL

-- Verify sample data
SELECT COUNT(*) FROM artists;
SELECT COUNT(*) FROM albums;
SELECT COUNT(*) FROM tracks;

-- Test a basic query
SELECT 
    a.name AS artist,
    al.title AS album,
    COUNT(t.id) AS track_count
FROM artists a
JOIN albums al ON a.id = al.artist_id
JOIN tracks t ON al.id = t.album_id
GROUP BY a.id, a.name, al.id, al.title;
```

## Configuration Options

### Performance Tuning

#### PostgreSQL:
```sql
-- Adjust these in postgresql.conf
shared_buffers = 256MB
effective_cache_size = 1GB
work_mem = 4MB
maintenance_work_mem = 64MB
```

#### MySQL:
```sql
-- Adjust these in my.cnf
innodb_buffer_pool_size = 256M
query_cache_size = 32M
tmp_table_size = 32M
max_heap_table_size = 32M
```

### Security Settings

#### User Permissions:
```sql
-- Create read-only user for reporting
CREATE USER 'music_reader'@'localhost' IDENTIFIED BY 'reader_password';
GRANT SELECT ON music_library.* TO 'music_reader'@'localhost';

-- Create application user with limited permissions
CREATE USER 'music_app'@'localhost' IDENTIFIED BY 'app_password';
GRANT SELECT, INSERT, UPDATE ON music_library.* TO 'music_app'@'localhost';
GRANT DELETE ON music_library.playlists TO 'music_app'@'localhost';
GRANT DELETE ON music_library.playlist_tracks TO 'music_app'@'localhost';
```

## Troubleshooting

### Common Issues

#### Permission Denied:
```bash
# PostgreSQL
sudo -u postgres psql
GRANT ALL PRIVILEGES ON DATABASE music_library TO your_user;

# MySQL
GRANT ALL PRIVILEGES ON music_library.* TO 'your_user'@'localhost';
FLUSH PRIVILEGES;
```

#### Connection Issues:
```bash
# Check if database service is running
sudo systemctl status postgresql  # PostgreSQL
sudo systemctl status mysql       # MySQL

# Start service if needed
sudo systemctl start postgresql
sudo systemctl start mysql
```

#### Character Encoding Issues:
```sql
-- PostgreSQL: Recreate database with correct encoding
DROP DATABASE IF EXISTS music_library;
CREATE DATABASE music_library 
  WITH ENCODING 'UTF8' 
  LC_COLLATE='en_US.UTF-8' 
  LC_CTYPE='en_US.UTF-8';

-- MySQL: Use correct charset
ALTER DATABASE music_library 
  CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;
```

### Performance Issues

#### Slow Queries:
```sql
-- Check query execution plans
EXPLAIN ANALYZE SELECT ...; -- PostgreSQL
EXPLAIN FORMAT=JSON SELECT ...; -- MySQL

-- Add missing indexes
CREATE INDEX idx_artist_name ON artists(name);
CREATE INDEX idx_track_title ON tracks(title);
```

#### Large Dataset Performance:
```sql
-- Enable query optimization
ANALYZE TABLE artists, albums, tracks; -- MySQL
ANALYZE; -- PostgreSQL (on individual tables)
```

## Backup and Restore

### PostgreSQL:
```bash
# Backup
pg_dump -U music_user -h localhost music_library > backup.sql

# Restore
psql -U music_user -h localhost music_library < backup.sql
```

### MySQL:
```bash
# Backup
mysqldump -u music_user -p music_library > backup.sql

# Restore
mysql -u music_user -p music_library < backup.sql
```

## Next Steps

1. **Explore the Data**: Use the queries in `sql-scripts/queries/basic-queries.sql`
2. **Review Documentation**: Check `documentation/database-design.md`
3. **Customize Schema**: Modify tables according to your needs
4. **Load Your Data**: Replace sample data with your music library
5. **Set Up Applications**: Connect your applications using the database credentials

## Support

If you encounter issues during installation:
1. Check the [Issues](https://github.com/vkgamer1240/SQl-music-managment-system/issues) page
2. Review the troubleshooting section above
3. Create a new issue with your error details
