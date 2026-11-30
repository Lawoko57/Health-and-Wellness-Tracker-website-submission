const appBase = document.getElementById('root')?.dataset.appBase ?? '';

export async function request(action, { method = 'GET', body, csrfToken, query } = {}) {
  const headers = { Accept: 'application/json' };
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  if (csrfToken) headers['X-CSRF-Token'] = csrfToken;

  const search = new URLSearchParams(query || {}).toString();
  const response = await fetch(
    `${appBase}/api.php?action=${encodeURIComponent(action)}${search ? `&${search}` : ''}`,
    {
      method,
      headers,
      credentials: 'same-origin',
      body: body === undefined ? undefined : JSON.stringify(body),
    },
  );
  const responseText = await response.text();
  let result;
  try {
    result = JSON.parse(responseText);
  } catch {
    throw new Error(responseText.trim() || 'The server returned an invalid response.');
  }
  if (!response.ok) {
    const error = new Error(result.error || 'The request could not be completed.');
    error.status = response.status;
    throw error;
  }
  return result;
}

export function appUrl(path) {
  return `${appBase}/${path}`;
}
