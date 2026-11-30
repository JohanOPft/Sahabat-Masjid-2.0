CREATE DATABASE IF NOT EXISTS sahabat_masjid
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'sahabat_app'@'localhost'
  IDENTIFIED BY 'GANTI_PASSWORD_DATABASE_YANG_KUAT';

GRANT ALL PRIVILEGES ON sahabat_masjid.*
  TO 'sahabat_app'@'localhost';

FLUSH PRIVILEGES;
