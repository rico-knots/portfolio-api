import { useEffect, useState, type SubmitEvent } from "react";
import { useParams, Link, useNavigate } from "react-router";
import { deleteProject, fetchProject, updateProject } from "../api/projects";
import { useAuth } from "../context/AuthContext";
import type { Project } from "../types/projects";
import NotFound from "./NotFound";

function ProjectDetail() {
	const { id } = useParams();
	const navigate = useNavigate();
	const { isAdmin } = useAuth();

	const [project, setProject] = useState<Project | null>(null);
	const [error, setError] = useState<Error | null>(null);
	const [editing, setEditing] = useState(false);
	const [form, setForm] = useState({
		title: "",
		description: "",
		tags: "",
		img: "",
		gitHubUrl: "",
	});
	const [actionError, setActionError] = useState("");
	const [actionSuccess, setActionSuccess] = useState("");

	useEffect(() => {
		const controller = new AbortController();

		async function load() {
			try {
				const data = await fetchProject(Number(id), controller.signal);
				setProject(data);
			} catch (err) {
				if (err instanceof DOMException && err.name === "AbortError")
					return;
				setError(err as Error);
			}
		}

		load();
		return () => controller.abort();
	}, [id]);

	if (error) return <NotFound />;
	if (!project)
		return (
			<main>
				<p>Laad...</p>
			</main>
		);

	const startEditing = () => {
		if (!project) return;
		setForm({
			title: project.title,
			description: project.description,
			tags: project.tags.join(", "),
			img: project.img,
			gitHubUrl: project.gitHubUrl ?? "",
		});
		setActionError("");
		setActionSuccess("");
		setEditing(true);
	};

	const handleSave = async (e: SubmitEvent) => {
		e.preventDefault();
		setActionError("");

		const payload = {
			...form,
			tags: form.tags
				.split(",")
				.map((t) => t.trim())
				.filter(Boolean),
			id: Number(id),
			date: new Date(Date.now()).toString(),
		};

		try {
			await updateProject(Number(id), payload);
			setActionSuccess("Wijzigingen opgeslagen.");
			setEditing(false);
			const updated = await fetchProject(Number(id));
			setProject(updated);
		} catch (err) {
			if (err instanceof Error && err.message === "HTTP 401") {
				setActionError("Je moet ingelogd zijn.");
			} else if (err instanceof Error && err.message === "HTTP 403") {
				setActionError("Je hebt geen toestemming om dit te wijzigen.");
			} else {
				setActionError("Opslaan mislukt.");
			}
		}
	};

	const handleDelete = async () => {
		if (!confirm("Weet je zeker dat je dit project wilt verwijderen?"))
			return;
		setActionError("");

		try {
			await deleteProject(Number(id));
			navigate("/projecten");
		} catch (err) {
			if (err instanceof Error && err.message === "HTTP 401") {
				setActionError("Je moet ingelogd zijn.");
			} else if (err instanceof Error && err.message === "HTTP 403") {
				setActionError(
					"Je hebt geen toestemming om dit te verwijderen.",
				);
			} else {
				setActionError("Verwijderen mislukt.");
			}
		}
	};

	if (error)
		return (
			<main>
				<p>Niet gevonden.</p>
			</main>
		);
	if (!project)
		return (
			<main>
				<p>Laad...</p>
			</main>
		);

	return (
		<main>
			<div className="project-detail">
				<Link to="/projecten" className="back-link">
					← Terug naar projecten
				</Link>

				{editing ? (
					<form onSubmit={handleSave} className="edit-form">
						<h2>Bewerken</h2>

						<label htmlFor="title">Titel</label>
						<input
							id="title"
							value={form.title}
							onChange={(e) =>
								setForm({ ...form, title: e.target.value })
							}
							required
						/>

						<label htmlFor="description">Beschrijving</label>
						<textarea
							id="description"
							value={form.description}
							onChange={(e) =>
								setForm({
									...form,
									description: e.target.value,
								})
							}
							required
						/>

						<label htmlFor="tags">Tags (komma-gescheiden)</label>
						<input
							id="tags"
							value={form.tags}
							onChange={(e) =>
								setForm({ ...form, tags: e.target.value })
							}
						/>

						<label htmlFor="img">Afbeelding</label>
						<input
							id="img"
							value={form.img}
							onChange={(e) =>
								setForm({ ...form, img: e.target.value })
							}
						/>

						<label htmlFor="gitHubUrl">GitHub URL</label>
						<input
							id="gitHubUrl"
							value={form.gitHubUrl}
							onChange={(e) =>
								setForm({ ...form, gitHubUrl: e.target.value })
							}
						/>

						<div className="form-actions">
							<button type="submit" className="btn-save">
								Opslaan
							</button>
							<button
								type="button"
								className="btn-cancel"
								onClick={() => setEditing(false)}
							>
								Annuleren
							</button>
						</div>

						{actionError && (
							<p className="form-error">{actionError}</p>
						)}
					</form>
				) : (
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
							<p
								className="project-desc"
								dangerouslySetInnerHTML={{
									__html: project.description,
								}}
							/>
						</div>

						<div className="project-tags">
							{project.tags.map((t) => (
								<span key={t} className="tag">
									{t}
								</span>
							))}
						</div>

						{isAdmin && (
							<div className="admin-actions">
								<button onClick={startEditing}>Bewerken</button>
								<button
									className="btn-delete"
									onClick={handleDelete}
								>
									Verwijderen
								</button>
							</div>
						)}

						{actionError && (
							<p className="form-error">{actionError}</p>
						)}
						{actionSuccess && (
							<p className="form-success">{actionSuccess}</p>
						)}
					</div>
				)}
			</div>
		</main>
	);
}

export default ProjectDetail;
