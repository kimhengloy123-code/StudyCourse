import { attemptAdminLogin, jsonResponse } from '../_lib/store.js'

export async function POST(request) {
  const body = await request.json().catch(() => ({}))
  const email = String(body.email || '').trim()
  const password = String(body.password || '')

  if (!email || !password) {
    return jsonResponse({ error: 'Email and password are required.' }, 422)
  }

  const session = attemptAdminLogin(email, password)
  if (!session) {
    return jsonResponse({ error: 'Invalid admin email or password.' }, 401)
  }

  return jsonResponse(session)
}
