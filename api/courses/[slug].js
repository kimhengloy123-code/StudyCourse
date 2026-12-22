import {
  jsonResponse,
  parseCourseBody,
  readStore,
  verifyAdminRequest,
  writeStore,
} from '../_lib/store.js'

function getSlugFromRequest(request) {
  const url = new URL(request.url)
  const parts = url.pathname.split('/').filter(Boolean)
  return decodeURIComponent(parts[parts.length - 1] || '')
}

async function handleUpdate(request) {
  const admin = verifyAdminRequest(request)
  if (!admin) {
    return jsonResponse({ error: 'Sign in with an administrator account.' }, 401)
  }

  const slug = getSlugFromRequest(request)
  const store = readStore()
  const index = store.courses.findIndex((course) => course.slug === slug)
  if (index === -1) {
    return jsonResponse({ error: 'Course not found.' }, 404)
  }

  const data = await parseCourseBody(request)
  if (!data.title || !data.author) {
    return jsonResponse({ error: 'Course title and instructor are required.' }, 422)
  }

  const existing = store.courses[index]
  const detailsByTitle = new Map((existing.lessonDetails || []).map((d) => [d.title, d]))
  const lessons = data.lessons.length ? data.lessons : existing.lessons

  const updated = {
    ...existing,
    title: data.title,
    author: data.author,
    lessons,
    lessonDetails: lessons.map((title) => detailsByTitle.get(title) || { title }),
  }

  store.courses[index] = updated
  writeStore(store)
  return jsonResponse(updated)
}

export async function PUT(request) {
  return handleUpdate(request)
}

export async function POST(request) {
  return handleUpdate(request)
}

export async function DELETE(request) {
  const admin = verifyAdminRequest(request)
  if (!admin) {
    return jsonResponse({ error: 'Sign in with an administrator account.' }, 401)
  }

  const slug = getSlugFromRequest(request)
  const store = readStore()
  const index = store.courses.findIndex((course) => course.slug === slug)
  if (index === -1) {
    return jsonResponse({ error: 'Course not found.' }, 404)
  }

  store.courses.splice(index, 1)
  writeStore(store)
  return jsonResponse({ deleted: slug })
}
