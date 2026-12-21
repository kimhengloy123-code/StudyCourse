const steps = [
  {
    number: '01',
    tag: 'Pick a track',
    title: 'Choose a career-ready skill',
    text: 'Start with Python, MySQL, Data Science, Web Development, or Cybersecurity — structured cleanly from Lesson 01.',
  },
  {
    number: '02',
    tag: 'Hands-on practice',
    title: 'Learn with real code & data',
    text: 'Every lesson pairs visual diagrams with copyable code examples, sample tables, and guided practice challenges.',
  },
  {
    number: '03',
    tag: 'Track mastery',
    title: 'Watch your progress grow',
    text: 'Check off lessons as you finish, bookmark favorite tracks, and pick up right where you left off in your Student Hub.',
  },
]

export function LearningRoadmap() {
  return (
    <section className="home-roadmap" aria-labelledby="roadmap-heading">
      <div className="section-heading">
        <div>
          <span className="section-kicker">How it works</span>
          <h2 id="roadmap-heading">From first click to real skills</h2>
        </div>
        <p>A focused three-step learning loop designed to keep you moving without overwhelm.</p>
      </div>

      <div className="roadmap-grid">
        {steps.map((step) => (
          <article className="roadmap-card" key={step.number}>
            <div className="roadmap-top">
              <span className="roadmap-num">{step.number}</span>
              <span className="roadmap-tag">{step.tag}</span>
            </div>
            <h3>{step.title}</h3>
            <p>{step.text}</p>
          </article>
        ))}
      </div>
    </section>
  )
}

export function HomeCtaBanner({ courseCount = 10 }) {
  return (
    <section className="home-cta-wrap" aria-label="Get started with StudyCourse">
      <div className="home-cta-banner">
        <div className="home-cta-copy">
          <span className="home-cta-badge">✦ 100% Free · Self-Paced</span>
          <h2>Ready to start building your next skill?</h2>
          <p>
            Jump into any of our {courseCount} structured tracks with interactive lessons, real code examples, and saved progress.
          </p>
        </div>
        <div className="home-cta-actions">
          <a className="home-cta-primary" href="/register">
            Register free <span aria-hidden="true">→</span>
          </a>
          <a className="home-cta-secondary" href="/students">
            Open Student Hub
          </a>
        </div>
      </div>
    </section>
  )
}
