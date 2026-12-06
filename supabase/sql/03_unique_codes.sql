-- File: supabase/sql/03_unique_codes.sql
-- ─────────────────────────────────────────────────────

CREATE UNIQUE INDEX IF NOT EXISTS stories_public_code_uidx
  ON public.stories (public_code) WHERE public_code IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS novels_public_code_uidx
  ON public.novels (public_code) WHERE public_code IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS episodes_public_code_uidx
  ON public.episodes (public_code) WHERE public_code IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS video_posts_public_code_uidx
  ON public.video_posts (public_code) WHERE public_code IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS profiles_invite_code_uidx
  ON public.profiles (invite_code) WHERE invite_code IS NOT NULL;

UPDATE public.stories
SET public_code = 'GH-' || upper(substr(md5(random()::text || id::text), 1, 6))
WHERE public_code IS NULL;

UPDATE public.novels
SET public_code = 'GH-' || upper(substr(md5(random()::text || id::text), 1, 6))
WHERE public_code IS NULL;

UPDATE public.episodes
SET public_code = 'GH-' || upper(substr(md5(random()::text || id::text), 1, 6))
WHERE public_code IS NULL;

UPDATE public.video_posts
SET public_code = 'GH-' || upper(substr(md5(random()::text || id::text), 1, 6))
WHERE public_code IS NULL;

UPDATE public.profiles
SET invite_code = upper(substr(md5(random()::text || id::text), 1, 8))
WHERE invite_code IS NULL;