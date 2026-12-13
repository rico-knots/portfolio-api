import { useEffect, useState, type SubmitEvent } from "react";
import { useAuth } from "../context/AuthContext";
import { Link } from "react-router";
import { type Project } from "../types/projects";
import { fetchProjects, createProject } from "../api/projects";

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
				{project.img && (
					<img
						src={
							project.img.startsWith("http")
								? project.img
								: `/assets/${project.img}`
						}
						alt={project.title}
					/>
				)}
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

	const { isAdmin } = useAuth();
	const [creating, setCreating] = useState(false);
	const [form, setForm] = useState({
		title: "",
		description: "",
		tags: "",
		img: "",
		gitHubUrl: "",
	});
	const [actionError, setActionError] = useState("");
	const [actionSuccess, setActionSuccess] = useState("");

	const handleCreate = async (e: SubmitEvent) => {
		e.preventDefault();
		setActionError("");
		setActionSuccess("");

		const payload = {
			title: form.title,
			description: form.description,
			tags: form.tags
				.split(",")
				.map((t) => t.trim())
				.filter(Boolean),
			img: form.img,
			gitHubUrl: form.gitHubUrl,
			date: new Date(Date.now()),
		};

		try {
			await createProject(payload);
			setActionSuccess("Project toegevoegd.");
			setForm({
				title: "",
				description: "",
				tags: "",
				img: "",
				gitHubUrl: "",
			});
			setCreating(false);

			const data = await fetchProjects();
			setProjects(data);
		} catch (err) {
			if (err instanceof Error && err.message === "HTTP 401") {
				setActionError("Je moet ingelogd zijn.");
			} else if (err instanceof Error && err.message === "HTTP 403") {
				setActionError(
					"Je hebt geen toestemming om projecten toe te voegen.",
				);
			} else {
				setActionError("Toevoegen mislukt.");
			}
		}
	};

	useEffect(() => {
		const controller = new AbortController();

		async function load() {
			try {
				const data = await fetchProjects();
				setProjects(data);
			} catch (err) {
				setError(err as Error);
			} finally {
				setLoading(false);
			}
		}

		load();
		return () => controller.abort();
	}, []);

	if (loading)
		return (
			<main>
				<p>Laden...</p>
			</main>
		);
	if (error)
		return (
			<main>
				<p>Projecten konden niet geladen worden.</p>
			</main>
		);

	const allTags = ["all", ...new Set(projects.flatMap((p) => p.tags))];

	const filtered =
		filter === "all"
			? projects
			: projects.filter((p) => p.tags.includes(filter));

	return (
		<main>
			<section id="projects">
				<div id="headers">
					<h2 id="name">Projecten</h2>
				</div>

				{projects.length === 0 ? (
					<div>Geen projecten.</div>
				) : (
					<>
						<div
							className="project-filters"
							role="group"
							aria-label="Filter projecten"
						>
							{allTags.map((cat) => (
								<button
									key={cat}
									className={`filter-chip ${filter === cat ? "active" : ""}`}
									onClick={() => setFilter(cat)}
								>
									{cat}
								</button>
							))}
						</div>

						<div id="project-list">
							{filtered.map((project) => (
								<Link
									key={project.id}
									to={`/projecten/${project.id}`}
									className="project-link-card"
								>
									<ProjectCard project={project} />
								</Link>
							))}
						</div>
					</>
				)}

				{isAdmin && (
					<div className="create-section">
						{creating ? (
							<form onSubmit={handleCreate} className="edit-form">
								<h2>Nieuw project</h2>

								<label htmlFor="new-title">Titel</label>
								<input
									id="new-title"
									value={form.title}
									onChange={(e) =>
										setForm({
											...form,
											title: e.target.value,
										})
									}
									required
								/>

								<label htmlFor="new-desc">Beschrijving</label>
								<textarea
									id="new-desc"
									value={form.description}
									onChange={(e) =>
										setForm({
											...form,
											description: e.target.value,
										})
									}
									required
								/>

								<label htmlFor="new-tags">
									Tags (komma-gescheiden)
								</label>
								<input
									id="new-tags"
									value={form.tags}
									onChange={(e) =>
										setForm({
											...form,
											tags: e.target.value,
										})
									}
								/>

								<label htmlFor="new-img">Afbeelding</label>
								<input
									id="new-img"
									value={form.img}
									onChange={(e) =>
										setForm({
											...form,
											img: e.target.value,
										})
									}
								/>

								<label htmlFor="new-url">GitHub URL</label>
								<input
									id="new-url"
									value={form.gitHubUrl}
									onChange={(e) =>
										setForm({
											...form,
											gitHubUrl: e.target.value,
										})
									}
								/>

								<div className="form-actions">
									<button type="submit" className="btn-save">
										Toevoegen
									</button>
									<button
										type="button"
										className="btn-cancel"
										onClick={() => setCreating(false)}
									>
										Annuleren
									</button>
								</div>

								{actionError && (
									<p className="form-error">{actionError}</p>
								)}
							</form>
						) : (
							<button
								className="btn-add"
								onClick={() => setCreating(true)}
							>
								+ Nieuw project
							</button>
						)}

						{actionSuccess && (
							<p className="form-success">{actionSuccess}</p>
						)}
					</div>
				)}
			</section>
		</main>
	);
}

export default Projects;
