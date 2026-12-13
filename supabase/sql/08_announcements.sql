-- Announcements (admin image banners on home)
CREATE TABLE IF NOT EXISTS public.announcements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  image_url text NOT NULL,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS announcements_read ON public.announcements;
CREATE POLICY announcements_read ON public.announcements
  FOR SELECT USING (true);

DROP POLICY IF EXISTS announcements_admin ON public.announcements;
CREATE POLICY announcements_admin ON public.announcements
  FOR ALL USING (public.is_admin());
