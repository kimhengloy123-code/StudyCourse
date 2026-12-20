import { useState } from 'react'
import { articles } from '../data/articles'

export default function Blog() {
  const [showAll, setShowAll] = useState(false)

  return (
    <section id="blog">
      <div className="section-heading blog-heading">
        <div>
          <span className="section-kicker">From our blog</span>
          <h2>Latest news and updates</h2>
        </div>
        <button
          className="text-link text-link-button"
          type="button"
          onClick={() => setShowAll((current) => !current)}
          aria-expanded={showAll}
          aria-controls="article-list"
        >
          {showAll ? 'Show fewer' : `View all ${articles.length} posts`}
          <span aria-hidden="true">{showAll ? '↑' : '→'}</span>
        </button>
      </div>
      <div className="allart" id="article-list">
        {articles.slice(0, showAll ? articles.length : 3).map((article, index) => (
          <article className="art" key={article.title}>
            <div className={`blog-art blog-art-${index + 1}`}>
              <span>{article.title.split(' ').slice(0, 2).join(' ')}</span>
            </div>
            <div className="blog-meta"><span>Learning guide</span><span>5 min read</span></div>
            <h2>{article.title}</h2>
            <p>{article.text.replace(/\.\.\.$/, '.')}</p>
          </article>
        ))}
      </div>
    </section>
  )
}
