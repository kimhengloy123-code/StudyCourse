import { jsonResponse, readStore, verifyAdminRequest } from '../../_lib/store.js'

export async function GET(request) {
  const admin = verifyAdminRequest(request)
  if (!admin) {
    return jsonResponse({ error: 'Sign in with an administrator account.' }, 401)
  }

  const store = readStore()
  return jsonResponse(store.registrations)
}
