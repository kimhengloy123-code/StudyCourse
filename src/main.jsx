import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './style.css'

try {
  document.documentElement.dataset.theme =
    window.localStorage.getItem('studycourse-theme') === 'dark' ? 'dark' : 'light'
} catch (error) {
  console.error('Unable to load the saved color theme.', error)
  document.documentElement.dataset.theme = 'light'
}

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
)
