import type { User } from "../types/auth";
import { csrfFetch } from "./csrf";

export async function login(email: string, password: string): Promise<void> {
	const res = await csrfFetch("/api/auth/login", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify({ email, password }),
	});
	if (!res.ok) throw new Error("Ongeldige inloggegevens.");
}

export async function register(email: string, password: string): Promise<void> {
	const res = await csrfFetch("/api/auth/register", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify({ email, password }),
	});
	if (!res.ok) {
		const data = await res.json().catch(() => null);
		throw new Error(data?.error ?? "Registratie mislukt.");
	}
}

export async function logout(): Promise<void> {
	const res = await csrfFetch("/api/auth/logout", { method: "POST" });
	if (!res.ok) throw new Error("Uitloggen mislukt.");
}

export async function fetchMe(): Promise<User | null> {
	const res = await fetch("/api/auth/me");
	if (res.status === 401) return null;
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}
