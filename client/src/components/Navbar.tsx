import { NavLink, Link } from "react-router";
import { useAuth } from "../context/AuthContext";

interface NavLinkItem {
	label: string;
	path: string;
}

const links: NavLinkItem[] = [
	{ label: "Home", path: "/" },
	{ label: "Projecten", path: "/projecten" },
	{ label: "Blog", path: "/blog" },
];

function Navbar() {
	const { user, logout } = useAuth();

	return (
		<header>
			<nav>
				<ul>
					{links.map((link) => (
						<li key={link.path}>
							<NavLink
								to={link.path}
								className={({ isActive }) =>
									isActive ? "active-page" : ""
								}
							>
								{link.label}
							</NavLink>
						</li>
					))}

					<li>
						{user ? (
							<button className="logout-btn" onClick={logout}>
								Uitloggen
							</button>
						) : (
							<Link to="/login">Inloggen</Link>
						)}
					</li>
				</ul>
			</nav>
		</header>
	);
}

export default Navbar;
