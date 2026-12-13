import { useEffect, useState, type SubmitEvent } from "react";
import { Link } from "react-router";
import { useAuth } from "../context/AuthContext";
import type { Blogpost } from "../types/blogposts";
import { fetchBlogposts, createBlogpost } from "../api/blogposts";

function Blog() {
	const [posts, setPosts] = useState<Blogpost[]>([]);
	const [loading, setLoading] = useState(true);
	const [error, setError] = useState<Error | null>(null);

	const { isAdmin } = useAuth();
	const [creating, setCreating] = useState(false);
	const [form, setForm] = useState({
		title: "",
		content: "",
		publishedAt: "",
	});
	const [actionError, setActionError] = useState("");
	const [actionSuccess, setActionSuccess] = useState("");

	const handleCreate = async (e: SubmitEvent) => {
		e.preventDefault();
		setActionError("");
		setActionSuccess("");

		const payload = {
			title: form.title,
			content: form.content,
			publishedAt: form.publishedAt || new Date().toISOString(),
		};

		try {
			await createBlogpost(payload);
			setActionSuccess("Blogpost toegevoegd.");
			setForm({ title: "", content: "", publishedAt: "" });
			setCreating(false);

			const data = await fetchBlogposts();
			setPosts(data);
		} catch (err) {
			if (err instanceof Error && err.message === "HTTP 401") {
				setActionError("Je moet ingelogd zijn.");
			} else if (err instanceof Error && err.message === "HTTP 403") {
				setActionError(
					"Je hebt geen toestemming om blogposts toe te voegen.",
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
				const data = await fetchBlogposts();
				setPosts(data);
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
				<p>Laad...</p>
			</main>
		);
	if (error)
		return (
			<main>
				<p>Blogposts konden niet geladen worden.</p>
			</main>
		);

	return (
		<main>
			<section id="blog">
				<div id="headers">
					<h2 id="name">Blog</h2>
				</div>

				{posts.length === 0 ? (
					<div>Geen posts.</div>
				) : (
					<div id="blog-list">
						{posts.map((post) => (
							<Link
								key={post.id}
								to={`/blog/${post.id}`}
								className="blog-post-link"
							>
								<article className="blog-post">
									<h3>{post.title}</h3>
									<time dateTime={post.publishedAt}>
										{new Date(
											post.publishedAt,
										).toLocaleDateString("nl-NL", {
											day: "numeric",
											month: "long",
											year: "numeric",
										})}
									</time>
									<p>{post.content}</p>
								</article>
							</Link>
						))}
					</div>
				)}

				{isAdmin && (
					<div className="create-section">
						{creating ? (
							<form onSubmit={handleCreate} className="edit-form">
								<h2>Nieuwe blogpost</h2>

								<label htmlFor="new-bp-title">Titel</label>
								<input
									id="new-bp-title"
									value={form.title}
									onChange={(e) =>
										setForm({
											...form,
											title: e.target.value,
										})
									}
									required
								/>

								<label htmlFor="new-bp-content">Inhoud</label>
								<textarea
									id="new-bp-content"
									value={form.content}
									onChange={(e) =>
										setForm({
											...form,
											content: e.target.value,
										})
									}
									required
								/>

								<label htmlFor="new-bp-date">
									Datum (optioneel)
								</label>
								<input
									id="new-bp-date"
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
								+ Nieuwe blogpost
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

export default Blog;
