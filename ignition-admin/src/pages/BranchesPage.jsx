import { useState } from 'react'
import toast from 'react-hot-toast'
import { useData } from '../context/DataContext.jsx'
import BranchModal from '../components/modals/BranchModal.jsx'
import ConfirmDialog from '../components/modals/ConfirmDialog.jsx'
import PageHeader from '../components/PageHeader.jsx'
import RowMenu from '../components/RowMenu.jsx'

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
      <PageHeader title="Branches" description="Each member books at one of these locations.">
        <button type="button" className="btn btn-primary" onClick={openAdd}>
          Add branch
        </button>
      </PageHeader>

      <div className="mt-6 md:hidden">
        {branches.length === 0 ? (
          empty
        ) : (
          <ul className="flex flex-col gap-3">
            {branches.map((b) => (
              <li key={b.id}>
                <article className="card flex items-center justify-between gap-3 p-4">
                  <p className="min-w-0 truncate font-semibold text-(--ink)">{b.name}</p>
                  <RowMenu
                    items={[
                      { label: 'Edit', onClick: () => openEdit(b) },
                      { label: 'Delete', danger: true, onClick: () => setConfirmId(b.id) },
                    ]}
                  />
                </article>
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="card mt-6 hidden overflow-hidden p-0 md:block">
        <table className="data-table">
          <thead>
            <tr>
              <th>Name</th>
              <th className="text-right">Actions</th>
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
                <tr key={b.id}>
                  <td className="cell-strong">{b.name}</td>
                  <td className="text-right">
                    <RowMenu
                      items={[
                        { label: 'Edit', onClick: () => openEdit(b) },
                        { label: 'Delete', danger: true, onClick: () => setConfirmId(b.id) },
                      ]}
                    />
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
        danger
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
