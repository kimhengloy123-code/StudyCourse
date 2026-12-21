import { useEffect, useMemo, useState } from 'react'
import { courses as builtInCourses } from '../data/courses'
import { getCourseProgressStats, useLearningProgress } from '../data/learningProgress'
import { getCourseBranding } from '../data/courseLogos'
import { triggerButtonRipple } from '../utils/buttonRipple'
import TechLogoStack from './TechLogoStack'

function parseMinutes(duration) {
  if (!duration) return 0
  const match = String(duration).match(/(\d+)/)
  return match ? Number(match[1]) : 0
}

function buildLessonDetails(course) {
  const rawLessons = course.lessons?.length
    ? course.lessons
    : ['Getting started', 'Core concepts', 'Guided practice', 'Course project']

  const builtInCourse = builtInCourses.find((item) => item.slug === course.slug)
  const builtInLookup = new Map()
  const apiLookup = new Map()

  for (const detail of builtInCourse?.lessonDetails ?? []) {
    if (detail?.title) builtInLookup.set(detail.title, detail)
  }
  for (const detail of course.lessonDetails ?? []) {
    if (detail?.title) apiLookup.set(detail.title, detail)
  }

  return rawLessons.map((lessonEntry, index) => {
    const title = typeof lessonEntry === 'string' ? lessonEntry : lessonEntry.title
    const apiSaved = apiLookup.get(title) || (typeof lessonEntry === 'object' ? lessonEntry : null)
    const fallbackSaved = builtInLookup.get(title)
    const saved = apiSaved || fallbackSaved

    const keyPoints = Array.isArray(saved?.keyPoints) && saved.keyPoints.length
      ? saved.keyPoints
      : fallbackSaved?.keyPoints ?? [
          `Understand the core idea behind "${title}".`,
          'Follow a beginner-friendly walkthrough with clear code and data.',
          'Apply the concept in a short practice task before moving on.',
        ]

    return {
      title,
      duration: saved?.duration || fallbackSaved?.duration || '20 min',
      summary:
        saved?.summary ||
        fallbackSaved?.summary ||
        `Step-by-step walkthrough covering ${title.toLowerCase()} in ${course.title}.`,
      keyPoints,
      practice:
        saved?.practice ||
        fallbackSaved?.practice ||
        `Practice "${title}" using a small example file and verify your output.`,
      example: saved?.example || fallbackSaved?.example || '',
      sampleData: saved?.sampleData || fallbackSaved?.sampleData || null,
      image: saved?.image || fallbackSaved?.image || '',
      imageAlt: saved?.imageAlt || fallbackSaved?.imageAlt || `${title} visual overview`,
      video: saved?.video || fallbackSaved?.video || '',
      index,
    }
  })
}

