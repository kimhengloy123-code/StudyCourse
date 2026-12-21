import { useCallback, useEffect, useState } from 'react'
import Navbar from './components/Navbar'
import Hero from './components/Hero'
import TechMarquee from './components/TechMarquee'
import Features from './components/Features'
import Courses from './components/Courses'
import Blog from './components/Blog'
import Footer from './components/Footer'
import { HomeCtaBanner, LearningRoadmap } from './components/HomeShowcase'
import CourseLessons from './components/CourseLessons'
import AdminPage from './components/AdminPage'
import LoginPage from './pages/LoginPage'
import RejisterPage from './pages/RejisterPage'
import StudentsPage from './pages/StudentsPage'
import { courses as defaultCourses } from './data/courses'
import { getCourses, getSavedCourses } from './data/courseStorage'

function HomeApp() {
  const [courses, setCourses] = useState(() => {
    const savedCourses = getSavedCourses().map((course, index) => ({
      ...course,
      id: course.id ?? `browser-${index + 1}`,
    }))
    const savedSlugs = new Set(savedCourses.map((course) => course.slug))
    return [...defaultCourses.filter((course) => !savedSlugs.has(course.slug)), ...savedCourses]
  })
  const [coursesLoading, setCoursesLoading] = useState(true)
  const [coursesError, setCoursesError] = useState('')
  const lessonPath = window.location.pathname.match(/^\/courses\/([^/]+)\/lessons\/?$/)

  const loadCourses = useCallback(() => {
    setCoursesLoading(true)
    setCoursesError('')
    getCourses()
      .then(setCourses)
      .catch((error) => {
        console.error('Unable to load courses.', error)
        setCoursesError(error.message)
      })
      .finally(() => setCoursesLoading(false))
  }, [])

  useEffect(() => {
    loadCourses()
  }, [loadCourses])

  if (lessonPath) {
    const course = courses.find((item) => item.slug === lessonPath[1])
    return (
      <CourseLessons
        course={course}
        loading={coursesLoading}
        error={coursesError}
        onRetry={loadCourses}
      />
    )
  }

  return (
    <>
      <Hero courses={courses} />
      <TechMarquee />
      <Features />
      <Courses
        courses={courses}
        loading={coursesLoading}
        error={coursesError}
        onRetry={loadCourses}
      />
      <LearningRoadmap />
      <Blog />
      <HomeCtaBanner courseCount={courses.length} />
      <Footer />
    </>
  )
}

export default function App() {
  const path = window.location.pathname
  let page
  if (path === '/login' || path === '/student/login') page = <LoginPage />
  else if (path === '/register') page = <RejisterPage />
  else if (path === '/courses') page = <StudentsPage variant="courses" />
  else if (path === '/students') page = <StudentsPage />
  if (path === '/admin' || path === '/admin/register' || path === '/admin/login') {
    page = <AdminPage />
  }
  if (!page) page = <HomeApp />
  return (
    <>
      <Navbar />
      {page}
    </>
  )
}
