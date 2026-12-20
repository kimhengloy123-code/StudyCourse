import { footerLinks } from '../data/navLinks'

export default function Footer() {
  const scrollToTop = () => {
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <footer id="footer">
      <div className="footer-main">
        <div className="footer-brand">
          <a className="brand" href="/">
            <span className="brand-mark">S</span>
            <span>StudyCourse</span>
          </a>
          <p>
            Learn what matters. Build what comes next — with free, structured lessons, sample datasets, and self-paced progress tracking.
          </p>
        </div>

        <div className="footer-links">
          <h3>Explore</h3>
          {footerLinks.map((l) => (
            <a key={l.label} href={l.href}>{l.label}</a>
          ))}
        </div>

        <div className="footer-links">
          <h3>Get Started</h3>
          <a href="/students">Student Hub</a>
          <a href="/register">Register Free</a>
          <a href="/login">Student Login</a>
          <a href="/admin">Admin Portal</a>
        </div>
      </div>

      <div className="footer-bottom">
        <span>© {new Date().getFullYear()} StudyCourse · Built for curious minds</span>
        <button type="button" className="footer-top-btn" onClick={scrollToTop}>
          Back to top ↑
        </button>
      </div>
    </footer>
  )
}
