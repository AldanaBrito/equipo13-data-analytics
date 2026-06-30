
-- 1. USERS — Perfil y ajustes del usuario
CREATE TABLE Users (
    moodle_user_sub TEXT PRIMARY KEY,
    accessibility_settings JSON NOT NULL DEFAULT '{}',
    -- accessibility_settings estructura:
    -- { "contrast_mode": "Normal|Alto contraste",
    --   "font_size": 14-24,
    --   "font_family": "Arial|Georgia|OpenDyslexic",
    --   "spacing": "normal|increased",
    --   "color_palette": "default|monochromatic|deuteranopia" }
    onboarding_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. SESSIONS — Tiempo de uso y contexto
CREATE TABLE Sessions (
    session_id TEXT PRIMARY KEY,
    moodle_user_sub TEXT NOT NULL,
    moodle_user_id INTEGER NOT NULL,
    started_at TIMESTAMP NOT NULL,
    ended_at TIMESTAMP,
    user_agent TEXT
);

-- 3. EVENTLOG — Fuente principal del dashboard
CREATE TABLE EventLog (
    event_id TEXT PRIMARY KEY,
    session_id TEXT NOT NULL,
    event_type TEXT NOT NULL,
    -- Valores válidos: accessibility_changed, ai_cognitive_request, tts_interaction,
    -- preset_selected, navigation_event, task_completed, session_start, concentration_mode_toggle
    payload JSON NOT NULL,
    resultado TEXT NOT NULL DEFAULT 'SUCCESS',
    -- SUCCESS, FAILED, CANCELLED
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. MOODLECOURSECACHE — Contexto de cursos y actividades
CREATE TABLE MoodleCourseCache (
    moodle_course_id TEXT PRIMARY KEY,
    activity_id TEXT NOT NULL UNIQUE,
    content_text_raw TEXT,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 5. AICACHE — Respuestas generadas por IA
CREATE TABLE AiCache (
    activity_id TEXT NOT NULL,
    text_hash TEXT NOT NULL UNIQUE,
    generated_summary TEXT,
    simplified_text TEXT
);

-- 6. USERPROGRESS — Progreso y pendientes
CREATE TABLE UserProgress (
    moodle_user_sub TEXT NOT NULL,
    moodle_activity_id TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'PENDING',
    -- PENDING, IN_PROGRESS, COMPLETED
    due_date TIMESTAMP,
    last_interaction_timestamp TIMESTAMP
);

-- ============================================================================
-- TABLAS SINTÉTICAS (Generadas por Data Analytics)


-- 7. USER_ENRICHMENT
CREATE TABLE user_enrichment (
    moodle_user_sub TEXT NOT NULL UNIQUE,
    city TEXT,
    -- Buenos Aires, Córdoba, Rosario, Mendoza, Otras
    accessibility_profile TEXT,
    -- Inferido del patrón de accessibility_settings más usado
    user_type TEXT,
    -- Clasificación derivada
    is_new_user BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (moodle_user_sub) REFERENCES Users(moodle_user_sub)
);

-- 8. SYNTHETIC_EVENTS — Desnormalización de payloads
CREATE TABLE synthetic_events (
    event_id TEXT NOT NULL UNIQUE,
    moodle_user_sub TEXT NOT NULL,
    session_id TEXT NOT NULL,
    preset_name TEXT,
    -- Para preset_selected
    tts_action TEXT,
    -- Para tts_interaction: play, pause, stop
    ai_request_type TEXT
    -- Para ai_cognitive_request: summary, simplify, key_concepts
);