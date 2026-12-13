import { NavLink } from "react-router";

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
				</ul>
			</nav>
		</header>
	);
}

export default Navbar;
