import { jsonResponse, verifyAdminRequest } from '../_lib/store.js'

export async function GET(request) {
  const admin = verifyAdminRequest(request)
  return jsonResponse({ admin })
}
