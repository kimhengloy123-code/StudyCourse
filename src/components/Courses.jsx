import CourseCatalog from './CourseCatalog'

export default function Courses({ courses, loading, error, onRetry }) {
  return (
    <section id="course">
      <div className="section-heading course-heading">
        <div>
          <span className="section-kicker">Popular courses</span>
          <h2>Start learning today</h2>
        </div>
        <a className="add-course-toggle" href="/admin">
          Admin dashboard <span aria-hidden="true">→</span>
        </a>
      </div>
      {error && (
        <p className="course-form-message" role="alert">
          The course service is unavailable. Showing the available course list instead. {error}{' '}
          <button className="text-link" type="button" onClick={onRetry}>Retry</button>
        </p>
      )}
      {loading && <p className="course-form-message" role="status">Loading courses from the database...</p>}
      <CourseCatalog courses={courses} />
    </section>
  )
}
