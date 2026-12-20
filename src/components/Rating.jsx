import { useState } from 'react'
import { reviews } from '../data/ratings'

export default function Rating() {
  const [showAll, setShowAll] = useState(false)

  return (
    <section id="rate">
      <div className="section-heading rating-heading">
        <div>
          <span className="section-kicker">What our students say</span>
          <h2>Student reviews</h2>
        </div>
        <button
          className="text-link text-link-button"
          type="button"
          onClick={() => setShowAll((current) => !current)}
          aria-expanded={showAll}
          aria-controls="review-list"
        >
          {showAll ? 'Show fewer' : `View all ${reviews.length} reviews`}
          <span aria-hidden="true">{showAll ? '↑' : '→'}</span>
        </button>
      </div>
      <div className="rating-summary">
        <strong>4.9</strong>
        <div className="rating-stars" aria-label="4.9 out of 5 stars">★★★★★</div>
        <p>Based on 254 student reviews</p>
      </div>
      <div className="allrate" id="review-list">
        {reviews.slice(0, showAll ? reviews.length : 3).map((review, index) => (
          <article className="crate" key={review.name}>
            <div className="review-top">
              <span className={`review-avatar review-avatar-${index + 1}`}>{review.name.split(' ').map((part) => part[0]).join('')}</span>
              <div><h4>{review.name}</h4><small>Verified student</small></div>
            </div>
            <div className="review-stars">★★★★★</div>
            <p>“{review.comment}”</p>
          </article>
        ))}
      </div>
    </section>
  )
}