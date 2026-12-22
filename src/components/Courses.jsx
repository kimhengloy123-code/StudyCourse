import CourseCatalog from './CourseCatalog'

export default function Courses({ courses, loading, error, onRetry }) {
  return (
    <section id="course">
      <div className="section-heading course-heading">
        <div>
          <span className="section-kicker">Popular courses</span>
          <h2>Start learning today</h2>
        </div>
        <a className="add-course-toggle" href="/courses">
          View all courses <span aria-hidden="true">→</span>
        </a>
      </div>
      {loading && courses.length === 0 && (
        <p className="course-form-message" role="status">Loading courses...</p>
      )}
      {error && courses.length === 0 && (
        <p className="course-form-message" role="alert">
          Unable to load courses. {error}{' '}
          <button className="text-link" type="button" onClick={onRetry}>Retry</button>
        </p>
      )}
      <CourseCatalog courses={courses} />
    </section>
  )
}
