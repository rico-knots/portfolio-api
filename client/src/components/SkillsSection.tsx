interface Skill {
	icon?: string; // FontAwesome class
	label: string;
	badge?: string; // for text badges like "Kt", "C", "TS"
	note?: string; // e.g. "(basics)"
}

const backend: Skill[] = [
	{ icon: "fa-brands fa-node-js", label: "Node.js" },
	{ icon: "fa-brands fa-python", label: "Python" },
	{ icon: "fa-brands fa-golang", label: "Go" },
	{ icon: "fa-brands fa-java", label: "Java" },
	{ badge: "Kt", label: "Kotlin" },
	{ badge: "C", label: "C" },
];

const frontend: Skill[] = [
	{ icon: "fa-brands fa-js", label: "JavaScript" },
	{ icon: "fa-brands fa-typescript", label: "TypeScript" },
	{ icon: "fa-brands fa-react", label: "React", note: "(basics)" },
	{ icon: "fa-brands fa-html5", label: "HTML" },
	{ icon: "fa-brands fa-css3-alt", label: "CSS" },
];

const tools: Skill[] = [
	{ icon: "fa-brands fa-linux", label: "Arch Linux" },
	{ icon: "fa-solid fa-terminal", label: "Unix CLI" },
	{ icon: "fa-brands fa-git-alt", label: "Git" },
];

function SkillList({ items }: { items: Skill[] }) {
	return (
		<ul className="skill-list">
			{items.map((skill) => (
				<li key={skill.label}>
					{skill.icon && <i className={skill.icon} />}
					{skill.badge && (
						<span className="skill-badge">{skill.badge}</span>
					)}
					{skill.label}
					{skill.note && <small>{skill.note}</small>}
				</li>
			))}
		</ul>
	);
}

function SkillsSection() {
	return (
		<section id="skills">
			<h3>Skills</h3>
			<p className="skills-intro">
				Mijn voorkeur ligt bij <b>backend</b>, maar ik werk ook graag
				aan de frontend.
			</p>
			<h4>Backend &amp; systems</h4>
			<SkillList items={backend} />
			<h4>Frontend</h4>
			<SkillList items={frontend} />
			<h4>Tools &amp; omgeving</h4>
			<SkillList items={tools} />
		</section>
	);
}

export default SkillsSection;
