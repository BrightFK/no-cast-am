export async function onRequestGet({ params, env, request }) {
  const payload = await env.LINKS.get(params.code);
  if (!payload) {
    return new Response("This trap link was not found. It may have expired.", {
      status: 404,
      headers: { "content-type": "text/plain" },
    });
  }
  const origin = new URL(request.url).origin;
  return Response.redirect(origin + "/#/r?d=" + encodeURIComponent(payload), 302);
}