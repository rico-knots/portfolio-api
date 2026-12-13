function AboutSection() {
	return (
		<section id="about_me">
			<div id="headers">
				<h2 id="name">Enrico van Knotsenburg</h2>
				<h3 id="title">Software Developer</h3>
			</div>
			<div className="container">
				<p id="description">
					Hello there, ik ben een 19-jarige <b>programmeur</b> en{" "}
					<b>student</b> aan de Haagse Hogeschool Hbo-ICT. Begonnen
					met <b>javascript</b> in 2019 om discord bots te maken heb
					ik mijn passie gevonden voor coderen en heb sindsdien
					geëxperimenteerd met verschillende talen zoals python, java,
					kotlin, c en meer.
				</p>
				<img
					id="profile_picture"
					src="./assets/pfp.png"
					alt="profile foto"
				/>
			</div>
		</section>
	);
}

export default AboutSection;
