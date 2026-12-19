-- Calorie Bank (بنك السعرات) - Coach & Trainees Setup
-- انسخ الكود ده وشغّله مرة واحدة في Supabase -> SQL Editor -> Run

-- 1. جدول بروفايلات الكوتشز (لتخزين كود الدعوة الخاص بكل كوتش)
CREATE TABLE IF NOT EXISTS public.coach_profiles (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  coach_code TEXT UNIQUE NOT NULL,
  display_name TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.coach_profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Authenticated can read coach codes" ON public.coach_profiles;
CREATE POLICY "Authenticated can read coach codes"
  ON public.coach_profiles FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Coaches manage own profile" ON public.coach_profiles;
CREATE POLICY "Coaches manage own profile"
  ON public.coach_profiles FOR ALL
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 2. جدول ربط المتدرب بالكوتش
CREATE TABLE IF NOT EXISTS public.coach_links (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  coach_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  trainee_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  trainee_name TEXT NOT NULL DEFAULT '',
  trainee_email TEXT NOT NULL DEFAULT '',
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'removed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (coach_id, trainee_id)
);

ALTER TABLE public.coach_links ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Coach or trainee can read link" ON public.coach_links;
CREATE POLICY "Coach or trainee can read link"
  ON public.coach_links FOR SELECT
  TO authenticated
  USING (auth.uid() = coach_id OR auth.uid() = trainee_id);

DROP POLICY IF EXISTS "Trainee can create own link" ON public.coach_links;
CREATE POLICY "Trainee can create own link"
  ON public.coach_links FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = trainee_id);

DROP POLICY IF EXISTS "Coach or trainee can update link" ON public.coach_links;
CREATE POLICY "Coach or trainee can update link"
  ON public.coach_links FOR UPDATE
  TO authenticated
  USING (auth.uid() = coach_id OR auth.uid() = trainee_id)
  WITH CHECK (auth.uid() = coach_id OR auth.uid() = trainee_id);

DROP POLICY IF EXISTS "Coach or trainee can delete link" ON public.coach_links;
CREATE POLICY "Coach or trainee can delete link"
  ON public.coach_links FOR DELETE
  TO authenticated
  USING (auth.uid() = coach_id OR auth.uid() = trainee_id);

-- 3. السماح للكوتش بقراءة بيانات المتدربين المرتبطين بيه فقط (قراءة فقط - بدون تعديل)
DROP POLICY IF EXISTS "Users can read own state" ON public.user_app_state;
DROP POLICY IF EXISTS "Coaches can read linked trainee state" ON public.user_app_state;
CREATE POLICY "Coaches can read linked trainee state"
  ON public.user_app_state FOR SELECT
  TO authenticated
  USING (
    auth.uid() = user_id
    OR EXISTS (
      SELECT 1 FROM public.coach_links cl
      WHERE cl.coach_id = auth.uid()
        AND cl.trainee_id = user_app_state.user_id
        AND cl.status = 'active'
    )
  );

-- 4. صلاحيات GRANT الأساسية للمستخدم المسجّل (ضرورية في مشاريع Supabase الجديدة)
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.coach_profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.coach_links TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.user_app_state TO authenticated;

-- 5. أعمدة التوجيهات والملاحظات من الكوتش للمتدرب
ALTER TABLE public.coach_links
  ADD COLUMN IF NOT EXISTS coach_note TEXT NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS coach_note_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS coach_note_read BOOLEAN NOT NULL DEFAULT false;
