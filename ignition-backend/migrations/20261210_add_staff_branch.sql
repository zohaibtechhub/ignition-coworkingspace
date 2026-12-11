-- Managers and office boys belong to one branch. Super admins stay unscoped.
ALTER TABLE staff_accounts
  ADD COLUMN branch_id BIGINT UNSIGNED NULL AFTER role,
  ADD KEY idx_staff_accounts_branch_id (branch_id),
  ADD CONSTRAINT fk_staff_accounts_branch FOREIGN KEY (branch_id) REFERENCES branches (id) ON DELETE SET NULL;
