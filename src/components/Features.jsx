import { features } from '../data/features'

function FeatureIcon({ name }) {
  if (name === 'globe.png') {
    return (
      <>
        <circle cx="12" cy="12" r="9" />
        <path d="M3 12h18M12 3a15 15 0 0 1 0 18M12 3a15 15 0 0 0 0 18" />
      </>
    )
  }

  if (name === 'graduation-cap.png') {
    return (
      <>
        <path d="m2 10 10-5 10 5-10 5-10-5Z" />
        <path d="M6 12v5c3.5 2.5 8.5 2.5 12 0v-5M22 10v6" />
      </>
    )
  }

  return (
    <>
      <path d="M16 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
      <circle cx="10" cy="7" r="4" />
      <path d="M20 8v6m3-3h-6" />
    </>
  )
}

export default function Features() {
  return (
    <section id="feature">
      <div className="section-heading feature-heading">
        <div>
          <span className="section-kicker">Our features</span>
          <h2>Why choose us</h2>
        </div>
      </div>

      <div className="allfeature">
        {features.map((f, i) => (
          <div className="feature" key={i}>
            <span className={`feature-icon feature-icon-${i + 1}`} aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">
                <FeatureIcon name={f.img} />
              </svg>
            </span>
            <h3>{f.title}</h3>
            <p>{f.text}</p>
          </div>
        ))}
      </div>
    </section>
  )
}
