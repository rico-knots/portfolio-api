import AboutSection from "../components/AboutSection.tsx";
import SkillsSection from "../components/SkillsSection.tsx";
import RiddlesSection from "../components/RiddlesSection.tsx";
import ContactSection from "../components/ContactSection.tsx";

function Home() {
	return (
		<main>
			<AboutSection />
			<SkillsSection />
			<RiddlesSection />
			<ContactSection />
		</main>
	);
}

export default Home;
