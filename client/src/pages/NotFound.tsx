import { Link } from "react-router";

function NotFound() {
	return (
		<div className="not-found">
			<h1>404</h1>
			<p>
				<b>page not found</b>
			</p>
			<Link to="/">← Terug naar home</Link>
		</div>
	);
}

export default NotFound;
