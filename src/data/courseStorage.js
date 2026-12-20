import { apiRequest } from './api'

export const COURSE_STORAGE_KEY = 'studycourse-added-courses'

export function getCourseSlug(title) {
  return title.toLowerCase().trim().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') || 'course'
}

export function getSavedCourses() {
  try {
    const storedCourses = window.localStorage.getItem(COURSE_STORAGE_KEY)
    if (!storedCourses) return []

    const parsedCourses = JSON.parse(storedCourses)
    if (!Array.isArray(parsedCourses)) {
      throw new Error('Saved courses must be an array.')
    }

    return parsedCourses.filter(
      (course) =>
        course &&
        typeof course.title === 'string' &&
        typeof course.author === 'string' &&
        Array.isArray(course.lessons),
    )
  } catch (error) {
    console.error('Unable to load saved courses.', error)
    return []
  }
}

async function createCourseRecord(course) {
  return apiRequest('/api/courses', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(course),
  })
}

let coursesPromise

export function getCourses() {
  if (!coursesPromise) {
    coursesPromise = loadCourses().catch((error) => {
      coursesPromise = undefined
      throw error
    })
  }
  return coursesPromise
}

async function loadCourses() {
  const courses = await apiRequest('/api/courses')
  if (!Array.isArray(courses)) {
    throw new Error('The course API returned an invalid course list.')
  }

  const legacyCourses = getSavedCourses()
  const session = await apiRequest('/api/admin/session')
  if (!session.admin) {
    const databaseSlugs = new Set(courses.map((course) => course.slug))
    return [
      ...courses,
      ...legacyCourses
        .filter((course) => !databaseSlugs.has(course.slug ?? getCourseSlug(course.title)))
        .map((course, index) => ({
          ...course,
          id: course.id ?? `browser-${index + 1}`,
          slug: course.slug ?? getCourseSlug(course.title),
        })),
    ]
  }

  for (const legacyCourse of legacyCourses) {
    const slug = legacyCourse.slug ?? getCourseSlug(legacyCourse.title)
    if (courses.some((course) => course.slug === slug)) continue
    const migratedCourse = await createCourseRecord(legacyCourse)
    courses.push(migratedCourse)
  }

  if (legacyCourses.length) {
    try {
      window.localStorage.removeItem(COURSE_STORAGE_KEY)
    } catch (error) {
      console.error('Unable to clear migrated browser courses.', error)
    }
  }
  return courses
}

export async function createCourse(course) {
  const savedCourse = await createCourseRecord(course)
  coursesPromise = undefined
  return savedCourse
}
