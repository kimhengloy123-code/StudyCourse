## StudyCourse API backend

This Laravel API serves the React app through Vite's `/api` proxy. PostgreSQL stores courses, lessons, and student registrations. Firebase Authentication is used to sign in admins; admin endpoints require a Firebase ID token with the `admin: true` custom claim. Laravel is the only API backend; the remaining Python utility only assigns the Firebase admin claim.

### Local setup

1. Create a PostgreSQL role and database (PostgreSQL prompts for the role password):

   ```sh
   sudo -u postgres createuser --pwprompt studycourse_app
   sudo -u postgres createdb --owner=studycourse_app studycourse
   ```

2. Set `DB_CONNECTION=pgsql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE=studycourse`, `DB_USERNAME=studycourse_app`, and `DB_PASSWORD` in `backend/.env`. Keep credentials out of source control. The migrations create tables for courses, lessons, and course registrations.
3. In Firebase Console, enable Email/Password sign-in and create the administrator's Firebase user. Download a Firebase service-account JSON file and set `FIREBASE_CREDENTIALS` in `backend/.env` to its absolute path. Keep that file outside the repository.
4. Run the migrations and seed the starter courses:

   ```sh
   cd backend
   php artisan migrate --seed
   php artisan storage:link
   ```

5. Grant the Firebase user the admin claim from the project root:

   ```sh
   cd ..
   export FIREBASE_PROJECT_ID=study-course-7fe63
   export GOOGLE_APPLICATION_CREDENTIALS=/absolute/path/to/firebase-service-account.json
   python3 scripts/set_firebase_admin.py admin@example.com
   ```

6. Start Laravel in one terminal:

   ```sh
   cd backend
   php artisan serve --host 127.0.0.1 --port 8001
   ```

7. Start the frontend from the project root in another terminal with `npm run dev`, then open the Vite URL it prints.

The frontend proxy targets `http://127.0.0.1:8001`.

### Registration confirmation email

After a registration is saved, Laravel sends a confirmation email with a link to the selected course. The example environment uses the `log` mailer, which does not deliver email. To enable delivery, configure `MAIL_MAILER=smtp`, the SMTP host, port, username, password, and a verified `MAIL_FROM_ADDRESS` in `backend/.env`. Set `FRONTEND_URL` to the public frontend origin so the course link in the email points to the website. Keep mail credentials in the environment and never commit them.

### API endpoints

- `GET /api/courses` — list courses and lessons
- `POST /api/registrations` — register a learner for a course
- `GET /api/admin/session` — check the Firebase admin token
- `GET /api/admin/registrations` — list student registrations (admin token required)
- `POST /api/courses` — create a course (admin token required)
- `PUT /api/courses/{slug}` — update a course (admin token required)
- `DELETE /api/courses/{slug}` — delete a course (admin token required)

The admin course editor supports lesson images (JPG, PNG, or WebP, up to 10 MB) and videos (MP4, WebM, or MOV, up to 100 MB). Uploaded media is stored on Laravel's public disk; run `php artisan storage:link` after setup and ensure PHP's `upload_max_filesize` and `post_max_size` allow the desired video size.

---

<p align="center"><a href="https://laravel.com" target="_blank"><img src="https://raw.githubusercontent.com/laravel/art/master/logo-lockup/5%20SVG/2%20CMYK/1%20Full%20Color/laravel-logolockup-cmyk-red.svg" width="400" alt="Laravel Logo"></a></p>

<p align="center">
<a href="https://github.com/laravel/framework/actions"><img src="https://github.com/laravel/framework/workflows/tests/badge.svg" alt="Build Status"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/dt/laravel/framework" alt="Total Downloads"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/v/laravel/framework" alt="Latest Stable Version"></a>
<a href="https://packagist.org/packages/laravel/framework"><img src="https://img.shields.io/packagist/l/laravel/framework" alt="License"></a>
</p>

## About Laravel

Laravel is a web application framework with expressive, elegant syntax. We believe development must be an enjoyable and creative experience to be truly fulfilling. Laravel takes the pain out of development by easing common tasks used in many web projects, such as:

- [Simple, fast routing engine](https://laravel.com/docs/routing).
- [Powerful dependency injection container](https://laravel.com/docs/container).
- Multiple back-ends for [session](https://laravel.com/docs/session) and [cache](https://laravel.com/docs/cache) storage.
- Expressive, intuitive [database ORM](https://laravel.com/docs/eloquent).
- Database agnostic [schema migrations](https://laravel.com/docs/migrations).
- [Robust background job processing](https://laravel.com/docs/queues).
- [Real-time event broadcasting](https://laravel.com/docs/broadcasting).

Laravel is accessible, powerful, and provides tools required for large, robust applications.

## Learning Laravel

Laravel has the most extensive and thorough [documentation](https://laravel.com/docs) and video tutorial library of all modern web application frameworks, making it a breeze to get started with the framework.

In addition, [Laracasts](https://laracasts.com) contains thousands of video tutorials on a range of topics including Laravel, modern PHP, unit testing, and JavaScript. Boost your skills by digging into our comprehensive video library.

You can also watch bite-sized lessons with real-world projects on [Laravel Learn](https://laravel.com/learn), where you will be guided through building a Laravel application from scratch while learning PHP fundamentals.

## Agentic Development

Laravel's predictable structure and conventions make it ideal for AI coding agents like Claude Code, Cursor, and GitHub Copilot. Install [Laravel Boost](https://laravel.com/docs/ai) to supercharge your AI workflow:

```bash
composer require laravel/boost --dev

php artisan boost:install
```

Boost provides your agent 15+ tools and skills that help agents build Laravel applications while following best practices.

## Contributing

Thank you for considering contributing to the Laravel framework! The contribution guide can be found in the [Laravel documentation](https://laravel.com/docs/contributions).

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

If you discover a security vulnerability within Laravel, please send an e-mail to Taylor Otwell via [taylor@laravel.com](mailto:taylor@laravel.com). All security vulnerabilities will be promptly addressed.

## License

The Laravel framework is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
