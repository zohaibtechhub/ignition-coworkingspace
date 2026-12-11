import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import AddUserModal from '../components/modals/AddUserModal.jsx'
import ChangePasswordModal from '../components/modals/ChangePasswordModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import PageHeader from '../components/PageHeader.jsx'
import RowMenu from '../components/RowMenu.jsx'

export default function UsersPage() {
  const { branches, users, addUser, updateUser, changeUserPassword, toggleUserBlock, removeUser } = useData()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingUser, setEditingUser] = useState(null)
  const [passwordUser, setPasswordUser] = useState(null)
  const [confirmDeleteId, setConfirmDeleteId] = useState(null)
  const [blockUserId, setBlockUserId] = useState(null)

  const branchLabel = (id) => branches.find((b) => b.id === id)?.name ?? '—'

  const toggleUser = async (userId, shouldBlock) => {
    try {
      await toggleUserBlock(userId)
      toast.success(shouldBlock ? 'User blocked' : 'User unblocked')
    } catch (error) {
      toast.error(error.message || 'Failed to update user status')
    }
  }

  const menuItems = (u) => [
    {
      label: 'Edit',
      onClick: () => {
        setEditingUser(u)
        setModalOpen(true)
      },
    },
    { label: 'Change password', onClick: () => setPasswordUser(u) },
    {
      label: u.blocked ? 'Unblock' : 'Block',
      onClick: async () => {
        if (u.blocked) await toggleUser(u.id, false)
        else setBlockUserId(u.id)
      },
    },
    {
      label: 'Bookings',
      onClick: () => toast('Per-user bookings list will connect to the API later.', { duration: 3500 }),
    },
    { label: 'Delete', danger: true, onClick: () => setConfirmDeleteId(u.id) },
  ]

  return (
    <div>
      <PageHeader title="Users" description="Member accounts and the branch they belong to.">
        <button type="button" className="btn btn-primary" onClick={() => setModalOpen(true)}>
          Add user
        </button>
      </PageHeader>

      <div className="mt-6 md:hidden">
        {users.length === 0 ? (
          <p className="py-10 text-center text-sm text-(--text-muted)">No users yet.</p>
        ) : (
          <ul className="flex flex-col gap-3">
            {users.map((u) => (
              <li key={u.id}>
                <article className="card p-4">
                  <div className="flex items-start justify-between gap-3">
                    <div className="min-w-0">
                      <p className="truncate font-semibold text-(--ink)">{u.name}</p>
                      <p className="truncate text-sm text-(--text-secondary)">{u.email}</p>
                    </div>
                    <RowMenu items={menuItems(u)} />
                  </div>
                  <div className="mt-3 flex items-center justify-between gap-3 text-sm">
                    <span className="truncate text-(--text-secondary)">{branchLabel(u.branchId)}</span>
                    {u.blocked ? <span className="badge badge-error">Blocked</span> : <span className="badge badge-success">Active</span>}
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block md:overflow-x-auto">
        <table className="data-table min-w-[42rem]">
          <thead>
            <tr>
              <th>Name</th>
              <th>Email</th>
              <th>Branch</th>
              <th>Status</th>
              <th className="text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {users.length === 0 ? (
              <tr>
                <td colSpan={5} className="px-4 py-8 text-center text-(--text-muted)">
                  No users yet.
                </td>
              </tr>
            ) : (
              users.map((u) => (
                <tr key={u.id}>
                  <td className="cell-strong">{u.name}</td>
                  <td>{u.email}</td>
                  <td>{branchLabel(u.branchId)}</td>
                  <td>
                    {u.blocked ? <span className="badge badge-error">Blocked</span> : <span className="badge badge-success">Active</span>}
                  </td>
                  <td className="text-right">
                    <RowMenu items={menuItems(u)} />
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

      {passwordUser ? (
        <ChangePasswordModal
          title="Change user password"
          subjectName={passwordUser.name}
          onClose={() => setPasswordUser(null)}
          onSave={async (password) => {
            try {
              await changeUserPassword(passwordUser.id, password)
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
        title="Delete user?"
        message="Remove this user from the system?"
        confirmLabel="Delete"
        danger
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
        danger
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
