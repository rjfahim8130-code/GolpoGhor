-- File: supabase/sql/04_rls_and_triggers.sql
-- ─────────────────────────────────────────────────────

-- Comments: allow updating own comment (e.g. for soft-delete flag)
DROP POLICY IF EXISTS comments_update_own ON public.comments;
CREATE POLICY comments_update_own ON public.comments
  FOR UPDATE USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Notifications: split policies by action for clarity
DROP POLICY IF EXISTS notifications_own ON public.notifications;
DROP POLICY IF EXISTS notifications_read_own ON public.notifications;
DROP POLICY IF EXISTS notifications_insert_actor ON public.notifications;
DROP POLICY IF EXISTS notifications_update_own ON public.notifications;
DROP POLICY IF EXISTS notifications_delete_own ON public.notifications;

CREATE POLICY notifications_read_own ON public.notifications
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY notifications_insert_actor ON public.notifications
  FOR INSERT WITH CHECK (auth.uid() = actor_id);
CREATE POLICY notifications_update_own ON public.notifications
  FOR UPDATE USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
CREATE POLICY notifications_delete_own ON public.notifications
  FOR DELETE USING (auth.uid() = user_id);

-- Follower/following counters — trigger
CREATE OR REPLACE FUNCTION public.adjust_follow_counts()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.profiles
    SET follower_count = COALESCE(follower_count, 0) + 1
    WHERE id = NEW.following_id;
    UPDATE public.profiles
    SET following_count = COALESCE(following_count, 0) + 1
    WHERE id = NEW.follower_id;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.profiles
    SET follower_count = GREATEST(COALESCE(follower_count, 0) - 1, 0)
    WHERE id = OLD.following_id;
    UPDATE public.profiles
    SET following_count = GREATEST(COALESCE(following_count, 0) - 1, 0)
    WHERE id = OLD.follower_id;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS follows_counts ON public.follows;
CREATE TRIGGER follows_counts
AFTER INSERT OR DELETE ON public.follows
FOR EACH ROW EXECUTE FUNCTION public.adjust_follow_counts();

-- record_view RPC (used by story/novel/episode/video services)
CREATE OR REPLACE FUNCTION public.record_view(p_type text, p_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public AS $$
DECLARE
  v_count integer;
BEGIN
  IF p_type = 'story' THEN
    UPDATE public.stories
    SET view_count = COALESCE(view_count, 0) + 1
    WHERE id = p_id
    RETURNING view_count INTO v_count;
  ELSIF p_type = 'novel' THEN
    UPDATE public.novels
    SET view_count = COALESCE(view_count, 0) + 1
    WHERE id = p_id
    RETURNING view_count INTO v_count;
  ELSIF p_type = 'episode' THEN
    UPDATE public.episodes
    SET view_count = COALESCE(view_count, 0) + 1
    WHERE id = p_id
    RETURNING view_count INTO v_count;
  ELSIF p_type = 'video' THEN
    UPDATE public.video_posts
    SET view_count = COALESCE(view_count, 0) + 1
    WHERE id = p_id
    RETURNING view_count INTO v_count;
  END IF;
  RETURN COALESCE(v_count, 0);
END;
$$;