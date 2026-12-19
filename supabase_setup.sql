-- Calorie Bank (بنك السعرات) - Supabase Cloud Sync Setup
-- انسخ الكود ده وشغّله مرة واحدة في Supabase -> SQL Editor -> Run

CREATE TABLE IF NOT EXISTS public.user_app_state (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  app_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- تفعيل الحماية (Row Level Security): كل مستخدم يشوف ويعدل بياناته فقط!
ALTER TABLE public.user_app_state ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can read own state" ON public.user_app_state;
CREATE POLICY "Users can read own state"
  ON public.user_app_state FOR SELECT
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own state" ON public.user_app_state;
CREATE POLICY "Users can insert own state"
  ON public.user_app_state FOR INSERT
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own state" ON public.user_app_state;
CREATE POLICY "Users can update own state"
  ON public.user_app_state FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- صلاحيات الوصول الأساسية للمستخدم المسجّل (ضرورية في مشاريع Supabase الجديدة)
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.user_app_state TO authenticated;
