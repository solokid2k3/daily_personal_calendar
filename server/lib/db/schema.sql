-- Daily Personal Calendar — Database Schema
-- PostgreSQL 16

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- Categories for organizing tasks
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(100) NOT NULL,
    color       VARCHAR(7) NOT NULL DEFAULT '#6C63FF',
    icon        VARCHAR(50) DEFAULT 'category',
    sort_order  INTEGER DEFAULT 0,
    created_at  TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- Core tasks table
-- ============================================
CREATE TABLE IF NOT EXISTS tasks (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title           VARCHAR(255) NOT NULL,
    description     TEXT,
    category_id     UUID REFERENCES categories(id) ON DELETE SET NULL,
    priority        SMALLINT NOT NULL DEFAULT 2,       -- 1=Low, 2=Medium, 3=High, 4=Urgent
    status          VARCHAR(20) NOT NULL DEFAULT 'todo', -- todo, in_progress, done, cancelled
    scheduled_date  DATE,
    scheduled_time  TIME,
    duration_min    INTEGER,                           -- estimated duration in minutes
    actual_min      INTEGER,                           -- actual time spent
    completed_at    TIMESTAMP WITH TIME ZONE,
    notify_before   INTEGER DEFAULT 15,                -- minutes before to notify
    sort_order      INTEGER DEFAULT 0,
    created_at      TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at      TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index for fast date-based queries
CREATE INDEX IF NOT EXISTS idx_tasks_scheduled_date ON tasks(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_tasks_status ON tasks(status);
CREATE INDEX IF NOT EXISTS idx_tasks_category ON tasks(category_id);

-- ============================================
-- Daily performance summaries
-- ============================================
CREATE TABLE IF NOT EXISTS daily_summaries (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    summary_date        DATE NOT NULL UNIQUE,
    total_tasks         INTEGER DEFAULT 0,
    completed_tasks     INTEGER DEFAULT 0,
    cancelled_tasks     INTEGER DEFAULT 0,
    total_planned_min   INTEGER DEFAULT 0,
    total_actual_min    INTEGER DEFAULT 0,
    completion_rate     REAL DEFAULT 0.0,
    productivity_score  REAL DEFAULT 0.0,
    created_at          TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at          TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_daily_summaries_date ON daily_summaries(summary_date);

-- ============================================
-- Seed default categories
-- ============================================
INSERT INTO categories (name, color, icon, sort_order) VALUES
    ('Work',     '#6C63FF', 'work',     1),
    ('Personal', '#10B981', 'person',   2),
    ('Health',   '#F59E0B', 'favorite', 3),
    ('Learning', '#3B82F6', 'school',   4),
    ('Errands',  '#EF4444', 'shopping_cart', 5)
ON CONFLICT DO NOTHING;
