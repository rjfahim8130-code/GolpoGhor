-- File: supabase/sql/05_blocks.sql
-- ─────────────────────────────────────────────────────
-- User block feature: hides content, comments & follows between two users.

CREATE TABLE IF NOT EXISTS public.blocks (
  blocker_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  blocked_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (blocker_id, blocked_id),
  CHECK (blocker_id <> blocked_id)
);

CREATE INDEX IF NOT EXISTS blocks_blocker_idx ON public.blocks (blocker_id);
CREATE INDEX IF NOT EXISTS blocks_blocked_idx ON public.blocks (blocked_id);

ALTER TABLE public.blocks ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS blocks_read_own ON public.blocks;
CREATE POLICY blocks_read_own ON public.blocks
  FOR SELECT USING (auth.uid() = blocker_id);

DROP POLICY IF EXISTS blocks_write_own ON public.blocks;
CREATE POLICY blocks_write_own ON public.blocks
  FOR ALL USING (auth.uid() = blocker_id)
  WITH CHECK (auth.uid() = blocker_id);

-- On block, also remove existing follow edges both ways
CREATE OR REPLACE FUNCTION public.cleanup_follows_on_block()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public AS $$
BEGIN
  DELETE FROM public.follows
  WHERE (follower_id = NEW.blocker_id AND following_id = NEW.blocked_id)
     OR (follower_id = NEW.blocked_id AND following_id = NEW.blocker_id);
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS blocks_cleanup_follows ON public.blocks;
CREATE TRIGGER blocks_cleanup_follows
AFTER INSERT ON public.blocks
FOR EACH ROW EXECUTE FUNCTION public.cleanup_follows_on_block();