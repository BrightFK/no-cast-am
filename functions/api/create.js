export async function onRequestPost({ request, env }) {
  try {
    const body = await request.json();
    const code = body.code;
    if (!code || typeof code !== "string" || code.length > 30000) {
      return Response.json({ error: "bad code" }, { status: 400 });
    }
    const chars = "abcdefghjkmnpqrstuvwxyz23456789";
    let short = "";
    for (let attempt = 0; attempt < 8; attempt++) {
      short = "";
      for (let i = 0; i < 6; i++) {
        short += chars[Math.floor(Math.random() * chars.length)];
      }
      const existing = await env.LINKS.get(short);
      if (!existing) break;
      short = "";
    }
    if (!short) {
      return Response.json({ error: "try again" }, { status: 500 });
    }
    await env.LINKS.put(short, code);
    const origin = new URL(request.url).origin;
    return Response.json({ url: origin + "/r/" + short });
  } catch (e) {
    return Response.json({ error: "server error" }, { status: 500 });
  }
}
