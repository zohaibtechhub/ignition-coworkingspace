import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import AddUserModal from '../components/modals/AddUserModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import { MobileField } from '../components/MobileField.jsx'

export default function UsersPage() {
  const { branches, users, addUser, updateUser, toggleUserBlock, removeUser } = useData()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingUser, setEditingUser] = useState(null)
  const [confirmDeleteId, setConfirmDeleteId] = useState(null)
  const [blockUserId, setBlockUserId] = useState(null)

  const branchLabel = (id) => branches.find((b) => b.id === id)?.name ?? '—'

  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No users yet.</p>

  const toggleUser = async (userId, shouldBlock) => {
    try {
      await toggleUserBlock(userId)
      toast.success(shouldBlock ? 'User blocked' : 'User unblocked')
    } catch (error) {
      toast.error(error.message || 'Failed to update user status')
    }
  }

  const actions = (u) => (
    <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-4">
      <button
        type="button"
        className="btn btn-secondary px-3 py-2 text-xs"
        onClick={() => {
          setEditingUser(u)
          setModalOpen(true)
        }}
      >
        Edit
      </button>
      <button
        type="button"
        className="btn btn-secondary px-3 py-2 text-xs"
        onClick={async () => {
          if (u.blocked) {
            await toggleUser(u.id, false)
          } else setBlockUserId(u.id)
        }}
      >
        {u.blocked ? 'Unblock' : 'Block'}
      </button>
      <button
        type="button"
        className="btn btn-secondary px-3 py-2 text-xs"
        onClick={() => toast('Per-user bookings list will connect to the API later.', { duration: 3500 })}
      >
        Bookings
      </button>
      <button type="button" className="btn btn-secondary px-3 py-2 text-xs text-(--error)" onClick={() => setConfirmDeleteId(u.id)}>
        Delete
      </button>
    </div>
  )

  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-2xl">Users</h1>
        </div>
        <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
          Add user
        </button>
      </div>

      <div className="mt-6 md:hidden">
        {users.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {users.map((u) => (
              <li key={u.id}>
                <article className="card rounded-2xl p-4 shadow-sm">
                  <div className="flex flex-col gap-3">
                    <MobileField label="Name">{u.name}</MobileField>
                    <MobileField label="Email">{u.email}</MobileField>
                    <MobileField label="Password">{u.password ? '••••••••' : '—'}</MobileField>
                    <MobileField label="Branch">{branchLabel(u.branchId)}</MobileField>
                    <MobileField label="Status">
                      {u.blocked ? <span className="badge badge-error">Blocked</span> : <span className="badge badge-success">Active</span>}
                    </MobileField>
                  </div>
                  {actions(u)}
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="w-full min-w-[42rem] border-collapse text-left text-sm">
          <thead>
            <tr className="border-b border-[#E5E7EB] bg-(--bg-muted)">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Email</th>
              <th className="px-4 py-3 font-medium">Password</th>
              <th className="px-4 py-3 font-medium">Branch</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {users.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-4 py-8 text-center text-(--text-muted)">
                  No users yet.
                </td>
              </tr>
            ) : (
              users.map((u) => (
                <tr key={u.id} className="border-b border-[#E5E7EB] last:border-0">
                  <td className="px-4 py-3 font-medium text-(--text-primary)">{u.name}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{u.email}</td>
                  <td className="px-4 py-3 font-mono text-xs text-(--text-muted)">{u.password ? '••••••••' : '—'}</td>
                  <td className="px-4 py-3 text-(--text-secondary)">{branchLabel(u.branchId)}</td>
                  <td className="px-4 py-3">
                    {u.blocked ? <span className="badge badge-error">Blocked</span> : <span className="badge badge-success">Active</span>}
                  </td>
                  <td className="px-4 py-3 text-right">
                    <button
                      type="button"
                      className="btn btn-secondary mr-2 px-3 py-1.5 text-xs"
                      onClick={() => {
                        setEditingUser(u)
                        setModalOpen(true)
                      }}
                    >
                      Edit
                    </button>
                    <button
                      type="button"
                      className="btn btn-secondary mr-2 px-3 py-1.5 text-xs"
                      onClick={async () => {
                        if (u.blocked) {
                          await toggleUser(u.id, false)
                        } else setBlockUserId(u.id)
                      }}
                    >
                      {u.blocked ? 'Unblock' : 'Block'}
                    </button>
                    <button
                      type="button"
                      className="btn btn-secondary px-3 py-1.5 text-xs"
                      onClick={() => toast('Per-user bookings list will connect to the API later.', { duration: 3500 })}
                    >
                      Bookings
                    </button>
                    <button type="button" className="btn btn-secondary ml-2 px-3 py-1.5 text-xs text-(--error)" onClick={() => setConfirmDeleteId(u.id)}>
                      Delete
                    </button>
                  </td>
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {modalOpen ? (
        <AddUserModal
          initial={editingUser}
          onClose={() => {
            setModalOpen(false)
            setEditingUser(null)
          }}
          onSave={async (data) => {
            if (data.id) {
              await updateUser(data.id, { name: data.name, email: data.email, branchId: data.branchId })
              toast.success('User updated')
              return
            }
            await addUser(data)
            toast.success('User added')
          }}
          branches={branches}
        />
      ) : null}

      <ConfirmDialog
        open={Boolean(confirmDeleteId)}
        title="Delete user?"
        message="Remove this user from the system?"
        confirmLabel="Delete"
        onCancel={() => setConfirmDeleteId(null)}
        onConfirm={async () => {
          if (confirmDeleteId) {
            try {
              await removeUser(confirmDeleteId)
              toast.success('User removed')
            } catch (error) {
              toast.error(error.message || 'Failed to remove user')
            }
          }
          setConfirmDeleteId(null)
        }}
      />

      <ConfirmDialog
        open={Boolean(blockUserId)}
        title="Block user?"
        message="They will not be able to make new bookings until unblocked."
        confirmLabel="Block"
        onCancel={() => setBlockUserId(null)}
        onConfirm={async () => {
          if (blockUserId) {
            await toggleUser(blockUserId, true)
          }
          setBlockUserId(null)
        }}
      />
    </div>
  )
}
