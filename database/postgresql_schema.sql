CREATE TABLE IF NOT EXISTS courses (
    id BIGSERIAL PRIMARY KEY,
    slug VARCHAR(255) NOT NULL UNIQUE,
    title VARCHAR(80) NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 80),
    instructor VARCHAR(60) NOT NULL CHECK (length(trim(instructor)) BETWEEN 1 AND 60),
    created_at TIMESTAMP(0) WITHOUT TIME ZONE,
    updated_at TIMESTAMP(0) WITHOUT TIME ZONE
);

CREATE TABLE IF NOT EXISTS lessons (
    id BIGSERIAL PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    position INTEGER NOT NULL CHECK (position >= 0),
    title VARCHAR(160) NOT NULL CHECK (length(trim(title)) BETWEEN 1 AND 160),
    duration VARCHAR(40),
    summary TEXT,
    key_points JSONB,
    practice TEXT,
    example TEXT,
    sample_data JSONB,
    image VARCHAR(255),
    image_alt VARCHAR(200),
    UNIQUE (course_id, position)
);

CREATE TABLE IF NOT EXISTS course_registrations (
    id BIGSERIAL PRIMARY KEY,
    learner_name VARCHAR(80) NOT NULL CHECK (length(trim(learner_name)) BETWEEN 1 AND 80),
    email VARCHAR(254) NOT NULL CHECK (length(trim(email)) BETWEEN 3 AND 254),
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
    created_at TIMESTAMP(0) WITHOUT TIME ZONE,
    updated_at TIMESTAMP(0) WITHOUT TIME ZONE,
    UNIQUE (email, course_id)
);
