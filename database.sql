-- Calorie Bank (بنك السعرات) - PostgreSQL / Supabase Schema

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    gender VARCHAR(10) CHECK (gender IN ('male', 'female')),
    birth_date DATE NOT NULL,
    height_cm NUMERIC(5,2) NOT NULL,
    activity_level VARCHAR(20) CHECK (activity_level IN ('sedentary', 'light', 'moderate', 'active', 'athlete')),
    goal VARCHAR(20) CHECK (goal IN ('cut', 'maintain', 'bulk')),
    goal_rate_kg_per_week NUMERIC(3,2) DEFAULT 0.50,
    protein_per_kg NUMERIC(3,2) DEFAULT 2.00,
    allow_exercise_deposits BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE body_metrics_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    weight_kg NUMERIC(5,2) NOT NULL,
    body_fat_pct NUMERIC(4,2),
    recorded_at DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE daily_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    account_date DATE NOT NULL,
    opening_calories NUMERIC(7,2) NOT NULL,
    rollover_calories NUMERIC(7,2) DEFAULT 0,
    target_protein_g NUMERIC(6,2) NOT NULL,
    target_carbs_g NUMERIC(6,2) NOT NULL,
    target_fat_g NUMERIC(6,2) NOT NULL,
    status VARCHAR(15) DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    UNIQUE (user_id, account_date)
);

CREATE TABLE foods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(150) NOT NULL,
    name_en VARCHAR(150),
    brand VARCHAR(100),
    calories_per_100g NUMERIC(7,2) NOT NULL,
    protein_per_100g NUMERIC(6,2) NOT NULL,
    carbs_per_100g NUMERIC(6,2) NOT NULL,
    fat_per_100g NUMERIC(6,2) NOT NULL,
    default_serving_name VARCHAR(50),
    default_serving_grams NUMERIC(6,2),
    is_verified BOOLEAN DEFAULT FALSE,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL
);

CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    daily_account_id UUID REFERENCES daily_accounts(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    tx_type VARCHAR(20) NOT NULL CHECK (tx_type IN ('withdrawal', 'deposit', 'rollover')),
    category VARCHAR(30),
    title VARCHAR(150) NOT NULL,
    calories NUMERIC(7,2) NOT NULL,
    protein_g NUMERIC(6,2) DEFAULT 0,
    carbs_g NUMERIC(6,2) DEFAULT 0,
    fat_g NUMERIC(6,2) DEFAULT 0,
    source VARCHAR(20) DEFAULT 'manual' CHECK (source IN ('manual', 'ai_text', 'ai_voice', 'ai_photo')),
    raw_input TEXT,
    occurred_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE transaction_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    transaction_id UUID REFERENCES transactions(id) ON DELETE CASCADE,
    food_id UUID REFERENCES foods(id) ON DELETE SET NULL,
    item_name VARCHAR(150) NOT NULL,
    quantity_grams NUMERIC(7,2) NOT NULL,
    unit_label VARCHAR(50),
    calories NUMERIC(7,2) NOT NULL,
    protein_g NUMERIC(6,2) NOT NULL,
    carbs_g NUMERIC(6,2) NOT NULL,
    fat_g NUMERIC(6,2) NOT NULL
);
