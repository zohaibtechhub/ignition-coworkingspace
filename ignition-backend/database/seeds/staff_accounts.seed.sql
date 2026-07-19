INSERT INTO staff_accounts (full_name, email, password_hash, role, is_disabled)
VALUES
  ('Super Admin', 'admin@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 'super_admin', 0),
  ('Default Manager', 'manager@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 'manager', 0)
ON DUPLICATE KEY UPDATE
  full_name = VALUES(full_name),
  role = VALUES(role),
  is_disabled = VALUES(is_disabled);
