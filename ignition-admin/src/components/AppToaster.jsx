import { Toaster } from 'react-hot-toast'

export default function AppToaster() {
  return (
    <Toaster
      position="top-center"
      containerStyle={{ top: 16 }}
      gutter={10}
      toastOptions={{
        duration: 4000,
        style: {
          background: 'var(--bg-card)',
          color: 'var(--text-primary)',
          border: '1px solid var(--line)',
          borderRadius: 'var(--radius-md)',
          boxShadow: 'var(--shadow-md)',
          padding: '12px 16px',
          fontSize: '14px',
          maxWidth: 'min(100vw - 2rem, 22rem)',
        },
        success: {
          iconTheme: { primary: 'var(--success)', secondary: '#fff' },
        },
        error: {
          iconTheme: { primary: 'var(--error)', secondary: '#fff' },
        },
      }}
    />
  )
}
