CREATE TABLE IF NOT EXISTS system_setting_working_days (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  system_settings_id BIGINT UNSIGNED NOT NULL,
  weekday TINYINT UNSIGNED NOT NULL,
  is_open TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_system_setting_weekday (system_settings_id, weekday),
  CONSTRAINT fk_system_setting_working_days_settings
    FOREIGN KEY (system_settings_id) REFERENCES system_settings (id)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
