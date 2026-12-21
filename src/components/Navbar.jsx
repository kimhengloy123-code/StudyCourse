import { useEffect, useState } from 'react'
import { navLinks } from '../data/navLinks'
import BrandLogo from './BrandLogo'

export default function Navbar() {
  const [activeLink, setActiveLink] = useState(() => {
    const currentPage = navLinks.find((link) => {
      const url = new URL(link.href, window.location.origin)
      return !url.hash && (
        url.pathname === window.location.pathname
        || (url.pathname !== '/' && window.location.pathname.startsWith(`${url.pathname}/`))
      )
    })
    return currentPage?.label ?? 'Home'
  })
  const [menuOpen, setMenuOpen] = useState(false)
  const [scrollProgress, setScrollProgress] = useState(0)
  const [theme, setTheme] = useState(
    document.documentElement.dataset.theme === 'dark' ? 'dark' : 'light',
  )

  useEffect(() => {
    const updateScrollProgress = () => {
      const scrollableHeight = document.documentElement.scrollHeight - window.innerHeight
      const progress = scrollableHeight > 0
        ? (window.scrollY / scrollableHeight) * 100
        : 0
      setScrollProgress(Math.min(100, Math.max(0, progress)))
    }

    updateScrollProgress()
    window.addEventListener('scroll', updateScrollProgress, { passive: true })
    window.addEventListener('resize', updateScrollProgress)
    return () => {
      window.removeEventListener('scroll', updateScrollProgress)
      window.removeEventListener('resize', updateScrollProgress)
    }
  }, [])

  useEffect(() => {
    const sectionLinks = window.location.pathname === '/'
      ? navLinks.filter((link) => link.sectionId && document.getElementById(link.sectionId))
      : []

    const observer = new IntersectionObserver(
      (entries) => {
        const visibleEntry = entries
          .filter((entry) => entry.isIntersecting)
          .sort((a, b) => b.intersectionRatio - a.intersectionRatio)[0]

        if (visibleEntry) {
          const active = navLinks.find(
            (link) => link.sectionId === visibleEntry.target.id,
          )
          if (active) setActiveLink(active.label)
        }
      },
      { rootMargin: '-20% 0px -65%', threshold: [0.1, 0.25, 0.5] },
    )

    sectionLinks.forEach((link) => {
      const section = document.getElementById(link.sectionId)
      if (section) observer.observe(section)
    })

    const syncLinkFromHash = () => {
      if (window.location.pathname !== '/') return
      const active = navLinks.find((link) => link.sectionId && `#${link.sectionId}` === window.location.hash)
      if (active) setActiveLink(active.label)
    }
    syncLinkFromHash()
    window.addEventListener('hashchange', syncLinkFromHash)

    return () => {
      observer.disconnect()
      window.removeEventListener('hashchange', syncLinkFromHash)
    }
  }, [])

  useEffect(() => {
    function handleEscape(event) {
      if (event.key === 'Escape') setMenuOpen(false)
    }
    window.addEventListener('keydown', handleEscape)
    return () => window.removeEventListener('keydown', handleEscape)
  }, [])

  const handleLinkClick = (event, link) => {
    setActiveLink(link.label)
    setMenuOpen(false)

    const destination = new URL(link.href, window.location.origin)
    const isCurrentHomeSection = destination.pathname === '/'
      && window.location.pathname === '/'
      && destination.hash

    if (link.href === '/' && window.location.pathname === '/') {
      event.preventDefault()
      window.scrollTo({ top: 0, behavior: 'smooth' })
      window.history.replaceState(null, '', '/')
      return
    }

    if (!isCurrentHomeSection) return

    event.preventDefault()
    const section = document.getElementById(destination.hash.slice(1))
    if (!section) return
    section.scrollIntoView({ behavior: 'smooth', block: 'start' })
    window.history.replaceState(null, '', `${destination.pathname}${destination.hash}`)
  }

  const handleBrandClick = (event) => {
    if (window.location.pathname !== '/') return
    event.preventDefault()
    setActiveLink('Home')
    setMenuOpen(false)
    window.scrollTo({ top: 0, behavior: 'smooth' })
    window.history.replaceState(null, '', '/')
  }

  const toggleTheme = () => {
    const nextTheme = theme === 'dark' ? 'light' : 'dark'
    setTheme(nextTheme)
    document.documentElement.dataset.theme = nextTheme
    try {
      window.localStorage.setItem('studycourse-theme', nextTheme)
    } catch (error) {
      console.error('Unable to save the selected color theme.', error)
    }
  }

  return (
    <header id="navbar" className={menuOpen ? 'nav-open' : ''}>
      <span className="nav-scroll-progress" aria-hidden="true">
        <span style={{ width: `${scrollProgress}%` }} />
      </span>
      <a className="brand" href="/" aria-label="StudyCourse home" onClick={handleBrandClick}>
        <BrandLogo size={38} />
      </a>
      <button
        className={`theme-toggle${theme === 'dark' ? ' is-night' : ''}`}
        type="button"
        onClick={toggleTheme}
        aria-label={`Switch to ${theme === 'dark' ? 'light' : 'dark'} mode`}
        aria-pressed={theme === 'dark'}
      >
        <span className="theme-switch-track" aria-hidden="true">
          <span className="theme-switch-stars">
            <i />
            <i />
          </span>
          <span className="theme-switch-thumb">
            {theme === 'dark' ? (
              <svg viewBox="0 0 24 24" fill="currentColor" width="13" height="13">
                <path d="M21 12.79A9 9 0 1 1 11.21 3a7 7 0 0 0 9.79 9.79Z" />
              </svg>
            ) : (
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" width="13" height="13">
                <circle cx="12" cy="12" r="4" fill="currentColor" />
                <path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41" />
              </svg>
            )}
          </span>
        </span>
        <span className="theme-toggle-label">{theme === 'dark' ? 'Night' : 'Day'}</span>
      </button>
      <button
        className="nav-menu-button"
        type="button"
        aria-label={menuOpen ? 'Close navigation menu' : 'Open navigation menu'}
        aria-expanded={menuOpen}
        aria-controls="main-navigation"
        onClick={() => setMenuOpen((open) => !open)}
      >
        <span />
        <span />
        <span />
      </button>
      <nav id="main-navigation" className="nav" aria-label="Main navigation">
        <ul>
          {navLinks.map((link) => (
            <li key={link.label}>
              <a
                className={activeLink === link.label ? 'active' : ''}
                href={link.href}
                onClick={(event) => handleLinkClick(event, link)}
                aria-current={activeLink === link.label ? 'location' : undefined}
              >
                {link.label}
              </a>
            </li>
          ))}
        </ul>
      </nav>
      <a className="nav-cta" href="/register" onClick={(event) => handleLinkClick(event, { label: 'Register', href: '/register' })}>
        Register now <span aria-hidden="true">→</span>
      </a>
    </header>
  )
}
