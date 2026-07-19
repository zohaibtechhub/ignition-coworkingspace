INSERT INTO users (full_name, email, password_hash, branch_id, is_blocked)
VALUES
  ('Demo User', 'user@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', NULL, 0),
  ('Blocked User', 'blocked@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', NULL, 1)
ON DUPLICATE KEY UPDATE
  full_name = VALUES(full_name),
  branch_id = VALUES(branch_id),
  is_blocked = VALUES(is_blocked);
