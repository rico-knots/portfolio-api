import type { Blogpost, CreateBlogpost } from "../types/blogposts";
import { csrfFetch } from "./csrf";

// get list
export async function fetchBlogposts(
	signal?: AbortSignal,
): Promise<Blogpost[]> {
	const res = await fetch("/api/blogposts", { signal });
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// get by id
export async function fetchBlogpost(
	id: number,
	signal?: AbortSignal,
): Promise<Blogpost> {
	const res = await fetch(`/api/blogposts/${id}`, { signal });
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// create
export async function createBlogpost(
	blogpost: CreateBlogpost,
): Promise<Blogpost> {
	const res = await csrfFetch("/api/blogposts", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify(blogpost),
	});
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// update
export async function updateBlogpost(
	id: number,
	blogpost: Blogpost,
): Promise<void> {
	const res = await csrfFetch(`/api/blogposts/${id}`, {
		method: "PUT",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify(blogpost),
	});
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
}

// delete
export async function deleteBlogpost(id: number): Promise<void> {
	const res = await csrfFetch(`/api/blogposts/${id}`, { method: "DELETE" });
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
}
