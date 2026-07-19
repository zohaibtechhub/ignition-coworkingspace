import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import BranchModal from '../components/modals/BranchModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import { MobileField } from '../components/MobileField.jsx'

export default function BranchesPage() {
  const { branches, addBranch, updateBranch, removeBranch } = useData()
  const [modalOpen, setModalOpen] = useState(false)
  const [editing, setEditing] = useState(null)
  const [confirmId, setConfirmId] = useState(null)

  const openAdd = () => {
    setEditing(null)
    setModalOpen(true)
  }

  const openEdit = (branch) => {
    setEditing(branch)
    setModalOpen(true)
  }

  const handleSave = async (payload) => {
    try {
      if (payload.id) {
        await updateBranch(payload.id, { name: payload.name })
        toast.success('Branch updated')
      } else {
        await addBranch({ name: payload.name })
        toast.success('Branch added')
      }
    } catch (error) {
      toast.error(error.message || 'Failed to save branch')
      throw error
    }
  }

  const empty = <p className="py-10 text-center text-sm text-(--text-muted)">No branches yet.</p>

  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="text-2xl">Branches</h1>
        </div>
        <button type="button" className="btn btn-primary" onClick={openAdd}>
          Add branch
        </button>
      </div>

      <div className="mt-6 md:hidden">
        {branches.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {branches.map((b) => (
              <li key={b.id}>
                <article className="card rounded-2xl p-4 shadow-sm">
                  <MobileField label="Name">{b.name}</MobileField>
                  <div className="mt-4 flex flex-wrap gap-2 border-t border-slate-100 pt-4">
                    <button type="button" className="btn btn-secondary px-3 py-2 text-xs" onClick={() => openEdit(b)}>
                      Edit
                    </button>
                    <button type="button" className="btn btn-secondary px-3 py-2 text-xs text-(--error)" onClick={() => setConfirmId(b.id)}>
                      Delete
                    </button>
                  </div>
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block">
        <table className="w-full border-collapse text-left text-sm">
          <thead>
            <tr className="border-b border-[#E5E7EB] bg-(--bg-muted)">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium text-right">Actions</th>
            </tr>
          </thead>
          <tbody>
            {branches.length === 0 ? (
              <tr>
                <td colSpan={2} className="px-4 py-8 text-center text-(--text-muted)">
                  No branches yet.
                </td>
              </tr>
            ) : (
              branches.map((b) => (
                <tr key={b.id} className="border-b border-[#E5E7EB] last:border-0">
                  <td className="px-4 py-3 font-medium text-(--text-primary)">{b.name}</td>
                  <td className="px-4 py-3 text-right">
                    <button type="button" className="btn btn-secondary mr-2 px-3 py-1.5 text-xs" onClick={() => openEdit(b)}>
                      Edit
                    </button>
                    <button type="button" className="btn btn-secondary px-3 py-1.5 text-xs text-(--error)" onClick={() => setConfirmId(b.id)}>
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
        <BranchModal
          key={editing?.id ?? 'add'}
          initial={editing}
          onClose={() => {
            setModalOpen(false)
            setEditing(null)
          }}
          onSave={handleSave}
        />
      ) : null}

      <ConfirmDialog
        open={Boolean(confirmId)}
        title="Delete branch?"
        message="This cannot be undone."
        confirmLabel="Delete"
        onCancel={() => setConfirmId(null)}
        onConfirm={async () => {
          if (!confirmId) return
          try {
            await removeBranch(confirmId)
            toast.success('Branch deleted')
          } catch (error) {
            toast.error(error.message || 'Failed to delete branch')
          } finally {
            setConfirmId(null)
          }
        }}
      />
    </div>
  )
}
