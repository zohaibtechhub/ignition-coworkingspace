INSERT INTO bookings (branch_id, booking_date, start_time, end_time, status, user_id, visitor_name, visitor_email)
VALUES
  (1, CURDATE(), '09:00:00', '10:00:00', 'approved', NULL, 'Walk-in Guest', 'guest@example.com'),
  (1, CURDATE(), '10:00:00', '11:00:00', 'pending', NULL, 'Pending Guest', 'pending@example.com')
ON DUPLICATE KEY UPDATE
  status = VALUES(status),
  visitor_name = VALUES(visitor_name),
  visitor_email = VALUES(visitor_email);