export default function CourseLessons({ course, loading, error, onRetry }) {
  const [openLessons, setOpenLessons] = useState(() => new Set([0]))
  const [copiedIndex, setCopiedIndex] = useState(null)
  const { progress, toggleLesson, toggleBookmark, togglePractice, recordVisit } = useLearningProgress()

  useEffect(() => {
    setOpenLessons(new Set([0]))
    if (course?.slug) {
      recordVisit(course.slug, 0)
    }
  }, [course?.slug, recordVisit])

  const lessons = useMemo(() => (course ? buildLessonDetails(course) : []), [course])

  if (loading) {
    return (
      <main className="course-page course-page-empty">
        <p role="status">Loading course lessons...</p>
      </main>
    )
  }

  if (error && !course) {
    return (
      <main className="course-page course-page-empty">
        <section className="course-not-found">
          <span className="section-kicker">Course unavailable</span>
          <h1>We couldn't load this course.</h1>
          <p>{error}</p>
          <button className="button-primary" type="button" onClick={onRetry}>Try again</button>
          <a className="course-back-link" href="/courses">Back to courses</a>
        </section>
      </main>
    )
  }

  if (!course) {
    return (
      <main className="course-page course-page-empty">
        <section className="course-not-found">
          <span className="section-kicker">Course unavailable</span>
          <h1>We couldn't find that course.</h1>
          <p>It may have been removed from this browser.</p>
          <a className="button-primary" href="/courses">Browse courses <span aria-hidden="true">→</span></a>
        </section>
      </main>
    )
  }

  const builtInMeta = builtInCourses.find((item) => item.slug === course.slug)
  const courseLevel = course.level || builtInMeta?.level || 'Beginner'
  const courseOverview =
    course.overview ||
    builtInMeta?.overview ||
    'Build practical skills with a clear, step-by-step course designed for curious minds.'
  const totalMinutes = lessons.reduce((sum, lesson) => sum + parseMinutes(lesson.duration), 0)
  const totalTimeLabel = totalMinutes >= 60
    ? `${Math.floor(totalMinutes / 60)}h ${totalMinutes % 60}m`
    : `${totalMinutes} min`
  const allExpanded = lessons.length > 0 && openLessons.size === lessons.length

  const progressStats = getCourseProgressStats(progress, course.slug, lessons.length)
  const completedSet = new Set(progressStats.completedIndices)
  const practiceDoneSet = new Set(progress.practiceDone?.[course.slug] ?? [])
  const isBookmarked = progress.bookmarks.includes(course.slug)
  const nextIncompleteIndex = lessons.findIndex((_, idx) => !completedSet.has(idx))
  const branding = getCourseBranding(course)

  function toggleOpenLesson(index) {
    setOpenLessons((current) => {
      const next = new Set(current)
      if (next.has(index)) next.delete(index)
      else next.add(index)
      return next
    })
  }

  function openAndScrollTo(index) {
    setOpenLessons((current) => {
      const next = new Set(current)
      next.add(index)
      return next
    })
    setTimeout(() => {
      const element = document.getElementById(`lesson-${index + 1}`)
      element?.scrollIntoView({ behavior: 'smooth', block: 'nearest' })
    }, 30)
  }

  function toggleAllLessons() {
    if (allExpanded) {
      setOpenLessons(new Set())
      return
    }
    setOpenLessons(new Set(lessons.map((_, index) => index)))
  }

  async function handleCopyCode(codeText, index) {
    try {
      await navigator.clipboard.writeText(codeText)
      setCopiedIndex(index)
      setTimeout(() => {
        setCopiedIndex((current) => (current === index ? null : current))
      }, 1800)
    } catch (copyError) {
      console.error('Unable to copy code example.', copyError)
    }
  }

  return (
    <main className="course-page course-page-clean">
      <div className="course-breadcrumb">
        <a href="/courses" className="course-back-link">← All courses</a>
        <button
          type="button"
          className={`course-hero-bookmark${isBookmarked ? ' is-saved' : ''}`}
          onClick={() => toggleBookmark(course.slug)}
          aria-pressed={isBookmarked}
        >
          <span aria-hidden="true">{isBookmarked ? '★' : '☆'}</span>
          {isBookmarked ? 'Saved' : 'Save'}
        </button>
      </div>

      <section className="course-hero course-hero-clean">
        <div className="course-hero-copy">
          <div className="course-clean-header">
            {branding && (
              <div className="course-clean-badge" style={{ background: branding.gradient }}>
                <img src={branding.primary[0]?.src} alt="" aria-hidden="true" />
              </div>
            )}
            <span className="course-hero-kicker">{courseLevel}</span>
          </div>

          <h1>{course.title}</h1>
          <p>{courseOverview}</p>

          <div className="course-clean-meta">
            <span>{lessons.length} lessons</span>
            <span aria-hidden="true">·</span>
            <span>~{totalTimeLabel}</span>
            <span aria-hidden="true">·</span>
            <span>By {course.author}</span>
          </div>

          {branding && (
            <div className="course-clean-tools">
              <TechLogoStack logos={branding.stack} max={6} showNames />
            </div>
          )}
        </div>
      </section>

      {progressStats.isCompleted && (
        <section className="course-celebration-banner" role="status">
          <div className="course-celebration-copy">
            <span className="course-celebration-badge">✓ Completed</span>
            <h2>You finished {course.title}.</h2>
            <p>All {lessons.length} lessons are checked off. Great work!</p>
          </div>
          <div className="course-celebration-actions">
            <button type="button" className="button-primary" onClick={() => window.print()}>
              Print summary
            </button>
            <a className="course-celebration-next" href="/courses">
              More courses →
            </a>
          </div>
        </section>
      )}

      <div className="course-layout">
        <section className="curriculum-panel curriculum-panel-clean" aria-labelledby="curriculum-title">
          <div className="curriculum-heading">
            <div>
              <span className="section-kicker">Curriculum</span>
              <h2 id="curriculum-title">Lessons</h2>
            </div>
            <div className="curriculum-heading-actions">
              <button
                className="curriculum-toggle-all"
                type="button"
                onClick={toggleAllLessons}
              >
                {allExpanded ? 'Collapse all' : 'Expand all'}
              </button>
              <span className="curriculum-count">
                {progressStats.completedCount}/{lessons.length} done
              </span>
            </div>
          </div>

          <ol className="lesson-list">
            {lessons.map((lesson) => {
              const index = lesson.index
              const isOpen = openLessons.has(index)
              const isLessonDone = completedSet.has(index)
              const isPracticeDone = practiceDoneSet.has(index)
              const panelId = `lesson-detail-${index + 1}`

              return (
                <li
                  className={`lesson-item${isOpen ? ' is-open' : ''}${isLessonDone ? ' is-done' : ''}`}
                  id={`lesson-${index + 1}`}
                  key={`${lesson.title}-${index}`}
                >
                  <button
                    className="lesson-toggle"
                    type="button"
                    aria-expanded={isOpen}
                    aria-controls={panelId}
                    onClick={() => toggleOpenLesson(index)}
                  >
                    <span className="lesson-number">
                      {isLessonDone ? '✓' : String(index + 1).padStart(2, '0')}
                    </span>
                    <span className="lesson-item-copy">
                      <span className="lesson-item-title">{lesson.title}</span>
                      <span className="lesson-item-meta">
                        <span className="lesson-duration">{lesson.duration}</span>
                        {isLessonDone && <span className="lesson-done-text">Completed</span>}
                      </span>
                    </span>
                    <span className="lesson-arrow" aria-hidden="true">{isOpen ? '−' : '+'}</span>
                  </button>

                  {isOpen && (
                    <div className="lesson-detail-panel" id={panelId}>
                      <p className="lesson-detail-summary">{lesson.summary}</p>

                      {lesson.video && (
                        <figure className="lesson-visual">
                          <video className="lesson-visual-video" controls preload="metadata">
                            <source src={lesson.video} />
                            Your browser does not support video playback.
                          </video>
                        </figure>
                      )}

                      <div className="lesson-detail-block">
                        <h3>Key takeaways</h3>
                        <ul className="lesson-key-points">
                          {lesson.keyPoints.map((point) => (
                            <li key={point}>{point}</li>
                          ))}
                        </ul>
                      </div>

                      {lesson.example && (
                        <div className="lesson-detail-block">
                          <div className="lesson-code-header">
                            <h3>Example</h3>
                            <button
                              type="button"
                              className={`lesson-copy-btn${copiedIndex === index ? ' is-copied' : ''}`}
                              onClick={() => handleCopyCode(lesson.example, index)}
                            >
                              {copiedIndex === index ? '✓ Copied' : 'Copy'}
                            </button>
                          </div>
                          <pre className="lesson-example-code"><code>{lesson.example}</code></pre>
                        </div>
                      )}

                      {lesson.sampleData && (
                        <div className="lesson-detail-block">
                          <h3>{lesson.sampleData.title || 'Sample output'}</h3>
                          <div className="lesson-data-card">
                            {Array.isArray(lesson.sampleData.headers) && Array.isArray(lesson.sampleData.rows) && (
                              <div className="lesson-data-table-wrap">
                                <table className="lesson-data-table">
                                  <thead>
                                    <tr>
                                      {lesson.sampleData.headers.map((header) => (
                                        <th key={header} scope="col">{header}</th>
                                      ))}
                                    </tr>
                                  </thead>
                                  <tbody>
                                    {lesson.sampleData.rows.map((row, rowIndex) => (
                                      <tr key={rowIndex}>
                                        {row.map((cell, cellIndex) => (
                                          <td key={cellIndex}>{cell}</td>
                                        ))}
                                      </tr>
                                    ))}
                                  </tbody>
                                </table>
                              </div>
                            )}
                            {lesson.sampleData.output && (
                              <div className="lesson-data-output">
                                <span className="lesson-data-output-label">Output</span>
                                <pre><code>{lesson.sampleData.output}</code></pre>
                              </div>
                            )}
                          </div>
                        </div>
                      )}

                      <div className={`lesson-practice-box${isPracticeDone ? ' is-checked' : ''}`}>
                        <div className="lesson-practice-header">
                          <span className="lesson-practice-label">Practice</span>
                          <button
                            type="button"
                            className={`lesson-practice-check${isPracticeDone ? ' is-done' : ''}`}
                            onClick={() => togglePractice(course.slug, index)}
                            aria-pressed={isPracticeDone}
                          >
                            {isPracticeDone ? '✓ Done' : 'Mark done'}
                          </button>
                        </div>
                        <p>{lesson.practice}</p>
                      </div>

                      <div className="lesson-step-nav">
                        <div className="lesson-step-left">
                          {index > 0 && (
                            <button
                              className="lesson-step-button"
                              type="button"
                              onClick={() => openAndScrollTo(index - 1)}
                            >
                              ← Previous
                            </button>
                          )}
                          <button
                            type="button"
                            className={`lesson-complete-button cool-btn${isLessonDone ? ' is-done' : ''}`}
                            onPointerDown={triggerButtonRipple}
                            onClick={() => toggleLesson(course.slug, index)}
                          >
                            {isLessonDone ? '✓ Completed' : 'Mark complete'}
                          </button>
                        </div>

                        {index < lessons.length - 1 && (
                          <button
                            className="lesson-step-button lesson-step-next"
                            type="button"
                            onClick={() => openAndScrollTo(index + 1)}
                          >
                            Next lesson →
                          </button>
                        )}
                      </div>
                    </div>
                  )}
                </li>
              )
            })}
          </ol>
        </section>

        <aside className="course-summary course-summary-clean">
          <div className="course-sidebar-progress">
            <div className="course-sidebar-progress-top">
              <strong>Progress</strong>
              <span>{progressStats.percent}%</span>
            </div>
            <div className="course-sidebar-progress-bar">
              <span style={{ width: `${progressStats.percent}%` }} />
            </div>
            <small className="course-sidebar-sub">
              {progressStats.completedCount} of {lessons.length} lessons completed
            </small>
          </div>

          <dl className="course-clean-facts">
            <div>
              <dt>Lessons</dt>
              <dd>{lessons.length}</dd>
            </div>
            <div>
              <dt>Duration</dt>
              <dd>~{totalTimeLabel}</dd>
            </div>
            <div>
              <dt>Level</dt>
              <dd>{courseLevel}</dd>
            </div>
            <div>
              <dt>Instructor</dt>
              <dd>{course.author}</dd>
            </div>
          </dl>

          <a
            className="course-start-link cool-btn"
            href={`#lesson-${(nextIncompleteIndex >= 0 ? nextIncompleteIndex : 0) + 1}`}
            onPointerDown={triggerButtonRipple}
            onClick={(event) => {
              event.preventDefault()
              openAndScrollTo(nextIncompleteIndex >= 0 ? nextIncompleteIndex : 0)
            }}
          >
            {progressStats.isCompleted
              ? 'Review Lesson 01'
              : progressStats.isStarted
                ? `Continue Lesson ${String(nextIncompleteIndex + 1).padStart(2, '0')}`
                : 'Start Lesson 01'}{' '}
            <span aria-hidden="true">→</span>
          </a>
          <a
            className="course-register-cta cool-btn"
            href={`/register?course=${encodeURIComponent(course.slug)}`}
            onPointerDown={triggerButtonRipple}
          >
            Register for course <span aria-hidden="true">＋</span>
          </a>
        </aside>
      </div>
    </main>
  )
}
