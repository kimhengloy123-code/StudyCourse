import { getCourseSlug } from '../data/courseStorage'
import { courses as builtInCourses, inferCourseCategory } from '../data/courses'
import { getCourseBranding } from '../data/courseLogos'
import { triggerButtonRipple } from '../utils/buttonRipple'
import TechLogoStack from './TechLogoStack'

export default function CourseCard({
  author,
  image,
  title,
  slug,
  level,
  lessons,
  overview,
  index,
  progressStats,
  isBookmarked = false,
  onToggleBookmark,
}) {
  const icons = ['⌘', '</>', 'Java', '⌁', 'C++', 'Py', 'HTML', 'JS', 'Shield', 'SQL']
  const resolvedSlug = slug ?? getCourseSlug(title)
  const builtInMatch = builtInCourses.find((course) => course.slug === resolvedSlug)
  const courseImage = image ?? builtInMatch?.image
  const categoryLabel = inferCourseCategory({ slug: resolvedSlug, title, overview })
  const courseLevel = level || builtInMatch?.level || 'Beginner'
  const lessonCount = lessons?.length || builtInMatch?.lessons?.length || 4
  const percent = progressStats?.percent ?? 0
  const isCompleted = progressStats?.isCompleted ?? false
  const isStarted = progressStats?.isStarted ?? false
  const branding = getCourseBranding({ slug: resolvedSlug, title })

  return (
    <article className={`card${isCompleted ? ' card-completed' : ''}`}>
      <div
        className={`course-cover course-cover-${(index % 4) + 1}${branding ? ' course-cover-branded' : ''}`}
        style={branding ? { background: branding.gradient } : undefined}
      >
        <span className="course-category">{categoryLabel}</span>
        {onToggleBookmark && (
          <button
            type="button"
            className={`course-bookmark-btn${isBookmarked ? ' is-saved' : ''}`}
            onClick={(event) => {
              triggerButtonRipple(event)
              onToggleBookmark()
            }}
            aria-label={isBookmarked ? `Remove ${title} from saved courses` : `Save ${title}`}
            aria-pressed={isBookmarked}
            title={isBookmarked ? 'Saved course' : 'Save course'}
          >
            {isBookmarked ? '★' : '☆'}
          </button>
        )}
        {branding ? (
          <div className={`course-logo-tiles count-${branding.primary.length}`}>
            {branding.primary.map((logo) => (
              <span className="course-logo-tile" key={logo.key}>
                <img src={logo.src} alt={`${logo.name} logo`} loading="lazy" />
              </span>
            ))}
          </div>
        ) : courseImage ? (
          <img className="course-cover-image" src={courseImage} alt="" loading="lazy" />
        ) : (
          <strong>{icons[index % icons.length]}</strong>
        )}
        {isCompleted && <span className="course-complete-pill">✓ Completed</span>}
      </div>

      <div className="course-body">
        <div className="course-card-meta">
          <span className="course-level-tag">{courseLevel}</span>
          <span className="course-lesson-tag">{lessonCount} lessons</span>
        </div>

        <h3>{title}</h3>
        <p>
          by <b>{author}</b>
        </p>

        {branding && <TechLogoStack logos={branding.stack} max={5} />}

        {isStarted && (
          <div className="course-card-progress" aria-label={`${percent}% completed`}>
            <div className="course-card-progress-head">
              <span>{progressStats.completedCount}/{lessonCount} lessons</span>
              <strong>{percent}%</strong>
            </div>
            <div className="course-card-progress-bar">
              <span style={{ width: `${percent}%` }} />
            </div>
          </div>
        )}

        <a
          className="course-link course-link-primary cool-btn"
          href={`/courses/${resolvedSlug}/lessons`}
          onPointerDown={triggerButtonRipple}
          style={branding ? { '--course-accent': branding.colors[0], '--course-accent-2': branding.colors[1] } : undefined}
        >
          <span className="course-link-label">
            {isCompleted ? 'Review lessons' : isStarted ? 'Continue learning' : 'View course'}
          </span>
          <span className="course-link-icon" aria-hidden="true">→</span>
        </a>
      </div>
    </article>
  )
}
