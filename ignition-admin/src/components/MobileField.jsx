/** Label + value row for stacked mobile cards */
export function MobileField({ label, children }) {
  return (
    <div className="min-w-0">
      <p className="text-[11px] font-semibold uppercase tracking-wider text-(--text-muted)">{label}</p>
      <div className="mt-0.5 break-words text-sm font-medium text-(--text-primary)">{children}</div>
    </div>
  )
}
