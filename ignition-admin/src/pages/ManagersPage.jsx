import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import AddManagerModal from '../components/modals/AddManagerModal.jsx'
import ChangePasswordModal from '../components/modals/ChangePasswordModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import PageHeader from '../components/PageHeader.jsx'
import RowMenu from '../components/RowMenu.jsx'

export default function ManagersPage() {
  const { branches, managers, addManager, updateManager, changeManagerPassword, toggleManager, removeManager } = useData()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingManager, setEditingManager] = useState(null)
  const [passwordManager, setPasswordManager] = useState(null)
  const [confirmDeleteId, setConfirmDeleteId] = useState(null)
  const [disableId, setDisableId] = useState(null)

  const branchLabel = (staff) => {
    const savedName = String(staff.branchName ?? '').trim()
    if (savedName) return savedName
    const id = staff.branchId
    if (id == null || String(id).trim() === '') {
      return staff.role === 'super_admin' ? 'All branches' : '—'
    }
    return branches.find((b) => String(b.id) === String(id))?.name ?? '—'
  }
  const roleLabel = (role) => {
    switch (role) {
      case 'super_admin':
        return 'Super Admin'
      case 'manager':
        return 'Manager'
      case 'office_boy':
        return 'Office Boy'
      default:
        return role
    }
  }
  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No staff yet.</p>

  const menuItems = (m) => [
    {
      label: 'Edit',
      onClick: () => {
        setEditingManager(m)
        setModalOpen(true)
      },
    },
    { label: 'Change password', onClick: () => setPasswordManager(m) },
    {
      label: m.disabled ? 'Enable' : 'Disable',
      onClick: async () => {
        if (m.disabled) {
          try {
            await toggleManager(m.id)
            toast.success('Staff enabled')
          } catch (error) {
            toast.error(error.message || 'Failed to update staff status')
          }
        } else setDisableId(m.id)
      },
    },
    { label: 'Remove', danger: true, onClick: () => setConfirmDeleteId(m.id) },
  ]

  return (
    <div>
      <PageHeader title="Staff" description="Managers and office staff who run a branch.">
        <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
          Add staff
        </button>
      </PageHeader>

      <div className="mt-6 md:hidden">
        {managers.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {managers.map((m) => (
              <li key={m.id}>
                <article className="card p-4">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <p className="truncate font-semibold text-(--ink)">{m.name}</p>
                      <p className="truncate text-sm text-(--text-secondary)">{m.email ?? '—'}</p>
                    </div>
                    <RowMenu items={menuItems(m)} />
                  </div>
                  <div className="mt-3 flex flex-wrap items-center gap-2 text-sm text-(--text-secondary)">
                    <span>{roleLabel(m.role)}</span>
                    <span aria-hidden="true">·</span>
                    <span className="truncate">{branchLabel(m)}</span>
                    {m.disabled ? <span className="badge badge-warning">Disabled</span> : <span className="badge badge-success">Active</span>}
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="data-table min-w-[48rem]">
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Role</th>
              <th>Branch</th>
              <th>Status</th>
              <th className="text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {managers.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-4 py-8 text-center text-(--text-muted)">
                  No staff yet.
                </td>
              </tr>
            ) : (
              managers.map((m) => (
                <tr key={m.id}>
                  <td className="cell-strong">{m.name}</td>
                  <td>{m.email ?? '—'}</td>
                  <td>{roleLabel(m.role)}</td>
                  <td>{branchLabel(m)}</td>
                  <td>
                    {m.disabled ? <span className="badge badge-warning">Disabled</span> : <span className="badge badge-success">Active</span>}
                  </td>
                  <td className="text-right">
                    <RowMenu items={menuItems(m)} />
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {modalOpen ? (
        <AddManagerModal
          initial={editingManager}
          onClose={() => {
            setModalOpen(false)
            setEditingManager(null)
          }}
          onSave={async (data) => {
            try {
              if (data.id) {
                await updateManager(data.id, { name: data.name, email: data.email, role: data.role, branchId: data.branchId })
                toast.success('Staff updated')
                setModalOpen(false)
                return true
              }
              await addManager({ ...data, role: data.role ?? 'manager' })
              toast.success('Staff added')
              setModalOpen(false)
              return true
            } catch (error) {
              toast.error(error.message || 'Failed to add staff')
              return false
            }
          }}
          branches={branches}
        />
      ) : null}

      {passwordManager ? (
        <ChangePasswordModal
          title="Change staff password"
          subjectName={passwordManager.name}
          onClose={() => setPasswordManager(null)}
          onSave={async (password) => {
            try {
              await changeManagerPassword(passwordManager.id, password)
              toast.success('Password updated')
              return true
            } catch (error) {
              toast.error(error.message || 'Failed to change password')
              return false
            }
          }}
        />
      ) : null}

      <ConfirmDialog
        open={Boolean(confirmDeleteId)}
        title="Remove staff?"
        message="They will lose access to this branch dashboard."
        confirmLabel="Remove"
        danger
        onCancel={() => setConfirmDeleteId(null)}
        onConfirm={async () => {
          if (confirmDeleteId) {
            try {
              await removeManager(confirmDeleteId)
              toast.success('Staff removed')
            } catch (error) {
              toast.error(error.message || 'Failed to remove staff')
            }
          }
          setConfirmDeleteId(null)
        }}
      />

      <ConfirmDialog
        open={Boolean(disableId)}
        title="Disable staff?"
        message="They will lose access until re-enabled."
        confirmLabel="Disable"
        danger
        onCancel={() => setDisableId(null)}
        onConfirm={async () => {
          if (disableId) {
            try {
              await toggleManager(disableId)
              toast.success('Staff disabled')
            } catch (error) {
              toast.error(error.message || 'Failed to update staff status')
            }
          }
          setDisableId(null)
        }}
      />
    </div>
  )
}
