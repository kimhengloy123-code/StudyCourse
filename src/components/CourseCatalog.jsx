import { useMemo, useState } from 'react'
import CourseCard from './CourseCard'
import { inferCourseCategory } from '../data/courses'
import { getCourseSlug } from '../data/courseStorage'
import { getCourseProgressStats, useLearningProgress } from '../data/learningProgress'
import { triggerButtonRipple } from '../utils/buttonRipple'

const FILTER_TABS = [
  { id: 'all', label: 'All courses' },
  { id: 'Data & AI', label: 'Data & SQL' },
  { id: 'Programming', label: 'Programming' },
  { id: 'Web & Security', label: 'Web & Security' },
  { id: 'in-progress', label: 'In progress' },
  { id: 'saved', label: 'Saved' },
]

export default function CourseCatalog({ courses, layout = 'home' }) {
  const [query, setQuery] = useState('')
  const [activeFilter, setActiveFilter] = useState('all')
  const [sortBy, setSortBy] = useState('featured')
  const { progress, toggleBookmark } = useLearningProgress()

  const normalizedQuery = query.trim().toLowerCase()

  const tabCounts = useMemo(() => {
    const counts = {
      all: courses.length,
      'Data & AI': 0,
      Programming: 0,
      'Web & Security': 0,
      'in-progress': 0,
      saved: 0,
    }

    for (const course of courses) {
      const slug = course.slug ?? getCourseSlug(course.title)
      const category = inferCourseCategory(course)
      if (counts[category] !== undefined) counts[category] += 1
      const stats = getCourseProgressStats(progress, slug, course.lessons?.length || 0)
      if (stats.isStarted) counts['in-progress'] += 1
      if (progress.bookmarks.includes(slug)) counts.saved += 1
    }

    return counts
  }, [courses, progress])

  const filteredCourses = useMemo(() => {
    const list = courses.filter((course) => {
      const slug = course.slug ?? getCourseSlug(course.title)
      const category = inferCourseCategory(course)
      const matchesQuery = !normalizedQuery
        || `${course.title} ${course.author} ${category} ${course.level ?? ''}`
          .toLowerCase()
          .includes(normalizedQuery)

      if (!matchesQuery) return false
      if (activeFilter === 'all') return true
      if (activeFilter === 'saved') return progress.bookmarks.includes(slug)
      if (activeFilter === 'in-progress') {
        return getCourseProgressStats(progress, slug, course.lessons?.length || 0).isStarted
      }
      return category === activeFilter
    })

    if (sortBy === 'az') {
      return [...list].sort((a, b) => a.title.localeCompare(b.title))
    }
    if (sortBy === 'lessons') {
      return [...list].sort((a, b) => (b.lessons?.length || 0) - (a.lessons?.length || 0))
    }
    if (sortBy === 'progress') {
      return [...list].sort((a, b) => {
        const slugA = a.slug ?? getCourseSlug(a.title)
        const slugB = b.slug ?? getCourseSlug(b.title)
        const pctA = getCourseProgressStats(progress, slugA, a.lessons?.length || 0).percent
        const pctB = getCourseProgressStats(progress, slugB, b.lessons?.length || 0).percent
        return pctB - pctA
      })
    }
    return list
  }, [courses, normalizedQuery, activeFilter, sortBy, progress])

  return (
    <>
      <div className="course-filter-bar" role="tablist" aria-label="Filter courses by category">
        {FILTER_TABS.map((tab) => {
          const count = tabCounts[tab.id] ?? 0
          const isSelected = activeFilter === tab.id
          return (
            <button
              key={tab.id}
              type="button"
              role="tab"
              aria-selected={isSelected}
              className={`course-filter-pill cool-btn${isSelected ? ' is-active' : ''}`}
              onPointerDown={triggerButtonRipple}
              onClick={() => setActiveFilter(tab.id)}
            >
              <span>{tab.label}</span>
              <small>{count}</small>
            </button>
          )
        })}
      </div>

      <div className="course-catalog-toolbar">
        <label className="course-search">
          <span className="visually-hidden">Search courses by name, topic, or instructor</span>
          <span className="course-search-icon" aria-hidden="true">⌕</span>
          <input
            type="search"
            value={query}
            onChange={(event) => setQuery(event.target.value)}
            placeholder="Search courses, topics (SQL, Python...), or instructors"
          />
          {query && (
            <button
              className="course-search-clear"
              type="button"
              onClick={() => setQuery('')}
              aria-label="Clear search"
            >
              ×
            </button>
          )}
        </label>

        <div className="course-toolbar-right">
          <label className="course-sort-select">
            <span className="visually-hidden">Sort courses</span>
            <select value={sortBy} onChange={(event) => setSortBy(event.target.value)}>
              <option value="featured">Sort: Featured</option>
              <option value="lessons">Sort: Most lessons</option>
              <option value="progress">Sort: My progress</option>
              <option value="az">Sort: Title (A–Z)</option>
            </select>
          </label>
          <p className="course-catalog-count" aria-live="polite">
            {normalizedQuery || activeFilter !== 'all'
              ? `${filteredCourses.length} of ${courses.length} courses`
              : `${courses.length} ${courses.length === 1 ? 'course' : 'courses'} available`}
          </p>
        </div>
      </div>

      {filteredCourses.length > 0 ? (
        <div
          id={layout === 'home' ? 'product' : undefined}
          className={layout === 'students' ? 'student-course-grid' : undefined}
        >
          {filteredCourses.map((course, index) => {
            const slug = course.slug ?? getCourseSlug(course.title)
            return (
              <CourseCard
                key={course.id ?? slug}
                {...course}
                slug={slug}
                index={index}
                progressStats={getCourseProgressStats(progress, slug, course.lessons?.length || 0)}
                isBookmarked={progress.bookmarks.includes(slug)}
                onToggleBookmark={() => toggleBookmark(slug)}
              />
            )
          })}
        </div>
      ) : (
        <div className="course-catalog-empty" role="status">
          <p>
            {activeFilter === 'saved'
              ? 'You have no saved courses yet. Click the bookmark icon on any course card to save it here.'
              : activeFilter === 'in-progress'
                ? 'You haven’t marked any lessons complete yet. Open a course and check off Lesson 1 to track your progress!'
                : normalizedQuery
                  ? `No courses match “${query.trim()}”.`
                  : 'No courses match the selected filter.'}
          </p>
          {(normalizedQuery || activeFilter !== 'all') && (
            <button
              className="course-reset-filters"
              type="button"
              onClick={() => {
                setQuery('')
                setActiveFilter('all')
              }}
            >
              Reset filters
            </button>
          )}
        </div>
      )}
    </>
  )
}
