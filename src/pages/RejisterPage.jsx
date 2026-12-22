import { useEffect, useState } from 'react'
import { courses as defaultCourses } from '../data/courses'
import { getCourses } from '../data/courseStorage'
import { resolveApiUrl } from '../data/api'

async function submitRegistration(registration) {
  const response = await fetch(resolveApiUrl('/api/registrations'), {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(registration),
  })
  const result = await response.json().catch(() => ({}))
  if (!response.ok) throw new Error(result.error || result.message || 'Could not complete your registration.')
  return result
}

export default function RejisterPage() {
  const requestedCourse = new URLSearchParams(window.location.search).get('course') ?? ''
  const [courses, setCourses] = useState(defaultCourses)
  const [courseSlug, setCourseSlug] = useState(requestedCourse)
  const [loadingCourses, setLoadingCourses] = useState(true)
  const [databaseError, setDatabaseError] = useState('')
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [registration, setRegistration] = useState(null)

  useEffect(() => {
    let active = true
    getCourses()
      .then((loadedCourses) => {
        if (!active) return
        setCourses(loadedCourses)
        setCourseSlug((current) =>
          loadedCourses.some((course) => course.slug === current) ? current : '',
        )
        setDatabaseError('')
      })
      .catch((loadError) => {
        if (active) setDatabaseError(loadError.message)
      })
      .finally(() => {
        if (active) setLoadingCourses(false)
      })
    return () => {
      active = false
    }
  }, [])

  const selectedCourse = courses.find((course) => course.slug === courseSlug)

  async function handleSubmit(event) {
    event.preventDefault()
    setBusy(true)
    setError('')
    const formData = new FormData(event.currentTarget)
    try {
      const result = await submitRegistration({
        name: formData.get('name'),
        email: formData.get('email'),
        courseSlug,
      })
      setRegistration(result)
    } catch (submitError) {
      setError(submitError.message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <main className="enrollment-page">
      <div className="enrollment-layout">
        <section className="enrollment-intro">
          <span className="course-hero-kicker">Your next chapter</span>
          <h1>Make room for a new skill.</h1>
          <p>Choose the course that fits your goals. You can change your selection before you register.</p>
          <div className="enrollment-benefit">
            <span aria-hidden="true">01</span>
            <p><strong>Choose your path</strong><br />Pick any course from the learning library.</p>
          </div>
          <div className="enrollment-benefit">
            <span aria-hidden="true">02</span>
            <p><strong>Learn at your pace</strong><br />Your course lessons will be ready when you are.</p>
          </div>
        </section>

        <section className="enrollment-card">
          {registration ? (
            <div className="enrollment-success" role="status">
              <span className="enrollment-success-mark" aria-hidden="true">✓</span>
              <span className="section-kicker">You're registered</span>
              <h2>Welcome to {registration.course.title}.</h2>
              <p>We saved your registration for <strong>{registration.course.title}</strong>.</p>
              <p
                className={`registration-email-status ${registration.emailSent ? 'is-sent' : 'is-pending'}`}
              >
                {registration.emailMessage ?? 'Your registration is saved, but email status is unavailable.'}
              </p>
              <a className="button-primary" href={`/courses/${registration.course.slug}/lessons`}>
                View course lessons <span aria-hidden="true">→</span>
              </a>
            </div>
          ) : (
            <>
              <span className="section-kicker">Course registration</span>
              <h2>Start learning</h2>
              <p className="enrollment-card-intro">Tell us where to welcome you.</p>

              {databaseError && (
                <p className="enrollment-alert" role="alert">
                  Course list is using saved defaults because the database is unavailable. Registration needs the database server.
                </p>
              )}
              {error && <p className="enrollment-alert" role="alert">{error}</p>}

              <form className="enrollment-form" onSubmit={handleSubmit}>
                <label>
                  Full name
                  <input name="name" type="text" required minLength="1" maxLength="80" autoComplete="name" placeholder="Your name" />
                </label>
                <label>
                  Email address
                  <input name="email" type="email" required maxLength="254" autoComplete="email" placeholder="you@example.com" />
                </label>
                <label>
                  Choose a course
                  <select
                    name="course"
                    value={courseSlug}
                    onChange={(event) => setCourseSlug(event.target.value)}
                    required
                    disabled={loadingCourses}
                  >
                    <option value="" disabled>{loadingCourses ? 'Loading courses...' : 'Select a course'}</option>
                    {courses.map((course) => (
                      <option key={course.slug} value={course.slug}>{course.title}</option>
                    ))}
                  </select>
                </label>
                {selectedCourse && (
                  <>
                    <p className="enrollment-selection">
                      Selected: <strong>{selectedCourse.title}</strong> · {selectedCourse.lessons.length} lessons
                    </p>
                    <a className="course-link enrollment-preview-link" href={`/courses/${selectedCourse.slug}/lessons`}>
                      View course lessons <span aria-hidden="true">→</span>
                    </a>
                  </>
                )}
                <button className="button-primary enrollment-submit" type="submit" disabled={busy || loadingCourses}>
                  {busy ? 'Registering...' : 'Register for this course'}
                  <span aria-hidden="true">→</span>
                </button>
              </form>
              <p className="enrollment-privacy">Your details are only used to record this course registration.</p>
            </>
          )}
        </section>
      </div>
    </main>
  )
}