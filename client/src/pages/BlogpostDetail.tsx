import { useEffect, useState, type SubmitEvent } from "react";
import { useParams, Link, useNavigate } from "react-router";
import {
	fetchBlogpost,
	updateBlogpost,
	deleteBlogpost,
} from "../api/blogposts";
import { useAuth } from "../context/AuthContext";
import type { Blogpost } from "../types/blogposts";
import NotFound from "./NotFound";

function BlogPostDetail() {
	const { id } = useParams();
	const navigate = useNavigate();
	const { isAdmin } = useAuth();

	const [post, setPost] = useState<Blogpost | null>(null);
	const [error, setError] = useState<Error | null>(null);
	const [editing, setEditing] = useState(false);
	const [form, setForm] = useState({
		title: "",
		content: "",
		publishedAt: "",
	});
	const [actionError, setActionError] = useState("");
	const [actionSuccess, setActionSuccess] = useState("");

	useEffect(() => {
		const controller = new AbortController();

		async function load() {
			try {
				const data = await fetchBlogpost(Number(id), controller.signal);
				setPost(data);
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
	if (!post)
		return (
			<main>
				<p>Laad...</p>
			</main>
		);

	const startEditing = () => {
		setForm({
			title: post.title,
			content: post.content,
			publishedAt: post.publishedAt.slice(0, 10),
		});
		setActionError("");
		setActionSuccess("");
		setEditing(true);
	};

	const handleSave = async (e: SubmitEvent) => {
		e.preventDefault();
		setActionError("");

		const payload = {
			title: form.title,
			content: form.content,
			publishedAt: form.publishedAt
				? new Date(form.publishedAt).toISOString()
				: post.publishedAt,
			id: Number(id),
		};

		try {
			await updateBlogpost(Number(id), payload);
			setActionSuccess("Wijzigingen opgeslagen.");
			setEditing(false);
			const updated = await fetchBlogpost(Number(id));
			setPost(updated);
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
		if (!confirm("Weet je zeker dat je deze blogpost wilt verwijderen?"))
			return;
		setActionError("");

		try {
			await deleteBlogpost(Number(id));
			navigate("/blog");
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

	return (
		<main>
			<div className="blog-post-detail">
				<Link to="/blog" className="back-link">
					← Terug naar blog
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

						<label htmlFor="content">Inhoud</label>
						<textarea
							id="content"
							value={form.content}
							onChange={(e) =>
								setForm({ ...form, content: e.target.value })
							}
							required
						/>

						<label htmlFor="publishedAt">Datum</label>
						<input
							id="publishedAt"
							type="date"
							value={form.publishedAt}
							onChange={(e) =>
								setForm({
									...form,
									publishedAt: e.target.value,
								})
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
					<article>
						<h2>{post.title}</h2>
						<time dateTime={post.publishedAt}>
							{new Date(post.publishedAt).toLocaleDateString(
								"nl-NL",
								{
									day: "numeric",
									month: "long",
									year: "numeric",
								},
							)}
						</time>
						<div className="content">{post.content}</div>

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
					</article>
				)}
			</div>
		</main>
	);
}

export default BlogPostDetail;
