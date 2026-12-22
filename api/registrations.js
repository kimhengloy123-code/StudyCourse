import { jsonResponse, readStore, writeStore } from './_lib/store.js'

export async function POST(request) {
  const body = await request.json().catch(() => ({}))
  const name = String(body.name || '').trim()
  const email = String(body.email || '').trim().toLowerCase()
  const courseSlug = String(body.courseSlug || '').trim()

  if (!name || name.length > 80) {
    return jsonResponse({ error: 'Please enter your name (1–80 characters).' }, 422)
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
    return jsonResponse({ error: 'Please enter a valid email address.' }, 422)
  }
  if (!courseSlug) {
    return jsonResponse({ error: 'Please choose a course to register.' }, 422)
  }

  const store = readStore()
  const course = store.courses.find((item) => item.slug === courseSlug)
  if (!course) {
    return jsonResponse({ error: 'That course is no longer available. Choose another course.' }, 404)
  }

  const duplicate = store.registrations.some(
    (item) => item.email === email && item.course.slug === course.slug,
  )
  if (duplicate) {
    return jsonResponse({ error: 'This email is already registered for that course.' }, 409)
  }

  const record = {
    id: store.nextRegistrationId++,
    name,
    email,
    course: {
      slug: course.slug,
      title: course.title,
    },
    registeredAt: new Date().toISOString(),
  }

  store.registrations.unshift(record)
  writeStore(store)

  return jsonResponse(
    {
      ...record,
      emailSent: false,
      emailMessage: 'Registration saved! You can view your course lessons right away.',
    },
    201,
  )
}
