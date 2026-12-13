export async function csrfFetch(url: string, options: RequestInit) {
	const res = await fetch("/api/auth/csrf");
	if (!res.ok) throw new Error("Could not get CSRF token");
	const { token } = (await res.json()) as { token: string };

	const headers = new Headers(options.headers);
	headers.set("X-CSRF-TOKEN", token);
	return fetch(url, { ...options, headers });
}
