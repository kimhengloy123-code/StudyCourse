import { allPlatformLogos } from '../data/courseLogos'

export default function TechMarquee() {
  // Duplicate the list so the CSS animation loops seamlessly
  const loop = [...allPlatformLogos, ...allPlatformLogos]

  return (
    <section className="tech-marquee" aria-label="Technologies you will learn">
      <p className="tech-marquee-title">
        <span className="section-kicker">Real tools, real skills</span>
        Learn the technologies used by working developers &amp; data teams
      </p>
      <div className="tech-marquee-viewport">
        <div className="tech-marquee-track">
          {loop.map((logo, index) => (
            <span
              className="tech-marquee-item"
              key={`${logo.key}-${index}`}
              aria-hidden={index >= allPlatformLogos.length ? 'true' : undefined}
            >
              <img src={logo.src} alt="" aria-hidden="true" loading="lazy" />
              <span>{logo.name}</span>
            </span>
          ))}
        </div>
      </div>
    </section>
  )
}
