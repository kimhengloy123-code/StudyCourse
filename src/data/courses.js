import { getCourseSlug } from './courseStorage'
import courseCurriculum from './courseCurriculum.json'
import dataScienceImage from './course-images/data-science.svg'
import dataAnalysisImage from './course-images/data-analysis.svg'
import dataEngineeringImage from './course-images/data-engineering.svg'
import cppImage from './course-images/c-cpp.svg'
import pythonImage from './course-images/python.svg'
import javaImage from './course-images/java.svg'
import webDevelopmentImage from './course-images/web-development.svg'
import javascriptImage from './course-images/javascript.svg'
import cybersecurityImage from './course-images/cybersecurity.svg'
import mysqlImage from './course-images/mysql.svg'
import gitGithubImage from './course-images/git-github.svg'

const courseImages = {
  'data-science': dataScienceImage,
  'data-analysis': dataAnalysisImage,
  'java-programming': javaImage,
  'data-engineering': dataEngineeringImage,
  'cc-programming': cppImage,
  'python-programming': pythonImage,
  'htmlcss-programming': webDevelopmentImage,
  'javascript-programming': javascriptImage,
  'cybersecurity-fundamentals': cybersecurityImage,
  'mysql-database': mysqlImage,
  'git-github': gitGithubImage,
}

export const courseCategories = {
  'data-science': 'Data & AI',
  'data-analysis': 'Data & AI',
  'data-engineering': 'Data & AI',
  'mysql-database': 'Data & AI',
  'mysql-database-mastery': 'Data & AI',
  'python-programming': 'Programming',
  'java-programming': 'Programming',
  'cc-programming': 'Programming',
  'c-c-programming': 'Programming',
  'htmlcss-programming': 'Web & Security',
  'html-css-programming': 'Web & Security',
  'javascript-programming': 'Web & Security',
  'cybersecurity-fundamentals': 'Web & Security',
  'git-github': 'Programming',
}

export function inferCourseCategory(course) {
  if (course?.category) return course.category
  const slug = course?.slug || getCourseSlug(course?.title || '')
  if (courseCategories[slug]) return courseCategories[slug]
  const text = `${course?.title || ''} ${course?.overview || ''}`.toLowerCase()
  if (/(data|sql|mysql|database|analytics|machine|ai)/.test(text)) return 'Data & AI'
  if (/(html|css|web|javascript|react|security|cyber)/.test(text)) return 'Web & Security'
  return 'Programming'
}

export const courses = Object.entries(courseCurriculum).map(([slug, entry], index) => {
  const resolvedSlug = getCourseSlug(entry.title) || slug
  return {
    id: `default-${index + 1}`,
    slug: resolvedSlug,
    title: entry.title,
    level: entry.level ?? 'Beginner',
    category: courseCategories[slug] ?? courseCategories[resolvedSlug] ?? 'Programming',
    overview: entry.overview ?? '',
    image: courseImages[slug],
    author: 'Norn Kimheng',
    lessons: entry.lessons.map((lesson) => lesson.title),
    lessonDetails: entry.lessons,
  }
})
