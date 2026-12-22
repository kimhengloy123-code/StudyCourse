import { escapeCsvField, jsonResponse, readStore, verifyAdminRequest } from '../../_lib/store.js'

export async function GET(request) {
  const admin = verifyAdminRequest(request)
  if (!admin) {
    return jsonResponse({ error: 'Sign in with an administrator account.' }, 401)
  }

  const store = readStore()
  const rows = [
    ['id', 'student_name', 'email', 'course_slug', 'course_title', 'registered_at'],
    ...store.registrations.map((r) => [
      r.id,
      r.name,
      r.email,
      r.course?.slug || '',
      r.course?.title || '',
      r.registeredAt || '',
    ]),
  ]

  const csv = rows.map((row) => row.map(escapeCsvField).join(',')).join('\n') + '\n'

  return new Response(csv, {
    status: 200,
    headers: {
      'Content-Type': 'text/csv; charset=utf-8',
      'Content-Disposition': 'attachment; filename="student_registrations.csv"',
      'Cache-Control': 'no-store',
    },
  })
}
