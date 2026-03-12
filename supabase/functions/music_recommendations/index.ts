import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

function cors(req: Request) {
  return {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Access-Control-Allow-Headers":
      req.headers.get("Access-Control-Request-Headers") ??
      "authorization, x-client-info, apikey, content-type",
  };
}

type Body = { mood?: number; limit?: number };

function moodToTerm(mood: number): string {
  switch (mood) {
    case 1:
      return "calm ambient relaxation";
    case 2:
      return "chill relaxing piano";
    case 3:
      return "lofi study beats";
    case 4:
      return "happy uplifting acoustic";
    case 5:
      return "upbeat pop dance";
    default:
      return "lofi chill";
  }
}

serve(async (req: Request) => {
  const corsHeaders = cors(req);

  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = (await req.json().catch(() => ({}))) as Body;
    const moodRaw = Number(body.mood ?? 3);
    const mood = Math.min(5, Math.max(1, moodRaw));
    const limit = Math.min(25, Math.max(1, Number(body.limit ?? 12)));

    const term = moodToTerm(mood);

    const url = new URL("https://itunes.apple.com/search");
    url.searchParams.set("term", term);
    url.searchParams.set("media", "music");
    url.searchParams.set("entity", "song");
    url.searchParams.set("limit", String(limit));

    const res = await fetch(url.toString());
    if (!res.ok) {
      return new Response(JSON.stringify({ error: await res.text() }), {
        status: res.status,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const json = await res.json();

    const tracks = (json.results ?? [])
      .map((t: any) => {
        const img = (t.artworkUrl100 ?? "").toString().replace("http://", "https://");
        return {
          id: t.trackId,
          name: t.trackName,
          artists: t.artistName,
          preview_url: t.previewUrl,      // 30s preview
          image: img,                      // force https (anti mixed content)
          url: t.trackViewUrl,
        };
      })
      .filter((t: any) => !!t.preview_url);

    return new Response(JSON.stringify({ mood, term, tracks }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});