// File: supabase/functions/delete-object/index.ts
// ─────────────────────────────────────────────────────

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.0";
import { AwsClient } from "https://esm.sh/aws4fetch@1.0.20";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

const ALLOWED_FOLDERS = [
  "stories/",
  "novels/",
  "episodes/",
  "videos/",
  "avatars/",
  "covers/",
];

function json(body: Record<string, unknown>, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: cors });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return json({ error: "unauthorized" }, 401);

    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      { global: { headers: { Authorization: authHeader } } },
    );

    const {
      data: { user },
    } = await supabase.auth.getUser();
    if (!user) return json({ error: "unauthorized" }, 401);

    const { path } = await req.json();
    if (!path || typeof path !== "string") {
      return json({ error: "invalid_path" }, 400);
    }
    if (path.includes("..") || path.startsWith("/")) {
      return json({ error: "invalid_path" }, 400);
    }
    if (!path.includes(`/${user.id}/`)) {
      return json({ error: "forbidden_path" }, 403);
    }
    if (!ALLOWED_FOLDERS.some((p) => path.startsWith(p))) {
      return json({ error: "invalid_folder" }, 400);
    }

    const accountId = Deno.env.get("R2_ACCOUNT_ID")!;
    const accessKey = Deno.env.get("R2_ACCESS_KEY")!;
    const secretKey = Deno.env.get("R2_SECRET_KEY")!;
    const bucket = Deno.env.get("R2_BUCKET") || "golpoghor";

    const client = new AwsClient({
      accessKeyId: accessKey,
      secretAccessKey: secretKey,
      region: "auto",
      service: "s3",
    });

    const endpoint =
      `https://${accountId}.r2.cloudflarestorage.com/${bucket}/${path}`;
    const signed = await client.sign(
      new Request(endpoint, { method: "DELETE" }),
      { aws: { signQuery: true } },
    );
    const del = await fetch(signed.url, { method: "DELETE" });

    return json({ ok: del.ok, status: del.status });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});