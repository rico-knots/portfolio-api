import type { CreateProject, Project } from "../types/projects";
import { csrfFetch } from "./csrf";

// get list
export async function fetchProjects(signal?: AbortSignal): Promise<Project[]> {
	const res = await fetch("/api/projects", { signal });
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// get by id
export async function fetchProject(
	id: number,
	signal?: AbortSignal,
): Promise<Project> {
	const res = await fetch(`/api/projects/${id}`, { signal });
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// create
export async function createProject(project: CreateProject): Promise<Project> {
	const res = await csrfFetch("/api/projects", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify(project),
	});

	if (!res.ok) throw new Error(`HTTP ${res.status}`);
	return res.json();
}

// update
export async function updateProject(
	id: number,
	project: Project,
): Promise<void> {
	const res = await csrfFetch(`/api/projects/${id}`, {
		method: "PUT",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify(project),
	});
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
}

// delete
export async function deleteProject(id: number): Promise<void> {
	const res = await csrfFetch(`/api/projects/${id}`, {
		method: "DELETE",
		headers: { "Content-Type": "application/json" },
	});
	if (!res.ok) throw new Error(`HTTP ${res.status}`);
}
