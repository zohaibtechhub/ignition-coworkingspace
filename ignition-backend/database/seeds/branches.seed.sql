INSERT INTO branches (name)
VALUES
  ('Main Branch'),
  ('Downtown Branch')
ON DUPLICATE KEY UPDATE
  name = VALUES(name);
