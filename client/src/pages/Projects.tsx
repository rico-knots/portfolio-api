// pages/Projecten.tsx
import { useEffect, useState } from "react";
import { type Project } from "../types/Project";

const categories = ["all", "backend", "frontend", "fullstack"];

function ProjectCard({ project }: { project: Project }) {
	return (
		<div className="project">
			<div className="project-header">
				<h2 className="project-title">{project.title}</h2>
				{project.gitHubUrl && (
					<a
						href={project.gitHubUrl}
						target="_blank"
						className="project-link"
					>
						<i className="fa-brands fa-github" />
					</a>
				)}
			</div>
			<div className="content">
				<img src={project.img} alt={project.title} />
				<p className="project-desc">{project.description}</p>
			</div>
			<div className="project-tags">
				{project.tags.map((t) => (
					<span key={t} className="tag">
						{t}
					</span>
				))}
			</div>
		</div>
	);
}

function Projects() {
	const [filter, setFilter] = useState("all");
	const [projects, setProjects] = useState<Project[]>([]);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState<Error | null>(null);

	useEffect(() => {
		const controller = new AbortController();

		async function fetchProjects() {
			try {
				const res = await fetch("/api/projects", {
					signal: controller.signal,
				});

				if (!res.ok) throw new Error(`HTTP ${res.status}`);
				const data = (await res.json()) as Project[];
				setProjects(data);
			} catch (err) {
				if (err instanceof DOMException && err.name === "AbortError")
					return;
				setError(err as Error);
			} finally {
				setLoading(false);
			}
		}

		fetchProjects();

		return () => controller.abort();
	}, []);

	const filtered =
		filter === "all"
			? projects
			: projects.filter((p) => p.category === filter);

	return (
		<main>
			<section id="projects">
				<div id="headers">
					<h2 id="name">Projecten</h2>
				</div>

				<div
					className="project-filters"
					role="group"
					aria-label="Filter projecten"
				>
					{categories.map((cat) => (
						<button
							key={cat}
							className={filter === cat ? "active" : ""}
							onClick={() => setFilter(cat)}
						>
							{cat}
						</button>
					))}
				</div>

				<div id="project-list">
					{filtered.map((project) => (
						<ProjectCard key={project.title} project={project} />
					))}
				</div>
			</section>
		</main>
	);
}

export default Projects;
