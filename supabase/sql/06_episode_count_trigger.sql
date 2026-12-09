-- File: supabase/sql/06_episode_count_trigger.sql
-- ─────────────────────────────────────────────────────
-- পর্ব INSERT/DELETE হলে novels.episode_count অটো আপডেট

CREATE OR REPLACE FUNCTION public.update_novel_episode_count()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.novels
    SET episode_count = COALESCE(episode_count, 0) + 1
    WHERE id = NEW.novel_id;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.novels
    SET episode_count = GREATEST(COALESCE(episode_count, 0) - 1, 0)
    WHERE id = OLD.novel_id;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS on_episode_added_or_removed ON public.episodes;
CREATE TRIGGER on_episode_added_or_removed
AFTER INSERT OR DELETE ON public.episodes
FOR EACH ROW
EXECUTE FUNCTION public.update_novel_episode_count();
