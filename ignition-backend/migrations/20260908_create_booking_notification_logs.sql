-- Track which booking lifecycle push notifications have already been sent.
CREATE TABLE IF NOT EXISTS booking_notification_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  booking_id BIGINT UNSIGNED NOT NULL,
  notification_type ENUM('start_soon', 'started', 'end_soon', 'ended') NOT NULL,
  sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_booking_notification (booking_id, notification_type),
  KEY idx_booking_notification_logs_booking_id (booking_id),
  CONSTRAINT fk_booking_notification_logs_booking
    FOREIGN KEY (booking_id) REFERENCES bookings (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
