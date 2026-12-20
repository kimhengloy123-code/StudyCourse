import { useState } from 'react'
import { sendPasswordResetEmail, signInWithEmailAndPassword } from 'firebase/auth'
import { auth } from '../firebase/firebaseConfig'

function getAuthErrorMessage(error) {
  const messages = {
    'auth/configuration-not-found': 'Firebase Authentication is not configured for study-course-7fe63. In Firebase Console, enable Email/Password under Authentication → Sign-in method.',
    'auth/invalid-credential': 'That email and password combination is incorrect.',
    'auth/invalid-email': 'Enter a valid email address.',
    'auth/user-disabled': 'This student account has been disabled. Contact your administrator.',
    'auth/too-many-requests': 'Too many attempts. Wait a little and try again.',
    'auth/network-request-failed': 'Could not reach Firebase. Check your internet connection.',
  }
  return messages[error.code] ?? 'Sign-in failed. Please try again.'
}

export default function LoginPage() {
  const [email, setEmail] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')

  async function handleSubmit(event) {
    event.preventDefault()
    setBusy(true)
    setError('')
    setNotice('')
    const formData = new FormData(event.currentTarget)
    const password = formData.get('password')
    try {
      await signInWithEmailAndPassword(auth, email.trim(), password)
      window.location.assign('/students')
    } catch (signInError) {
      setError(getAuthErrorMessage(signInError))
    } finally {
      setBusy(false)
    }
  }

  async function handlePasswordReset() {
    setError('')
    setNotice('')
    if (!email.trim()) {
      setError('Enter your email address first, then choose “Forgot password?”.')
      return
    }
    setBusy(true)
    try {
      await sendPasswordResetEmail(auth, email.trim())
      setNotice('If an account exists for this email, Firebase has sent a password reset link.')
    } catch (resetError) {
      setError(getAuthErrorMessage(resetError))
    } finally {
      setBusy(false)
    }
  }

  return (
    <main className="enrollment-page login-page">
      <div className="enrollment-layout">
        <section className="enrollment-intro">
          <span className="course-hero-kicker">Student learning space</span>
          <h1>Your next chapter starts here.</h1>
          <p>Sign in to continue learning and find the courses that move you forward.</p>
          <div className="enrollment-benefit">
            <span aria-hidden="true">01</span>
            <p><strong>Pick up where you left off</strong><br />Your learning journey is ready when you are.</p>
          </div>
          <div className="enrollment-benefit">
            <span aria-hidden="true">02</span>
            <p><strong>Keep building your skills</strong><br />Explore practical courses made for curious minds.</p>
          </div>
        </section>

        <section className="enrollment-card login-card">
          <span className="section-kicker">Welcome back</span>
          <h2>Student login</h2>
          <p className="enrollment-card-intro">Sign in with your student account.</p>

          {error && <p className="enrollment-alert" role="alert">{error}</p>}
          {notice && <p className="login-notice" role="status">{notice}</p>}

          <form className="enrollment-form" onSubmit={handleSubmit}>
            <label>
              Email address
              <input
                name="email"
                type="email"
                value={email}
                onChange={(event) => setEmail(event.target.value)}
                required
                maxLength="254"
                autoComplete="email"
                placeholder="you@example.com"
              />
            </label>
            <label>
              Password
              <input
                name="password"
                type="password"
                required
                autoComplete="current-password"
                placeholder="Enter your password"
              />
            </label>
            <button className="button-primary enrollment-submit" type="submit" disabled={busy}>
              {busy ? 'Signing in...' : 'Sign in'}
              <span aria-hidden="true">→</span>
            </button>
          </form>

          <button
            className="login-reset"
            type="button"
            onClick={handlePasswordReset}
            disabled={busy}
          >
            Forgot password?
          </button>
          <p className="login-account-help">
            Need a student account? Contact your course administrator.
          </p>
        </section>
      </div>
    </main>
  )
}