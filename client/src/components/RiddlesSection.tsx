import { useEffect, useState } from "react";

function RiddlesSection() {
	const [riddle, setRiddle] = useState("");
	const [input, setInput] = useState("");

	const api_url = "https://riddles-api-eight.vercel.app/";
	const categories = ["funny", "math", "logic", "mystery", "science"];
	const [answer, setAnswer] = useState<string | undefined>(undefined);

	const random_cat = () =>
		categories[Math.floor(Math.random() * categories.length)];

	const handleNewRiddle = () => {
		setRiddle("Nieuwe riddle laden...");
		setInput("");

		fetch(`${api_url}${random_cat()}`)
			.then((res) => res.json())
			.then((data) => {
				setRiddle(data.riddle);
				setAnswer(data.answer);
			})
			.catch(() => {
				setRiddle("Kon geen riddle laden :(");
			});
	};

	const handleSubmit = () => {
		if (!answer) return;
		const correct =
			input.trim().toLowerCase() === answer.trim().toLowerCase();
		alert(`Je hebt het ${correct ? "goed!" : "fout :("}`);
		if (correct) {
			setAnswer(undefined);
			handleNewRiddle();
		}
	};

	useEffect(() => {
		handleNewRiddle();
	}, []);

	return (
		<section id="riddles">
			<h3>Riddles</h3>
			<div className="riddle-title">{riddle}</div>
			<input
				type="text"
				className="riddle-input"
				value={input}
				onChange={(e) => setInput(e.target.value)}
			/>
			<button className="submit_riddle" onClick={handleSubmit}>
				Submit
			</button>
			<button className="new_riddle" onClick={handleNewRiddle}>
				New Riddle
			</button>
		</section>
	);
}

export default RiddlesSection;
