import { useEffect, useState } from 'react'
import { onAuthStateChanged, signOut } from 'firebase/auth'
import AdminDashboard from '../Admin/AdminDashboard'
import { auth } from '../firebase/firebaseConfig'
import { apiRequest, clearAdminToken, getAdminToken, setAdminToken } from '../data/api'

export default function AdminPage() {
  const [admin, setAdmin] = useState(null)
  const [loading, setLoading] = useState(true)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [email, setEmail] = useState('')
  const [showPassword, setShowPassword] = useState(false)

  useEffect(() => {
    let active = true

    async function checkSession() {
      const localToken = getAdminToken()
      if (localToken) {
        try {
          const result = await apiRequest('/api/admin/session')
          if (!active) return
          if (result.admin) {
            setAdmin(result.admin)
            setLoading(false)
            return
          }
          clearAdminToken()
        } catch {
          clearAdminToken()
        }
      }

      const unsubscribe = onAuthStateChanged(auth, async (user) => {
        if (!active) return
        if (!user) {
          setAdmin(null)
          setLoading(false)
          if (window.location.pathname === '/admin') {
            window.history.replaceState({}, '', '/admin/login')
          }
          return
        }
        try {
          const result = await apiRequest('/api/admin/session')
          if (active) {
            setAdmin(result.admin)
            if (!result.admin) {
              setError('This account does not have administrator access.')
            }
          }
        } catch (requestError) {
          if (active) setError(requestError.message)
        } finally {
          if (active) setLoading(false)
        }
      })

      return unsubscribe
    }

    let unsubscribeFirebase
    checkSession().then((unsub) => {
      unsubscribeFirebase = unsub
    })

    return () => {
      active = false
      if (typeof unsubscribeFirebase === 'function') unsubscribeFirebase()
    }
  }, [])

  async function handleAuth(event) {
    event.preventDefault()
    setBusy(true)
    setError('')
    const formData = new FormData(event.currentTarget)
    const submittedEmail = String(formData.get('email') || '').trim()
    const submittedPassword = String(formData.get('password') || '')

    try {
      const result = await apiRequest('/api/admin/login', {
        method: 'POST',
        body: JSON.stringify({
          email: submittedEmail,
          password: submittedPassword,
        }),
      })
      if (!result?.token || !result?.admin) {
        throw new Error('Could not start an admin session. Check that the Laravel server is running.')
      }
      setAdminToken(result.token)
      setAdmin(result.admin)
      window.history.replaceState({}, '', '/admin')
    } catch (requestError) {
      setError(requestError?.message || 'Sign-in failed. Please check your email and password.')
    } finally {
      setBusy(false)
    }
  }

  async function handleSignOut() {
    setBusy(true)
    setError('')
    try {
      clearAdminToken()
      await apiRequest('/api/admin/logout', { method: 'POST' }).catch(() => null)
      if (auth.currentUser) {
        await signOut(auth).catch(() => null)
      }
      setAdmin(null)
      window.history.replaceState({}, '', '/admin/login')
    } catch (requestError) {
      setError(requestError?.message || 'Unable to sign out right now.')
    } finally {
      setBusy(false)
    }
  }

  return (
    <main className="admin-page">
      {loading ? (
        <section className="admin-auth-card admin-auth-loading">
          <span className="admin-brand-mark">SC</span>
          <p role="status">Checking your admin session...</p>
        </section>
      ) : admin ? (
        <>
          {error && <p className="admin-message admin-message-error" role="alert">{error}</p>}
          <AdminDashboard admin={admin} onSignOut={handleSignOut} />
        </>
      ) : (
        <div className="admin-auth-layout">
          <aside className="admin-auth-aside">
            <a className="admin-brand" href="/" aria-label="StudyCourse home">
              <span className="admin-brand-mark">SC</span>
              <span>StudyCourse<small>ADMIN CONSOLE</small></span>
            </a>
            <div className="admin-auth-aside-copy">
              <span className="admin-auth-eyebrow">COURSE MANAGEMENT</span>
              <h2>Everything you need to run your learning space.</h2>
              <p>Keep courses organized, track student registrations, and update lessons from one simple workspace.</p>
              <div className="admin-auth-feature">
                <span>01</span><p><strong>Manage your catalog</strong><br />Create and update courses in a few steps.</p>
              </div>
              <div className="admin-auth-feature">
                <span>02</span><p><strong>Stay close to learners</strong><br />See registrations and student details together.</p>
              </div>
            </div>
            <div className="admin-auth-secure"><span aria-hidden="true" /> Secure administrator access</div>
          </aside>

          <section className="admin-auth-card">
            <span className="section-kicker">ADMINISTRATOR SIGN IN</span>
            <h1>Welcome back</h1>
            <p className="admin-intro">Sign in to manage your courses, lessons, and student registrations.</p>
            {error && <p className="admin-message admin-message-error" role="alert">{error}</p>}
            <form className="admin-form" onSubmit={handleAuth}>
              <label>
                Email address
                <input
                  name="email"
                  type="email"
                  value={email}
                  onChange={(event) => setEmail(event.target.value)}
                  placeholder="kimhengloy123@gmail.com"
                  required
                  maxLength="254"
                  autoComplete="username"
                />
              </label>
              <label>
                Password
                <span className="admin-password-wrap">
                  <input
                    name="password"
                    type={showPassword ? 'text' : 'password'}
                    required
                    autoComplete="current-password"
                  />
                  <button
                    type="button"
                    className="admin-password-toggle"
                    onClick={() => setShowPassword((visible) => !visible)}
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                  >
                    {showPassword ? 'Hide' : 'Show'}
                  </button>
                </span>
              </label>
              <button className="button-primary" type="submit" disabled={busy}>
                {busy ? 'Signing in...' : 'Sign in to dashboard'}
                <span aria-hidden="true">↗</span>
              </button>
            </form>
            <p className="admin-switch">Credentials are configured in <code>backend/.env</code>.</p>
          </section>
        </div>
      )}
    </main>
  )
}
