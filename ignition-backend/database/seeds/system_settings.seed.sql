INSERT INTO system_settings (id, max_booking_hours, max_bookings_per_user_month, default_opens_at, default_closes_at)
VALUES (1, 4, 3, '09:00:00', '18:00:00')
ON DUPLICATE KEY UPDATE
  max_booking_hours = VALUES(max_booking_hours),
  max_bookings_per_user_month = VALUES(max_bookings_per_user_month),
  default_opens_at = VALUES(default_opens_at),
  default_closes_at = VALUES(default_closes_at);
