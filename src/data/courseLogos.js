// Official technology logos (Devicon, MIT license) mapped to every course.
import python from './logos/python.svg'
import java from './logos/java.svg'
import javascript from './logos/javascript.svg'
import html5 from './logos/html5.svg'
import css3 from './logos/css3.svg'
import c from './logos/c.svg'
import cplusplus from './logos/cplusplus.svg'
import mysql from './logos/mysql.svg'
import postgresql from './logos/postgresql.svg'
import jupyter from './logos/jupyter.svg'
import pandas from './logos/pandas.svg'
import numpy from './logos/numpy.svg'
import matplotlib from './logos/matplotlib.svg'
import scikitlearn from './logos/scikitlearn.svg'
import apacheairflow from './logos/apacheairflow.svg'
import apachekafka from './logos/apachekafka.svg'
import docker from './logos/docker.svg'
import bash from './logos/bash.svg'
import kalilinux from './logos/kalilinux.svg'
import git from './logos/git.svg'
import react from './logos/react.svg'
import vscode from './logos/vscode.svg'

export const techLogos = {
  python: { name: 'Python', src: python },
  java: { name: 'Java', src: java },
  javascript: { name: 'JavaScript', src: javascript },
  html5: { name: 'HTML5', src: html5 },
  css3: { name: 'CSS3', src: css3 },
  c: { name: 'C', src: c },
  cplusplus: { name: 'C++', src: cplusplus },
  mysql: { name: 'MySQL', src: mysql },
  postgresql: { name: 'PostgreSQL', src: postgresql },
  jupyter: { name: 'Jupyter', src: jupyter },
  pandas: { name: 'pandas', src: pandas },
  numpy: { name: 'NumPy', src: numpy },
  matplotlib: { name: 'Matplotlib', src: matplotlib },
  scikitlearn: { name: 'scikit-learn', src: scikitlearn },
  apacheairflow: { name: 'Airflow', src: apacheairflow },
  apachekafka: { name: 'Kafka', src: apachekafka },
  docker: { name: 'Docker', src: docker },
  bash: { name: 'Bash', src: bash },
  kalilinux: { name: 'Kali Linux', src: kalilinux },
  git: { name: 'Git', src: git },
  react: { name: 'React', src: react },
  vscode: { name: 'VS Code', src: vscode },
}

// primary = big logos on the cover, stack = "tools you'll use" chips, colors = brand gradient
const courseBranding = {
  'data-science': {
    primary: ['python', 'jupyter'],
    stack: ['python', 'jupyter', 'pandas', 'numpy', 'scikitlearn', 'matplotlib'],
    colors: ['#f37626', '#ffb36b'],
  },
  'data-analysis': {
    primary: ['pandas', 'numpy'],
    stack: ['python', 'pandas', 'numpy', 'matplotlib', 'jupyter', 'mysql'],
    colors: ['#150458', '#6b5bd6'],
  },
  'java-programming': {
    primary: ['java'],
    stack: ['java', 'git', 'vscode'],
    colors: ['#e76f00', '#5382a1'],
  },
  'data-engineering': {
    primary: ['apacheairflow', 'postgresql'],
    stack: ['python', 'apacheairflow', 'apachekafka', 'postgresql', 'docker', 'git'],
    colors: ['#017cee', '#00c7d4'],
  },
  'c-c-programming': {
    primary: ['c', 'cplusplus'],
    stack: ['c', 'cplusplus', 'git', 'vscode'],
    colors: ['#00599c', '#659ad2'],
  },
  'python-programming': {
    primary: ['python'],
    stack: ['python', 'jupyter', 'git', 'vscode'],
    colors: ['#306998', '#ffd43b'],
  },
  'html-css-programming': {
    primary: ['html5', 'css3'],
    stack: ['html5', 'css3', 'javascript', 'git', 'vscode'],
    colors: ['#e34f26', '#1572b6'],
  },
  'javascript-programming': {
    primary: ['javascript'],
    stack: ['javascript', 'html5', 'react', 'git', 'vscode'],
    colors: ['#c9a800', '#f7df1e'],
  },
  'cybersecurity-fundamentals': {
    primary: ['kalilinux', 'bash'],
    stack: ['kalilinux', 'bash', 'python', 'docker', 'git'],
    colors: ['#0f172a', '#2777ff'],
  },
  'mysql-database-mastery': {
    primary: ['mysql'],
    stack: ['mysql', 'postgresql', 'python', 'docker'],
    colors: ['#00758f', '#f29111'],
  },
  'git-github': {
    primary: ['git'],
    stack: ['git', 'bash', 'vscode'],
    colors: ['#f05032', '#24292e'],
  },
}

// Aliases so curriculum keys and older slugs resolve too
const slugAliases = {
  'cc-programming': 'c-c-programming',
  'htmlcss-programming': 'html-css-programming',
  'mysql-database': 'mysql-database-mastery',
  mysql: 'mysql-database-mastery',
}

const keywordRules = [
  [/mysql|sql|database/, 'mysql-database-mastery'],
  [/data engineer|pipeline|etl/, 'data-engineering'],
  [/data analy/, 'data-analysis'],
  [/data science|machine learning|\bml\b|\bai\b/, 'data-science'],
  [/javascript|\bjs\b|react/, 'javascript-programming'],
  [/html|css|web/, 'html-css-programming'],
  [/c\+\+|\bc\/|\bcpp\b/, 'c-c-programming'],
  [/java\b/, 'java-programming'],
  [/python/, 'python-programming'],
  [/cyber|security|hacking/, 'cybersecurity-fundamentals'],
  [/\bgit\b|github/, 'git-github'],
]

function toLogoList(keys) {
  return keys.map((key) => ({ key, ...techLogos[key] })).filter((item) => item.src)
}

export function getCourseBranding(courseOrSlug) {
  const course = typeof courseOrSlug === 'string' ? { slug: courseOrSlug } : courseOrSlug ?? {}
  const rawSlug = course.slug ?? ''
  let key = slugAliases[rawSlug] ?? rawSlug

  if (!courseBranding[key]) {
    const text = `${course.title ?? ''} ${rawSlug}`.toLowerCase()
    key = keywordRules.find(([pattern]) => pattern.test(text))?.[1]
  }

  const branding = courseBranding[key]
  if (!branding) return null

  return {
    primary: toLogoList(branding.primary),
    stack: toLogoList(branding.stack),
    colors: branding.colors,
    gradient: `linear-gradient(135deg, ${branding.colors[0]}, ${branding.colors[1]})`,
  }
}

// Unique list of every technology taught across the platform (for the logo strip)
export const allPlatformLogos = toLogoList(
  [...new Set(Object.values(courseBranding).flatMap((item) => item.stack))],
)
