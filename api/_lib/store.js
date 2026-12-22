import crypto from 'node:crypto'
import fs from 'node:fs'
import { createRequire } from 'node:module'

const require = createRequire(import.meta.url)
const courseCurriculum = require('../../src/data/courseCurriculum.json')
const STORE_PATH = '/tmp/studycourse-vercel-store.json'
const TOKEN_PREFIX = 'vercel.'

let cachedBuiltInCourses = null

export function getCourseSlug(title) {
  return String(title || '')
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '') || 'course'
}

function loadBuiltInCourses() {
  if (cachedBuiltInCourses) return cachedBuiltInCourses
  cachedBuiltInCourses = Object.entries(courseCurriculum).map(([slug, entry], index) => ({
    id: index + 1,
    slug: getCourseSlug(entry.title) || slug,
    title: entry.title,
    author: 'Norn Kimheng',
    level: entry.level ?? 'Beginner',
    overview: entry.overview ?? '',
    lessons: (entry.lessons || []).map((l) => l.title),
    lessonDetails: entry.lessons || [],
  }))
  return cachedBuiltInCourses
}

export function readStore() {
  try {
    if (fs.existsSync(STORE_PATH)) {
      const parsed = JSON.parse(fs.readFileSync(STORE_PATH, 'utf8'))
      if (parsed && Array.isArray(parsed.courses) && Array.isArray(parsed.registrations)) {
        return parsed
      }
    }
  } catch {
    // Fall through to seed fresh store
  }

  const initial = {
    nextCourseId: 100,
    nextRegistrationId: 1,
    courses: loadBuiltInCourses().map((course) => ({ ...course })),
    registrations: [],
  }
  writeStore(initial)
  return initial
}

export function writeStore(store) {
  try {
    fs.writeFileSync(STORE_PATH, JSON.stringify(store, null, 2), 'utf8')
  } catch (error) {
    console.error('Unable to write /tmp store:', error)
  }
}

export function jsonResponse(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Cache-Control': 'no-store',
      ...extraHeaders,
    },
  })
}

function getSigningSecret() {
  return (
    process.env.ADMIN_SECRET ||
    process.env.APP_KEY ||
    process.env.ADMIN_PASSWORD ||
    'studycourse-vercel-signing-key'
  )
}

function signPayload(payloadB64) {
  return crypto
    .createHmac('sha256', getSigningSecret())
    .update(payloadB64)
    .digest('base64url')
}

export function attemptAdminLogin(email, password) {
  const configuredEmail = String(process.env.ADMIN_EMAIL || 'kimhengloy123@gmail.com').trim()
  const configuredPassword = String(process.env.ADMIN_PASSWORD || 'Admin@Study2026')

  if (!configuredEmail || !configuredPassword) return null
  if (String(email || '').trim().toLowerCase() !== configuredEmail.toLowerCase()) return null

  const providedBuf = Buffer.from(String(password || ''), 'utf8')
  const expectedBuf = Buffer.from(configuredPassword, 'utf8')
  if (providedBuf.length !== expectedBuf.length || !crypto.timingSafeEqual(providedBuf, expectedBuf)) {
    return null
  }

  const admin = { id: 'vercel-admin', username: configuredEmail }
  const payload = JSON.stringify({
    sub: admin.id,
    email: admin.username,
    exp: Math.floor(Date.now() / 1000) + 60 * 60 * 24 * 7,
  })
  const payloadB64 = Buffer.from(payload, 'utf8').toString('base64url')
  const token = `${TOKEN_PREFIX}${payloadB64}.${signPayload(payloadB64)}`

  return { token, admin }
}

export function verifyAdminRequest(request) {
  const authHeader = request.headers.get('authorization') || ''
  const match = authHeader.match(/^Bearer\s+(.+)$/i)
  if (!match) return null

  const token = match[1].trim()
  if (!token.startsWith(TOKEN_PREFIX)) return null

  const raw = token.slice(TOKEN_PREFIX.length)
  const dotIndex = raw.indexOf('.')
  if (dotIndex < 1) return null

  const payloadB64 = raw.slice(0, dotIndex)
  const signature = raw.slice(dotIndex + 1)
  const expected = signPayload(payloadB64)

  const sigBuf = Buffer.from(signature, 'utf8')
  const expBuf = Buffer.from(expected, 'utf8')
  if (sigBuf.length !== expBuf.length || !crypto.timingSafeEqual(sigBuf, expBuf)) {
    return null
  }

  try {
    const decoded = JSON.parse(Buffer.from(payloadB64, 'base64url').toString('utf8'))
    if (!decoded || typeof decoded.exp !== 'number' || decoded.exp < Math.floor(Date.now() / 1000)) {
      return null
    }
    const configuredEmail = String(process.env.ADMIN_EMAIL || 'kimhengloy123@gmail.com').trim()
    if (String(decoded.email || '').toLowerCase() !== configuredEmail.toLowerCase()) {
      return null
    }
    return {
      id: decoded.sub || 'vercel-admin',
      username: decoded.email,
    }
  } catch {
    return null
  }
}

export async function parseCourseBody(request) {
  const contentType = request.headers.get('content-type') || ''
  if (contentType.includes('multipart/form-data')) {
    const formData = await request.formData()
    const title = String(formData.get('title') || '').trim()
    const author = String(formData.get('author') || '').trim()
    const lessons = []
    for (const [key, value] of formData.entries()) {
      const m = key.match(/^lessons\[(\d+)\]$/)
      if (m && typeof value === 'string' && value.trim()) {
        lessons[Number(m[1])] = value.trim()
      }
    }
    return {
      title,
      author,
      lessons: lessons.filter(Boolean),
    }
  }

  const body = await request.json().catch(() => ({}))
  return {
    title: String(body.title || '').trim(),
    author: String(body.author || '').trim(),
    lessons: Array.isArray(body.lessons)
      ? body.lessons.map((item) => String(item || '').trim()).filter(Boolean)
      : [],
    lessonDetails: Array.isArray(body.lessonDetails) ? body.lessonDetails : [],
  }
}

export function escapeCsvField(value) {
  const str = String(value ?? '')
  if (/[",\r\n]/.test(str)) {
    return `"${str.replace(/"/g, '""')}"`
  }
  return str
}
