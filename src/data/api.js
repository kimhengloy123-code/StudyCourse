import { auth } from '../firebase/firebaseConfig'

const ADMIN_TOKEN_KEY = 'studycourse-admin-token'

export function getAdminToken() {
  try {
    return window.localStorage.getItem(ADMIN_TOKEN_KEY) || ''
  } catch {
    return ''
  }
}

export function setAdminToken(token) {
  try {
    if (token) window.localStorage.setItem(ADMIN_TOKEN_KEY, token)
    else window.localStorage.removeItem(ADMIN_TOKEN_KEY)
  } catch (error) {
    console.error('Unable to save admin session token.', error)
  }
}

export function clearAdminToken() {
  setAdminToken('')
}

export async function apiRequest(path, options = {}) {
  const localToken = getAdminToken()
  const token = localToken || (await auth.currentUser?.getIdToken())
  const isFormData = options.body instanceof FormData
  const headers = {
    ...(options.body && !isFormData ? { 'Content-Type': 'application/json' } : {}),
    ...options.headers,
  }
  if (token) headers.Authorization = `Bearer ${token}`

  const response = await fetch(path, { ...options, headers })
  const payload = await response.json().catch(() => ({}))
  if (!response.ok) {
    throw new Error(payload.error || payload.message || 'Request failed.')
  }
  return payload
}
