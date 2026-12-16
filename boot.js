// Keep the engine below the Pages per-file limit.
const nativeFetch = window.fetch.bind(window)
window.fetch = async (input, options) => {
  const url = new URL(input.url || input, location.href)
  if (url.origin !== location.origin || !url.pathname.endsWith('/index.wasm'))
    return nativeFetch(input, options)
  url.pathname += '.gz'
  const response = await nativeFetch(url, options)
  if (!response.ok) return response
  const body = response.headers.get('content-encoding') === 'gzip'
    ? response.body : response.body.pipeThrough(new DecompressionStream('gzip'))
  return new Response(body, {headers: {'Content-Type':'application/wasm'}})
}
