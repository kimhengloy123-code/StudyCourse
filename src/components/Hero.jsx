import { useMemo, useState } from 'react'
import { courses as defaultCourses, inferCourseCategory } from '../data/courses'
import { getCourseSlug } from '../data/courseStorage'
import { getCourseProgressStats, useLearningProgress } from '../data/learningProgress'
import { getCourseBranding } from '../data/courseLogos'

export default function Hero({ courses = defaultCourses }) {
  const { progress } = useLearningProgress()
  const availableCourses = courses.length ? courses : defaultCourses
  const [spotlightIndex, setSpotlightIndex] = useState(0)

  const totalLessons = useMemo(
    () => availableCourses.reduce((sum, item) => sum + (item.lessons?.length || 4), 0),
    [availableCourses],
  )

  const activeCourse = useMemo(() => {
    if (progress.lastVisited?.slug) {
      const match = availableCourses.find(
        (item) => (item.slug ?? getCourseSlug(item.title)) === progress.lastVisited.slug,
      )
      if (match) return match
    }
    return availableCourses[spotlightIndex % availableCourses.length] ?? availableCourses[0]
  }, [availableCourses, progress.lastVisited, spotlightIndex])

  const activeSlug = activeCourse ? (activeCourse.slug ?? getCourseSlug(activeCourse.title)) : 'data-science'
  const activeLessonCount = activeCourse?.lessons?.length || 6
  const activeStats = getCourseProgressStats(progress, activeSlug, activeLessonCount)
  const displayPercent = activeStats.isStarted ? activeStats.percent : 50
  const nextLessonNumber = Math.min(activeLessonCount, activeStats.completedCount + 1)
  const ringCircumference = 2 * Math.PI * 18
  const ringOffset = ringCircumference - (displayPercent / 100) * ringCircumference
  const activeBranding = getCourseBranding(activeCourse ? { ...activeCourse, slug: activeSlug } : activeSlug)

  const cyclePreviewCourse = () => {
    setSpotlightIndex((current) => (current + 1) % availableCourses.length)
  }

  return (
    <main id="hero">
      <div className="hero-copy">
        <div className="eyebrow">
          <span />
          Learn without limits · 100% Free
        </div>
        <h1>
          Learn today. <em>Lead tomorrow.</em>
        </h1>
        <p className="hero-lead">
          Practical courses, interactive code &amp; dataset walkthroughs, and step-by-step progress tracking that turns curiosity into real-world tech skills.
        </p>

        <div className="hero-actions">
          <a className="button-primary" href="#course">
            Explore courses <span aria-hidden="true">→</span>
          </a>
          <a className="button-secondary hero-secondary-pill" href="/register">
            Register free <span aria-hidden="true">→</span>
          </a>
        </div>

        <div className="hero-stats" aria-label="Platform highlights">
          <div className="hero-stat-item">
            <strong>{availableCourses.length}+</strong>
            <span>Hands-on courses</span>
          </div>
          <div className="hero-stat-divider" aria-hidden="true" />
          <div className="hero-stat-item">
            <strong>{totalLessons}+</strong>
            <span>Guided lessons</span>
          </div>
          <div className="hero-stat-divider" aria-hidden="true" />
          <div className="hero-stat-item">
            <strong>4.9★</strong>
            <span>Student rating</span>
          </div>
        </div>
      </div>

      <div className="hero-visual" aria-label="Interactive learning dashboard preview">
        <div className="orbit orbit-one" />
        <div className="orbit orbit-two" />

        <div className="hero-card">
          <div className="learning-top">
            <div>
              <small>
                {activeStats.isStarted ? 'Continue your path' : `${inferCourseCategory(activeCourse)} spotlight`}
              </small>
              <strong>{activeCourse?.title ?? 'Data Science'}</strong>
            </div>
            <div className="hero-ring-wrap" aria-label={`${displayPercent}% complete`}>
              <svg className="hero-progress-svg" viewBox="0 0 44 44" aria-hidden="true">
                <circle className="hero-ring-track" cx="22" cy="22" r="18" />
                <circle
                  className="hero-ring-fill"
                  cx="22"
                  cy="22"
                  r="18"
                  strokeDasharray={ringCircumference}
                  strokeDashoffset={ringOffset}
                />
              </svg>
              <span>{displayPercent}%</span>
            </div>
          </div>

          <a
            className="lesson-preview"
            href={`/courses/${activeSlug}/lessons`}
            aria-label={`Open ${activeCourse?.title ?? 'course'} lessons`}
            style={activeBranding ? { background: activeBranding.gradient } : undefined}
          >
            {activeBranding ? (
              <span className="hero-preview-logos" aria-hidden="true">
                {activeBranding.primary.map((logo) => (
                  <img key={logo.key} src={logo.src} alt="" />
                ))}
              </span>
            ) : activeCourse?.image && (
              <img className="hero-preview-art" src={activeCourse.image} alt="" aria-hidden="true" />
            )}
            <span className="lesson-play">▶</span>
            <div className="lesson-lines">
              <i />
              <i />
              <i />
            </div>
            <span className="hero-preview-badge">
              {activeStats.isCompleted ? 'Completed ✓' : `Lesson ${nextLessonNumber} of ${activeLessonCount}`}
            </span>
          </a>

          <div className="lesson-meta">
            <span>{activeCourse?.lessons?.[nextLessonNumber - 1] ?? 'Interactive code & data'}</span>
            {!progress.lastVisited?.slug && availableCourses.length > 1 ? (
              <button className="hero-cycle-btn" type="button" onClick={cyclePreviewCourse}>
                Next preview ↻
              </button>
            ) : (
              <a className="hero-resume-link" href={`/courses/${activeSlug}/lessons`}>
                Resume →
              </a>
            )}
          </div>
        </div>

        <div className="float-card float-course">
          <span className="float-icon">✦</span>
          <div>
            <strong>+{availableCourses.length} Free Tracks</strong>
            <small>Code, datasets &amp; quizzes</small>
          </div>
        </div>

        <div className="float-card float-rate">
          <span className="star">★</span>
          <div>
            <strong>Self-Paced Progress</strong>
            <small>Saved automatically</small>
          </div>
        </div>
      </div>
    </main>
  )
}
