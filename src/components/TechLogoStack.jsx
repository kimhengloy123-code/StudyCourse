export default function TechLogoStack({ logos = [], max = 6, label = 'Tools you’ll use', showNames = false }) {
  if (!logos.length) return null
  const visible = logos.slice(0, max)
  const hidden = logos.length - visible.length

  return (
    <div className={`tech-stack${showNames ? ' tech-stack-named' : ''}`} aria-label={label}>
      {visible.map((logo) => (
        <span className="tech-chip" key={logo.key} title={logo.name}>
          <img src={logo.src} alt="" aria-hidden="true" loading="lazy" />
          {showNames ? <span>{logo.name}</span> : <span className="visually-hidden">{logo.name}</span>}
        </span>
      ))}
      {hidden > 0 && <span className="tech-chip tech-chip-more">+{hidden}</span>}
    </div>
  )
}
