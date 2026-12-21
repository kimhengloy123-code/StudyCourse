export function BrandMark({ size = 38, className = 'sc-logo-mark' }) {
  return (
    <span className={className} style={{ width: size, height: size }} aria-hidden="true">
      <svg viewBox="0 0 64 64" fill="none" width={size} height={size}>
        <defs>
          <linearGradient id="sc-brand-bg" x1="6" y1="4" x2="58" y2="60" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor="#151d28" />
            <stop offset="58%" stopColor="#2b265a" />
            <stop offset="100%" stopColor="#665bc9" />
          </linearGradient>
          <linearGradient id="sc-brand-lime" x1="16" y1="16" x2="50" y2="48" gradientUnits="userSpaceOnUse">
            <stop offset="0%" stopColor="#d4f98d" />
            <stop offset="100%" stopColor="#9fe047" />
          </linearGradient>
        </defs>
        <rect width="64" height="64" rx="18" fill="url(#sc-brand-bg)" />
        <rect x="1.5" y="1.5" width="61" height="61" rx="16.5" stroke="#ffffff" strokeOpacity="0.16" strokeWidth="1.5" />
        <path
          d="M43 20.5c-2.6-2.8-6.4-4.3-11-4.3-6.8 0-11.8 3.6-11.8 8.9 0 5.1 3.7 7.6 10.6 9l2.9.6c4.2.9 5.8 2 5.8 4.2 0 2.7-2.8 4.4-7.1 4.4-4 0-7.2-1.4-9.5-4.1"
          stroke="#ffffff"
          strokeWidth="5.6"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
        <path
          d="M45.5 15.5l1.6 3.9 3.9 1.6-3.9 1.6-1.6 3.9-1.6-3.9-3.9-1.6 3.9-1.6 1.6-3.9Z"
          fill="url(#sc-brand-lime)"
        />
        <circle cx="19.5" cy="45.5" r="3.4" fill="url(#sc-brand-lime)" />
      </svg>
    </span>
  )
}

export default function BrandLogo({ size = 38, subtitle = '' }) {
  return (
    <>
      <BrandMark size={size} />
      <span className="sc-wordmark">
        <span className="sc-wordmark-main">
          Study<em>Course</em>
        </span>
        {subtitle && <small>{subtitle}</small>}
      </span>
    </>
  )
}
