import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import AddManagerModal from '../components/modals/AddManagerModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import { MobileField } from '../components/MobileField.jsx'

export default function ManagersPage() {
  const { branches, managers, addManager, updateManager, toggleManager, removeManager } = useData()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingManager, setEditingManager] = useState(null)
  const [confirmDeleteId, setConfirmDeleteId] = useState(null)
  const [disableId, setDisableId] = useState(null)

  const branchLabel = (id) => branches.find((b) => b.id === id)?.name ?? '—'
  const roleLabel = (role) => (role === 'super_admin' ? 'Super Admin' : 'Manager')

  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No staff yet.</p>

  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-2xl">Staff</h1>
        </div>
        <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
          Add staff
        </button>
      </div>

      <div className="mt-6 md:hidden">
        {managers.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {managers.map((m) => (
              <li key={m.id}>
                <article className="card rounded-2xl p-4 shadow-sm">
                  <div className="flex flex-col gap-3">
                    <MobileField label="Name">{m.name}</MobileField>
                    <MobileField label="Email">{m.email ?? '—'}</MobileField>
                    <MobileField label="Password">{m.password ? '••••••••' : '—'}</MobileField>
                    <MobileField label="Role">{roleLabel(m.role)}</MobileField>
                    <MobileField label="Branch">{branchLabel(m.branchId)}</MobileField>
                    <MobileField label="Status">
                      {m.disabled ? <span className="badge badge-warning">Disabled</span> : <span className="badge badge-success">Active</span>}
                    </MobileField>
                  </div>
                  <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-4">
                    <button
                      type="button"
                      className="btn btn-secondary px-3 py-2 text-xs"
                      onClick={() => {
                        setEditingManager(m)
                        setModalOpen(true)
                      }}
                    >
                      Edit
                    </button>
                    <button
                      type="button"
                      className="btn btn-secondary px-3 py-2 text-xs"
                      onClick={async () => {
                        if (m.disabled) {
                          try {
                            await toggleManager(m.id)
                            toast.success('Staff enabled')
                          } catch (error) {
                            toast.error(error.message || 'Failed to update staff status')
                          }
                        } else setDisableId(m.id)
                      }}
                    >
                      {m.disabled ? 'Enable' : 'Disable'}
                    </button>
                    <button type="button" className="btn btn-secondary px-3 py-2 text-xs text-(--error)" onClick={() => setConfirmDeleteId(m.id)}>
                      Remove
                    </button>
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="w-full min-w-3xl border-collapse text-left text-sm">
          <thead>
            <tr className="border-b border-[#E5E7EB] bg-(--bg-muted)">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Email</th>
              <th className="px-4 py-3 font-medium">Password</th>
              <th className="px-4 py-3 font-medium">Role</th>
              <th className="px-4 py-3 font-medium">Branch</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {managers.length === 0 ? (
              <tr>
                <td colSpan={7} className="px-4 py-8 text-center text-(--text-muted)">
                  No staff yet.
                </td>
              </tr>
            ) : (
              managers.map((m) => (
                <tr key={m.id} className="border-b border-[#E5E7EB] last:border-0">
                  <td className="px-4 py-3 font-medium text-(--text-primary)">{m.name}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{m.email ?? '—'}</td>
                  <td className="px-4 py-3 font-mono text-xs text-(--text-muted)">{m.password ? '••••••••' : '—'}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{roleLabel(m.role)}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{branchLabel(m.branchId)}</td>
                  <td className="px-4 py-3">
                    {m.disabled ? <span className="badge badge-warning">Disabled</span> : <span className="badge badge-success">Active</span>}
                  </td>
                  <td className="px-4 py-3 text-right">
                    <button
                      type="button"
                      className="btn btn-secondary mr-2 px-3 py-1.5 text-xs"
                      onClick={() => {
                        setEditingManager(m)
                        setModalOpen(true)
                      }}
                    >
                      Edit
                    </button>
                    <button
                      type="button"
                      className="btn btn-secondary mr-2 px-3 py-1.5 text-xs"
                      onClick={async () => {
                        if (m.disabled) {
                          try {
                            await toggleManager(m.id)
                            toast.success('Staff enabled')
                          } catch (error) {
                            toast.error(error.message || 'Failed to update staff status')
                          }
                        } else setDisableId(m.id)
                      }}
                    >
                      {m.disabled ? 'Enable' : 'Disable'}
                    </button>
                    <button type="button" className="btn btn-secondary px-3 py-1.5 text-xs text-(--error)" onClick={() => setConfirmDeleteId(m.id)}>
                      Remove
                    </button>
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

      <ConfirmDialog
        open={Boolean(confirmDeleteId)}
        title="Remove staff?"
        message="They will lose access to this branch dashboard."
        confirmLabel="Remove"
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
