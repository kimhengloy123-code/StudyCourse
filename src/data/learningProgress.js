import { useCallback, useEffect, useState } from 'react'

const PROGRESS_STORAGE_KEY = 'studycourse-learning-progress-v1'
const PROGRESS_EVENT = 'studycourse:progress-change'

const emptyProgress = {
  completed: {},
  bookmarks: [],
  practiceDone: {},
  lastVisited: null,
}

export function readLearningProgress() {
  try {
    const raw = window.localStorage.getItem(PROGRESS_STORAGE_KEY)
    if (!raw) return emptyProgress
    const parsed = JSON.parse(raw)
    return {
      completed: parsed?.completed && typeof parsed.completed === 'object' ? parsed.completed : {},
      bookmarks: Array.isArray(parsed?.bookmarks) ? parsed.bookmarks : [],
      practiceDone: parsed?.practiceDone && typeof parsed.practiceDone === 'object' ? parsed.practiceDone : {},
      lastVisited: parsed?.lastVisited && typeof parsed.lastVisited === 'object' ? parsed.lastVisited : null,
    }
  } catch (error) {
    console.error('Unable to read learning progress.', error)
    return emptyProgress
  }
}

function writeLearningProgress(next) {
  try {
    window.localStorage.setItem(PROGRESS_STORAGE_KEY, JSON.stringify(next))
    window.dispatchEvent(new CustomEvent(PROGRESS_EVENT, { detail: next }))
  } catch (error) {
    console.error('Unable to save learning progress.', error)
  }
}

export function toggleLessonCompleted(courseSlug, lessonIndex) {
  const current = readLearningProgress()
  const existing = Array.isArray(current.completed[courseSlug]) ? current.completed[courseSlug] : []
  const isCompleted = existing.includes(lessonIndex)
  const updatedList = isCompleted
    ? existing.filter((item) => item !== lessonIndex)
    : [...existing, lessonIndex].sort((a, b) => a - b)

  const next = {
    ...current,
    completed: {
      ...current.completed,
      [courseSlug]: updatedList,
    },
    lastVisited: {
      slug: courseSlug,
      lessonIndex,
      updatedAt: Date.now(),
    },
  }
  writeLearningProgress(next)
  return next
}

export function togglePracticeCompleted(courseSlug, lessonIndex) {
  const current = readLearningProgress()
  const existing = Array.isArray(current.practiceDone[courseSlug]) ? current.practiceDone[courseSlug] : []
  const isDone = existing.includes(lessonIndex)
  const updatedList = isDone
    ? existing.filter((item) => item !== lessonIndex)
    : [...existing, lessonIndex].sort((a, b) => a - b)

  const next = {
    ...current,
    practiceDone: {
      ...current.practiceDone,
      [courseSlug]: updatedList,
    },
  }
  writeLearningProgress(next)
  return next
}

export function toggleCourseBookmark(courseSlug) {
  const current = readLearningProgress()
  const exists = current.bookmarks.includes(courseSlug)
  const next = {
    ...current,
    bookmarks: exists
      ? current.bookmarks.filter((slug) => slug !== courseSlug)
      : [...current.bookmarks, courseSlug],
  }
  writeLearningProgress(next)
  return next
}

export function recordCourseVisit(courseSlug, lessonIndex = 0) {
  const current = readLearningProgress()
  const next = {
    ...current,
    lastVisited: {
      slug: courseSlug,
      lessonIndex,
      updatedAt: Date.now(),
    },
  }
  writeLearningProgress(next)
  return next
}

export function getCourseProgressStats(progress, courseSlug, totalLessons) {
  const completedIndices = Array.isArray(progress?.completed?.[courseSlug])
    ? progress.completed[courseSlug].filter((idx) => idx >= 0 && idx < totalLessons)
    : []
  const count = completedIndices.length
  const percent = totalLessons > 0 ? Math.round((count / totalLessons) * 100) : 0
  return {
    completedIndices,
    completedCount: count,
    totalLessons,
    percent,
    isCompleted: totalLessons > 0 && count >= totalLessons,
    isStarted: count > 0,
  }
}

export function useLearningProgress() {
  const [progress, setProgress] = useState(() => readLearningProgress())

  useEffect(() => {
    const handleSync = () => setProgress(readLearningProgress())
    window.addEventListener(PROGRESS_EVENT, handleSync)
    window.addEventListener('storage', handleSync)
    return () => {
      window.removeEventListener(PROGRESS_EVENT, handleSync)
      window.removeEventListener('storage', handleSync)
    }
  }, [])

  const onToggleLesson = useCallback((courseSlug, lessonIndex) => {
    setProgress(toggleLessonCompleted(courseSlug, lessonIndex))
  }, [])

  const onToggleBookmark = useCallback((courseSlug) => {
    setProgress(toggleCourseBookmark(courseSlug))
  }, [])

  const onTogglePractice = useCallback((courseSlug, lessonIndex) => {
    setProgress(togglePracticeCompleted(courseSlug, lessonIndex))
  }, [])

  const onRecordVisit = useCallback((courseSlug, lessonIndex = 0) => {
    setProgress(recordCourseVisit(courseSlug, lessonIndex))
  }, [])

  return {
    progress,
    toggleLesson: onToggleLesson,
    toggleBookmark: onToggleBookmark,
    togglePractice: onTogglePractice,
    recordVisit: onRecordVisit,
  }
}
