import { useEffect, useState } from 'react'
import { getCourses } from '../data/courseStorage'
import { apiRequest, getAdminToken, resolveApiUrl } from '../data/api'
import { auth } from '../firebase/firebaseConfig'

export default function AdminDashboard({ admin, onSignOut }) {
  const [courses, setCourses] = useState([])
  const [loading, setLoading] = useState(true)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')
  const [registrations, setRegistrations] = useState([])
  const [registrationsLoading, setRegistrationsLoading] = useState(true)
  const [registrationSearch, setRegistrationSearch] = useState('')
  const [editingSlug, setEditingSlug] = useState('')
  const [search, setSearch] = useState('')
  const [title, setTitle] = useState('')
  const [author, setAuthor] = useState('')
  const [lessonItems, setLessonItems] = useState([])
  const totalLessons = courses.reduce((total, course) => total + course.lessons.length, 0)
  const instructorCount = new Set(courses.map((course) => course.author)).size
  const filteredCourses = courses.filter((course) =>
    `${course.title} ${course.author}`.toLowerCase().includes(search.trim().toLowerCase()),
  )

  useEffect(() => {
    let active = true
    Promise.all([
      getCourses(),
      apiRequest('/api/admin/registrations'),
    ])
      .then(([courseList, registrationList]) => {
        if (!active) return
        setCourses(courseList)
        setRegistrations(registrationList)
      })
      .catch((requestError) => {
        if (active) setError(requestError.message)
      })
      .finally(() => {
        if (active) {
          setLoading(false)
          setRegistrationsLoading(false)
        }
      })
    return () => {
      active = false
    }
  }, [])

  const filteredRegistrations = registrations.filter((registration) =>
    `${registration.name} ${registration.email} ${registration.course.title}`
      .toLowerCase()
      .includes(registrationSearch.trim().toLowerCase()),
  )

  async function handleExportRegistrations() {
    setError('')
    try {
      const token = getAdminToken() || (await auth.currentUser?.getIdToken())
      const response = await fetch(resolveApiUrl('/api/admin/registrations/export'), {
        headers: token ? { Authorization: `Bearer ${token}` } : {},
      })
      if (!response.ok) {
        throw new Error('Unable to export registrations CSV.')
      }
      const blob = await response.blob()
      const url = URL.createObjectURL(blob)
      const link = document.createElement('a')
      link.href = url
      link.download = 'student_registrations.csv'
      document.body.appendChild(link)
      link.click()
      link.remove()
      URL.revokeObjectURL(url)
    } catch (exportError) {
      setError(exportError.message || 'Unable to export registrations CSV.')
    }
  }

  function startEditing(course) {
    setEditingSlug(course.slug)
    setTitle(course.title)
    setAuthor(course.author)
    const detailsByTitle = new Map((course.lessonDetails ?? []).map((detail) => [detail.title, detail]))
    setLessonItems(course.lessons.map((lessonTitle) => ({
      title: lessonTitle,
      image: detailsByTitle.get(lessonTitle)?.image ?? '',
      video: detailsByTitle.get(lessonTitle)?.video ?? '',
      imageAlt: detailsByTitle.get(lessonTitle)?.imageAlt ?? '',
      imageFile: null,
      videoFile: null,
      removeImage: false,
      removeVideo: false,
    })))
    setMessage('')
    setError('')
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function resetEditor() {
    setEditingSlug('')
    setTitle('')
    setAuthor('')
    setLessonItems([])
  }

  async function handleSaveCourse(event) {
    event.preventDefault()
    setBusy(true)
    setError('')
    setMessage('')
    const lessons = lessonItems.filter((lesson) => lesson.title.trim())
    const payload = {
      title,
      author,
      lessons: lessons.map((lesson) => lesson.title.trim()),
    }
    const needsMultipart = lessons.some((lesson) =>
      lesson.imageFile || lesson.videoFile || lesson.removeImage || lesson.removeVideo,
    )
    let body = JSON.stringify(payload)
    let method = editingSlug ? 'PUT' : 'POST'

    if (needsMultipart) {
      const formData = new FormData()
      formData.append('title', title)
      formData.append('author', author)
      if (editingSlug) formData.append('_method', 'PUT')
      lessons.forEach((lesson, index) => {
        formData.append(`lessons[${index}]`, lesson.title.trim())
        formData.append(`lessonDetails[${index}][title]`, lesson.title.trim())
        if (lesson.imageFile) formData.append(`lessonDetails[${index}][imageFile]`, lesson.imageFile)
        if (lesson.videoFile) formData.append(`lessonDetails[${index}][videoFile]`, lesson.videoFile)
        if (lesson.removeImage) formData.append(`lessonDetails[${index}][removeImage]`, '1')
        if (lesson.removeVideo) formData.append(`lessonDetails[${index}][removeVideo]`, '1')
      })
      body = formData
      method = 'POST'
    }

    try {
      const course = await apiRequest(
        editingSlug ? `/api/courses/${encodeURIComponent(editingSlug)}` : '/api/courses',
        { method, body },
      )
      setCourses((current) => editingSlug
        ? current.map((item) => item.slug === editingSlug ? course : item)
        : [...current, course])
      setMessage(editingSlug ? 'Course updated.' : 'Course added.')
      resetEditor()
    } catch (requestError) {
      setError(requestError.message)
    } finally {
      setBusy(false)
    }
  }

  async function handleDeleteCourse(course) {
    if (!window.confirm(`Delete "${course.title}" and all of its lessons?`)) return
    setBusy(true)
    setError('')
    setMessage('')
    try {
      await apiRequest(`/api/courses/${encodeURIComponent(course.slug)}`, { method: 'DELETE' })
      setCourses((current) => current.filter((item) => item.slug !== course.slug))
      if (editingSlug === course.slug) resetEditor()
      setMessage(`${course.title} deleted.`)
    } catch (requestError) {
      setError(requestError.message)
    } finally {
      setBusy(false)
    }
  }

  return (
    <section className="admin-dashboard">
      <div className="admin-dashboard-heading">
        <div>
          <span className="section-kicker">STUDYCOURSE / ADMIN</span>
          <h1>Dashboard overview</h1>
          <p>Welcome back, <strong>{admin.username}</strong>. Here’s what’s happening today.</p>
        </div>
        <div className="admin-heading-actions">
          <nav className="admin-nav" aria-label="Admin dashboard navigation">
            <a href="#admin-overview">Overview</a>
            <a href="#all-courses">All courses</a>
            <a href="#registrations">Registrations</a>
            <a href="#add-course">Add course</a>
          </nav>
          <button className="admin-signout" type="button" onClick={onSignOut} disabled={busy}>
            <span aria-hidden="true">↗</span> Sign out
          </button>
        </div>
      </div>

      <div id="admin-overview" className="admin-overview" aria-label="Course management overview">
        <article className="admin-stat-card">
          <span className="admin-stat-icon">▤</span>
          <span className="admin-stat-label">Total courses</span>
          <strong>{courses.length}</strong>
        </article>
        <article className="admin-stat-card">
          <span className="admin-stat-icon admin-stat-icon-violet">▶</span>
          <span className="admin-stat-label">Total lessons</span>
          <strong>{totalLessons}</strong>
        </article>
        <article className="admin-stat-card">
          <span className="admin-stat-icon admin-stat-icon-orange">✦</span>
          <span className="admin-stat-label">Instructors</span>
          <strong>{instructorCount}</strong>
        </article>
        <article className="admin-stat-card">
          <span className="admin-stat-icon">◉</span>
          <span className="admin-stat-label">Registrations</span>
          <strong>{registrations.length}</strong>
        </article>
      </div>

      <div className="admin-dashboard-grid">
        <section id="add-course" className="admin-editor">
          <span className="section-kicker">{editingSlug ? 'Edit course' : 'New course'}</span>
          <h2>{editingSlug ? 'Update course details' : 'Add a course'}</h2>
          <form className="admin-form" onSubmit={handleSaveCourse}>
            <label>
              Course name
              <input value={title} onChange={(event) => setTitle(event.target.value)} required maxLength="80" />
            </label>
            <label>
              Instructor
              <input value={author} onChange={(event) => setAuthor(event.target.value)} required maxLength="60" />
            </label>
            <div className="admin-lesson-editor">
              <div className="admin-lesson-editor-heading">
                <strong>Course lessons</strong>
                <button
                  className="admin-add-lesson"
                  type="button"
                  onClick={() => setLessonItems((current) => [...current, {
                    title: '',
                    image: '',
                    video: '',
                    imageAlt: '',
                    imageFile: null,
                    videoFile: null,
                    removeImage: false,
                    removeVideo: false,
                  }])}
                >
                  + Add lesson
                </button>
              </div>
              {lessonItems.length === 0 && (
                <p className="admin-lesson-hint">Add a lesson, then optionally upload an image or video.</p>
              )}
              {lessonItems.map((lesson, index) => (
                <div className="admin-lesson-card" key={index}>
                  <div className="admin-lesson-card-heading">
                    <strong>Lesson {index + 1}</strong>
                    <button
                      className="admin-remove-lesson"
                      type="button"
                      onClick={() => setLessonItems((current) => current.filter((_, itemIndex) => itemIndex !== index))}
                      aria-label={`Remove lesson ${index + 1}`}
                    >
                      Remove
                    </button>
                  </div>
                  <label>
                    Lesson title
                    <input
                      value={lesson.title}
                      onChange={(event) => setLessonItems((current) => current.map((item, itemIndex) =>
                        itemIndex === index ? { ...item, title: event.target.value } : item,
                      ))}
                      maxLength="160"
                      placeholder="e.g. Getting started"
                    />
                  </label>
                  <div className="admin-media-row">
                    <label>
                      Lesson image <span>JPG, PNG, or WebP · max 10 MB</span>
                      <input
                        type="file"
                        accept="image/jpeg,image/png,image/webp"
                        onChange={(event) => setLessonItems((current) => current.map((item, itemIndex) =>
                          itemIndex === index
                            ? { ...item, imageFile: event.target.files?.[0] ?? null, removeImage: false }
                            : item,
                        ))}
                      />
                    </label>
                    <label>
                      Lesson video <span>MP4, WebM, or MOV · max 100 MB</span>
                      <input
                        type="file"
                        accept="video/mp4,video/webm,video/quicktime"
                        onChange={(event) => setLessonItems((current) => current.map((item, itemIndex) =>
                          itemIndex === index
                            ? { ...item, videoFile: event.target.files?.[0] ?? null, removeVideo: false }
                            : item,
                        ))}
                      />
                    </label>
                  </div>
                  {lesson.image && !lesson.removeImage && (
                    <div className="admin-current-media">
                      <img src={lesson.image} alt={lesson.imageAlt || `${lesson.title} lesson`} />
                      <button
                        className="admin-remove-lesson"
                        type="button"
                        onClick={() => setLessonItems((current) => current.map((item, itemIndex) =>
                          itemIndex === index ? { ...item, imageFile: null, removeImage: true } : item,
                        ))}
                      >
                        Remove image
                      </button>
                    </div>
                  )}
                  {lesson.video && !lesson.removeVideo && (
                    <div className="admin-current-media">
                      <video controls preload="metadata" src={lesson.video}>
                        Your browser does not support video playback.
                      </video>
                      <button
                        className="admin-remove-lesson"
                        type="button"
                        onClick={() => setLessonItems((current) => current.map((item, itemIndex) =>
                          itemIndex === index ? { ...item, videoFile: null, removeVideo: true } : item,
                        ))}
                      >
                        Remove video
                      </button>
                    </div>
                  )}
                  {lesson.imageFile && <p className="admin-lesson-hint">Image selected: {lesson.imageFile.name}</p>}
                  {lesson.videoFile && <p className="admin-lesson-hint">Video selected: {lesson.videoFile.name}</p>}
                </div>
              ))}
            </div>
            <div className="admin-form-actions">
              <button className="button-primary" type="submit" disabled={busy || loading}>
                {busy ? 'Saving...' : editingSlug ? 'Save changes' : 'Add course'}
                <span aria-hidden="true">→</span>
              </button>
              {editingSlug && <button className="admin-cancel" type="button" onClick={resetEditor}>Cancel</button>}
            </div>
          </form>
          {error && <p className="admin-message admin-message-error" role="alert">{error}</p>}
          {message && <p className="admin-message" role="status">{message}</p>}
        </section>

        <section id="all-courses" className="admin-course-list">
          <div className="admin-list-heading">
            <div>
              <span className="section-kicker">Your library</span>
              <h2>All courses <span>{courses.length}</span></h2>
            </div>
            <label className="admin-search">
              <span className="visually-hidden">Search courses</span>
              <input
                type="search"
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                placeholder="Search courses"
              />
            </label>
          </div>
          {loading ? (
            <p className="admin-empty" role="status">Loading courses...</p>
          ) : courses.length === 0 ? (
            <p className="admin-empty">No courses yet. Add one using the form.</p>
          ) : filteredCourses.length === 0 ? (
            <p className="admin-empty">No courses match “{search}”.</p>
          ) : (
            <ul>
              {filteredCourses.map((course) => (
                <li key={course.id}>
                  <div className="admin-course-copy">
                    <strong>{course.title}</strong>
                    <span>{course.author} · {course.lessons.length} lessons</span>
                  </div>
                  <div className="admin-course-actions">
                    <button type="button" onClick={() => startEditing(course)} disabled={busy}>Edit</button>
                    <button className="admin-delete" type="button" onClick={() => handleDeleteCourse(course)} disabled={busy}>Delete</button>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <section id="registrations" className="admin-registration-list">
        <div className="admin-list-heading">
          <div>
            <span className="section-kicker">Student activity</span>
            <h2>Course registrations <span>{registrations.length}</span></h2>
          </div>
          <div className="admin-registration-tools">
            <label className="admin-search">
              <span className="visually-hidden">Search registrations</span>
              <input
                type="search"
                value={registrationSearch}
                onChange={(event) => setRegistrationSearch(event.target.value)}
                placeholder="Search students"
              />
            </label>
            <button
              type="button"
              className="admin-export-btn"
              onClick={handleExportRegistrations}
              disabled={registrationsLoading}
            >
              Export CSV ↓
            </button>
          </div>
        </div>
        {registrationsLoading ? (
          <p className="admin-empty" role="status">Loading registrations...</p>
        ) : registrations.length === 0 ? (
          <p className="admin-empty">No course registrations yet.</p>
        ) : filteredRegistrations.length === 0 ? (
          <p className="admin-empty">No registrations match "{registrationSearch}".</p>
        ) : (
          <div className="admin-registration-table-wrap">
            <table className="admin-registration-table">
              <thead>
                <tr>
                  <th>Student</th>
                  <th>Email</th>
                  <th>Course</th>
                  <th>Registered</th>
                </tr>
              </thead>
              <tbody>
                {filteredRegistrations.map((registration) => (
                  <tr key={registration.id}>
                    <td>{registration.name}</td>
                    <td>{registration.email}</td>
                    <td>{registration.course.title}</td>
                    <td>
                      {registration.registeredAt
                        ? new Date(registration.registeredAt).toLocaleString()
                        : 'Unknown'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </section>
  )
}