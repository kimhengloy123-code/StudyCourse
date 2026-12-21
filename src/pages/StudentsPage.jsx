import { useCallback, useEffect, useMemo, useState } from 'react'
import CourseCatalog from '../components/CourseCatalog'
import { courses as defaultCourses } from '../data/courses'
import { getCourses, getCourseSlug } from '../data/courseStorage'
import { getCourseProgressStats, useLearningProgress } from '../data/learningProgress'

export default function StudentsPage({ variant = 'students' }) {
  const isCoursesPage = variant === 'courses'
  const [courses, setCourses] = useState(defaultCourses)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const { progress } = useLearningProgress()

  const loadCourses = useCallback(() => {
    setLoading(true)
    setError('')
    getCourses()
      .then(setCourses)
      .catch((loadError) => {
        console.error('Unable to load courses for students.', loadError)
        setError(loadError.message)
      })
      .finally(() => setLoading(false))
  }, [])

  useEffect(() => {
    loadCourses()
  }, [loadCourses])

  const summary = useMemo(() => {
    let startedCourses = 0
    let completedCourses = 0
    let completedLessons = 0

    for (const course of courses) {
      const slug = course.slug ?? getCourseSlug(course.title)
      const stats = getCourseProgressStats(progress, slug, course.lessons?.length || 0)
      if (stats.isStarted) startedCourses += 1
      if (stats.isCompleted) completedCourses += 1
      completedLessons += stats.completedCount
    }

    const resumeCourse = progress.lastVisited?.slug
      ? courses.find((c) => (c.slug ?? getCourseSlug(c.title)) === progress.lastVisited.slug)
      : null

    const resumeSlug = resumeCourse ? (resumeCourse.slug ?? getCourseSlug(resumeCourse.title)) : null
    const resumeStats = resumeCourse
      ? getCourseProgressStats(progress, resumeSlug, resumeCourse.lessons?.length || 0)
      : null

    return {
      startedCourses,
      completedCourses,
      completedLessons,
      savedCount: progress.bookmarks.length,
      resumeCourse,
      resumeSlug,
      resumeStats,
    }
  }, [courses, progress])

  return (
    <main className="course-page student-page">
      <section className="student-hero">
        <span className="course-hero-kicker">
          {isCoursesPage ? 'Course library' : 'Student learning hub'}
        </span>
        <h1>
          {isCoursesPage ? 'Find a course to move forward.' : 'Your personal learning space.'}
        </h1>
        <p>
          {isCoursesPage
            ? 'Browse practical courses, filter by topic, bookmark tracks for later, and build hands-on tech skills step by step.'
            : 'Track your completed lessons, resume active tracks in one click, and register for new free courses anytime.'}
        </p>
        <div className="student-hero-actions">
          <a className="button-primary" href="#student-courses">
            {isCoursesPage ? 'Browse the library' : 'Explore courses'} <span aria-hidden="true">↓</span>
          </a>
          <a className="student-hero-secondary" href="/register">
            Register for a course →
          </a>
        </div>
      </section>

      <section className="student-stats-grid" aria-label="Your learning progress summary">
        <div className="student-stat-box">
          <span className="student-stat-icon" aria-hidden="true">⚡</span>
          <div>
            <strong>{summary.startedCourses}</strong>
            <span>Courses in progress</span>
          </div>
        </div>
        <div className="student-stat-box">
          <span className="student-stat-icon is-violet" aria-hidden="true">✓</span>
          <div>
            <strong>{summary.completedLessons}</strong>
            <span>Lessons completed</span>
          </div>
        </div>
        <div className="student-stat-box">
          <span className="student-stat-icon is-lime" aria-hidden="true">🏆</span>
          <div>
            <strong>{summary.completedCourses}</strong>
            <span>Tracks mastered</span>
          </div>
        </div>
        <div className="student-stat-box">
          <span className="student-stat-icon is-amber" aria-hidden="true">★</span>
          <div>
            <strong>{summary.savedCount}</strong>
            <span>Saved courses</span>
          </div>
        </div>
      </section>

      {summary.resumeCourse && summary.resumeStats && (
        <section className="student-resume-banner" aria-label="Continue where you left off">
          <div className="student-resume-info">
            <span className="section-kicker">Continue where you left off</span>
            <h2>{summary.resumeCourse.title}</h2>
            <p>
              {summary.resumeStats.completedCount} of {summary.resumeStats.totalLessons} lessons completed ({summary.resumeStats.percent}%)
            </p>
            <div className="student-resume-bar">
              <span style={{ width: `${summary.resumeStats.percent}%` }} />
            </div>
          </div>
          <a className="button-primary" href={`/courses/${summary.resumeSlug}/lessons`}>
            {summary.resumeStats.isCompleted ? 'Review track' : 'Resume learning'} <span aria-hidden="true">→</span>
          </a>
        </section>
      )}

      <section className="student-courses" id="student-courses">
        <div className="section-heading course-heading">
          <div>
            <span className="section-kicker">{isCoursesPage ? 'Explore' : 'Course library'}</span>
            <h2>{isCoursesPage ? 'All available courses' : 'Find a course to join'}</h2>
          </div>
        </div>

        {loading && courses.length === 0 && (
          <p className="course-form-message" role="status">Loading courses...</p>
        )}
        {error && courses.length === 0 && (
          <p className="course-form-message" role="alert">
            Unable to load courses. {error}{' '}
            <button className="text-link" type="button" onClick={loadCourses}>Retry</button>
          </p>
        )}

        <CourseCatalog courses={courses} layout="students" />
      </section>
    </main>
  )
}
