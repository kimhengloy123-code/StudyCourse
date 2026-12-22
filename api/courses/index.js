import {
  getCourseSlug,
  jsonResponse,
  parseCourseBody,
  readStore,
  verifyAdminRequest,
  writeStore,
} from '../_lib/store.js'

export async function GET() {
  const store = readStore()
  return jsonResponse(store.courses)
}

export async function POST(request) {
  const admin = verifyAdminRequest(request)
  if (!admin) {
    return jsonResponse({ error: 'Sign in with an administrator account.' }, 401)
  }

  const data = await parseCourseBody(request)
  if (!data.title || !data.author) {
    return jsonResponse({ error: 'Course title and instructor are required.' }, 422)
  }

  const store = readStore()
  const baseSlug = getCourseSlug(data.title)
  let slug = baseSlug
  let suffix = 2
  while (store.courses.some((course) => course.slug === slug)) {
    slug = `${baseSlug}-${suffix}`
    suffix += 1
  }

  const lessons = data.lessons.length ? data.lessons : ['Getting started']
  const course = {
    id: store.nextCourseId++,
    slug,
    title: data.title,
    author: data.author,
    level: 'Beginner',
    overview: `Practical lessons for ${data.title}.`,
    lessons,
    lessonDetails: lessons.map((title) => ({ title })),
  }

  store.courses.push(course)
  writeStore(store)
  return jsonResponse(course, 201)
}
