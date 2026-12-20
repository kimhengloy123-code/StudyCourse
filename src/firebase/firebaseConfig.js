import { initializeApp } from 'firebase/app'
import { getAuth } from 'firebase/auth'

const firebaseConfig = {
  apiKey: "AIzaSyBvVrRL1NP8cGCF0MXRmELt7PU4FBawYxo",
  authDomain: "study-course-7fe63.firebaseapp.com",
  projectId: "study-course-7fe63",
  storageBucket: "study-course-7fe63.firebasestorage.app",
  messagingSenderId: "1070262113684",
  appId: "1:1070262113684:web:bcf3d136b1e5c45faa6b81",
}

const app = initializeApp(firebaseConfig)
export const auth = getAuth(app)
export default app