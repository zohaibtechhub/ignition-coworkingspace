import { useEffect, useRef, useState } from 'react'
import { MoreHorizontal } from 'lucide-react'

export default function RowMenu({ items }) {
  const [open, setOpen] = useState(false)
  const ref = useRef(null)

  useEffect(() => {
    if (!open) return undefined
    const close = (event) => {
      if (ref.current && !ref.current.contains(event.target)) setOpen(false)
    }
    document.addEventListener('mousedown', close)
    return () => document.removeEventListener('mousedown', close)
  }, [open])

  return (
    <div className="relative inline-flex" ref={ref}>
      <button
        type="button"
        className="btn btn-ghost"
        aria-label="Row actions"
        aria-expanded={open}
        onClick={() => setOpen((value) => !value)}
      >
        <MoreHorizontal className="h-4 w-4" strokeWidth={1.75} />
      </button>
      {open ? (
        <div className="absolute right-0 top-full z-20 mt-1 w-44 overflow-hidden rounded-xl border border-(--line) bg-white py-1 shadow-[var(--shadow-md)]">
          {items.map((item) => (
            <button
              key={item.label}
              type="button"
              className={[
                'flex w-full px-3 py-2 text-left text-sm',
                item.danger ? 'text-(--error)' : 'text-(--text-primary)',
                'hover:bg-(--bg-main)',
              ].join(' ')}
              onClick={() => {
                setOpen(false)
                item.onClick()
              }}
            >
              {item.label}
            </button>
          ))}
        </div>
      ) : null}
    </div>
  )
}
