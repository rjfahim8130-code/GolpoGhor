// Supabase Edge Function: create-upload-url
// Secrets: R2_ACCESS_KEY, R2_SECRET_KEY, R2_ACCOUNT_ID, R2_BUCKET, R2_PUBLIC_BASE_URL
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

const ALLOWED_CONTENT_TYPES = [
  "image/jpeg",
  "image/png",
  "image/webp",
  "video/mp4",
  "video/quicktime",
  "application/octet-stream",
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
      error: userErr,
    } = await supabase.auth.getUser();
    if (userErr || !user) return json({ error: "unauthorized" }, 401);

    const body = await req.json();
    const path = String(body.path || "");
    const contentType = String(body.contentType || "application/octet-stream");

    // --- Path validation (simplified & strict) ---
    if (!path || path.includes("..") || path.startsWith("/")) {
      return json({ error: "invalid_path" }, 400);
    }
    if (!path.includes(`/${user.id}/`)) {
      return json({ error: "forbidden_path" }, 403);
    }
    if (!ALLOWED_FOLDERS.some((p) => path.startsWith(p))) {
      return json({ error: "invalid_folder" }, 400);
    }
    if (!ALLOWED_CONTENT_TYPES.includes(contentType)) {
      return json({ error: "invalid_content_type" }, 400);
    }

    const accountId = Deno.env.get("R2_ACCOUNT_ID")!;
    const accessKey = Deno.env.get("R2_ACCESS_KEY")!;
    const secretKey = Deno.env.get("R2_SECRET_KEY")!;
    const bucket = Deno.env.get("R2_BUCKET") || "golpoghor";
    const publicBase = Deno.env.get("R2_PUBLIC_BASE_URL") || "";

    const client = new AwsClient({
      accessKeyId: accessKey,
      secretAccessKey: secretKey,
      region: "auto",
      service: "s3",
    });

    const endpoint =
      `https://${accountId}.r2.cloudflarestorage.com/${bucket}/${path}`;

    // Presign PUT for 10 minutes
    const signed = await client.sign(
      new Request(endpoint, {
        method: "PUT",
        headers: { "Content-Type": contentType },
      }),
      { aws: { signQuery: true } },
    );

    const uploadUrl = signed.url;
    const publicUrl = publicBase
      ? `${publicBase.replace(/\/$/, "")}/${path}`
      : "";

    return json({ uploadUrl, publicUrl, path });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
