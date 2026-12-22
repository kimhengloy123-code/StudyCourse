import { jsonResponse } from '../_lib/store.js'

export async function POST() {
  return jsonResponse({ admin: null })
}
