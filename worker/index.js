/**
 * Minimal Worker entry used only so Workers Builds has a deploy target.
 * Production traffic for this app is not served from this pilot Worker.
 */
export default {
  async fetch() {
    return new Response("qg-frontend-v2 CI pilot (not serving app traffic)", {
      status: 404,
    });
  },
};