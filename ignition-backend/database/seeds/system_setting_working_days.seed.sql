INSERT INTO system_setting_working_days (system_settings_id, weekday, is_open)
VALUES
  (1, 1, 1),
  (1, 2, 1),
  (1, 3, 1),
  (1, 4, 1),
  (1, 5, 1),
  (1, 6, 0),
  (1, 7, 0)
ON DUPLICATE KEY UPDATE
  is_open = VALUES(is_open);
