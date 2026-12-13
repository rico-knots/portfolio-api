import { useState, type SubmitEvent } from "react";
import { useNavigate } from "react-router";
import { useAuth } from "../context/AuthContext";

function Login() {
	const { login, register } = useAuth();
	const navigate = useNavigate();
	const [mode, setMode] = useState<"login" | "register">("login");
	const [email, setEmail] = useState("");
	const [password, setPassword] = useState("");
	const [error, setError] = useState("");
	const [success, setSuccess] = useState("");

	const handleSubmit = async (e: SubmitEvent) => {
		e.preventDefault();
		setError("");
		setSuccess("");

		try {
			if (mode === "login") {
				await login(email, password);
				setSuccess("Ingelogd!");
			} else {
				await register(email, password);
				setSuccess("Account aangemaakt!");
			}
			setTimeout(() => navigate("/"), 800);
		} catch (err) {
			setError(
				err instanceof Error ? err.message : "Something went wrong",
			);
		}
	};

	return (
		<main>
			<section className="auth">
				<h2>{mode === "login" ? "Inloggen" : "Registreren"}</h2>

				<form onSubmit={handleSubmit}>
					<label htmlFor="email">Email</label>
					<input
						id="email"
						type="email"
						value={email}
						onChange={(e) => setEmail(e.target.value)}
						required
					/>

					<label htmlFor="password">Wachtwoord</label>
					<input
						id="password"
						type="password"
						value={password}
						onChange={(e) => setPassword(e.target.value)}
						required
					/>

					<button type="submit">
						{mode === "login" ? "Inloggen" : "Registreren"}
					</button>
				</form>

				{error && <p className="form-error">{error}</p>}
				{success && <p className="form-success">{success}</p>}

				<button
					type="button"
					className="toggle-mode"
					onClick={() => {
						setMode(mode === "login" ? "register" : "login");
						setError("");
						setSuccess("");
					}}
				>
					{mode === "login"
						? "Account aanmaken"
						: "Al een account? Inloggen"}
				</button>
			</section>
		</main>
	);
}

export default Login;
