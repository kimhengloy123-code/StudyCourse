import { footerLinks, socialLinks } from '../data/navLinks'
import BrandLogo from './BrandLogo'

function SocialIcon({ id }) {
  if (id === 'facebook') {
    return (
      <svg viewBox="0 0 24 24" fill="currentColor" width="18" height="18" aria-hidden="true">
        <path d="M13.5 22v-8.2h2.8l.4-3.2h-3.2V8.5c0-.9.3-1.6 1.6-1.6h1.7V4.1c-.3 0-1.3-.1-2.5-.1-2.5 0-4.1 1.5-4.1 4.2v2.4H7.5v3.2h2.7V22h3.3Z" />
      </svg>
    )
  }

  if (id === 'tiktok') {
    return (
      <svg viewBox="0 0 24 24" fill="currentColor" width="18" height="18" aria-hidden="true">
        <path d="M19.3 6.7a4.8 4.8 0 0 1-3.4-4.2h-3v13a2.6 2.6 0 1 1-2.6-2.6c.3 0 .6 0 .8.1V9.9a5.6 5.6 0 1 0 4.8 5.5V9.1a7.8 7.8 0 0 0 4.5 1.4V7.5c-.4 0-.8-.3-1.1-.8Z" />
      </svg>
    )
  }

  if (id === 'telegram') {
    return (
      <svg viewBox="0 0 24 24" fill="currentColor" width="18" height="18" aria-hidden="true">
        <path d="M21.4 4.3 2.9 11.4c-1.2.5-1.2 1.2-.2 1.5l4.7 1.5 1.8 5.6c.2.6.1.8.8.8.5 0 .8-.2 1.1-.5l2.7-2.6 5.5 4.1c1 .6 1.7.3 2-.9l3.6-16.8c.4-1.5-.6-2.1-1.5-1.8ZM8.4 13.9l9.7-6.1c.5-.3.9-.1.5.2l-8 7.2-.3 3.3-1.9-4.6Z" />
      </svg>
    )
  }

  return (
    <svg viewBox="0 0 24 24" fill="currentColor" width="18" height="18" aria-hidden="true">
      <path d="M12 2a10 10 0 0 0-3.16 19.49c.5.09.68-.22.68-.48v-1.7c-2.78.6-3.37-1.34-3.37-1.34-.45-1.15-1.11-1.46-1.11-1.46-.91-.62.07-.61.07-.61 1 .07 1.53 1.03 1.53 1.03.9 1.52 2.34 1.08 2.91.83.09-.65.35-1.08.63-1.33-2.22-.25-4.56-1.11-4.56-4.95 0-1.09.39-1.98 1.03-2.68-.1-.25-.45-1.27.1-2.65 0 0 .84-.27 2.75 1.02A9.6 9.6 0 0 1 12 6.84c.85 0 1.71.11 2.51.33 1.91-1.29 2.75-1.02 2.75-1.02.55 1.38.2 2.4.1 2.65.64.7 1.03 1.59 1.03 2.68 0 3.85-2.34 4.7-4.57 4.95.36.31.68.92.68 1.85v2.74c0 .27.18.58.69.48A10 10 0 0 0 12 2Z" />
    </svg>
  )
}

export default function Footer() {
  const scrollToTop = () => {
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <footer id="footer">
      <div className="footer-main footer-main-connect">
        <div className="footer-brand">
          <a className="brand" href="/">
            <BrandLogo size={38} />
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

        <div className="footer-connect">
          <h3>Connect with me</h3>
          <div className="footer-social-grid">
            {socialLinks.map((social) => (
              <a
                key={social.id}
                href={social.href}
                target="_blank"
                rel="noopener noreferrer"
                className={`footer-social-btn is-${social.id}`}
                aria-label={`Connect on ${social.label}`}
              >
                <span className="footer-social-icon">
                  <SocialIcon id={social.id} />
                </span>
                <span>{social.label}</span>
              </a>
            ))}
          </div>
        </div>
      </div>

      <div className="footer-bottom">
        <span>© {new Date().getFullYear()} StudyCourse · Built by Norn Kimheng</span>
        <button type="button" className="footer-top-btn" onClick={scrollToTop}>
          Back to top ↑
        </button>
      </div>
    </footer>
  )
}
