export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const headers = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, HEAD, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type",
      "Cache-Control": "public, max-age=300",
      "X-Content-Type-Options": "nosniff",
    };

    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers });
    }
    if (request.method !== "GET" && request.method !== "HEAD") {
      return new Response("Method not allowed", { status: 405, headers });
    }

    let objectKey;
    let contentType;
    if (url.pathname === "/v1/manifest") {
      objectKey = "manifest.json";
      contentType = "application/json; charset=utf-8";
    } else if (url.pathname === "/v1/model") {
      objectKey = "model.tflite";
      contentType = "application/octet-stream";
    } else {
      return new Response("Not found", { status: 404, headers });
    }

    const object = await env.MODEL_BUCKET.get(objectKey);
    if (!object) {
      return new Response("Model not published", { status: 404, headers });
    }
    headers["Content-Type"] = contentType;
    headers["ETag"] = object.httpEtag;
    headers["Cache-Control"] = url.pathname.endsWith("manifest")
      ? "public, max-age=60"
      : "public, max-age=31536000, immutable";
    return new Response(request.method === "HEAD" ? null : object.body, {
      headers,
    });
  },
};
