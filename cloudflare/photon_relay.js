// Relay mínimo para mantener Photon (photon.komoot.io) desde Render Free,
// cuyas IPs compartidas reciben ConnectionRefusedError(111).
//
// Despliegue:
// 1. En Cloudflare Dashboard → Workers & Pages → Create Worker.
// 2. Nombralo incluyendo "photon" (ej. rumbo-photon-relay) para que
//    tool/montevideo_api_proxy.py lo detecte automáticamente como Photon.
// 3. Pegá este archivo y desplegá.
// 4. En Render → Environment → RUMBO_GEOCODING_URL:
//    https://rumbo-photon-relay.<tu-subdominio>.workers.dev/api/

const PHOTON_UPSTREAM = "https://photon.komoot.io/api/";
const ALLOWED_PARAMS = new Set(["q", "limit", "bbox", "lat", "lon", "zoom"]);
const USER_AGENT = "RumboAPP/1.0 (+https://github.com/mewnite/RumboAPP)";

export default {
  async fetch(request) {
    if (request.method !== "GET") {
      return new Response(JSON.stringify({ error: "Method not allowed" }), {
        status: 405,
        headers: { "Content-Type": "application/json" },
      });
    }

    const incoming = new URL(request.url);
    const q = incoming.searchParams.get("q")?.trim() ?? "";
    if (!q) {
      return new Response(JSON.stringify({ error: "Missing query parameter q" }), {
        status: 400,
        headers: { "Content-Type": "application/json" },
      });
    }

    const target = new URL(PHOTON_UPSTREAM);
    for (const [key, value] of incoming.searchParams.entries()) {
      if (ALLOWED_PARAMS.has(key)) {
        target.searchParams.set(key, value);
      }
    }

    const upstream = await fetch(target.toString(), {
      headers: {
        Accept: "application/json",
        "User-Agent": USER_AGENT,
      },
      cf: {
        cacheTtl: 3600,
        cacheEverything: true,
      },
    });

    const body = await upstream.text();
    return new Response(body, {
      status: upstream.status,
      headers: {
        "Content-Type": upstream.headers.get("Content-Type") || "application/json",
        "Cache-Control": "public, max-age=3600",
      },
    });
  },
};
