import { useState, type SubmitEvent } from "react";

function ContactSection() {
	const [form, setForm] = useState({ fname: "", lname: "", subject: "" });

	const handleChange = (
		e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>,
	) => {
		setForm({ ...form, [e.target.name]: e.target.value });
	};

	const handleSubmit = (e: SubmitEvent) => {
		e.preventDefault();
		// send to backend / email service
		console.log(form);
	};

	return (
		<section className="contact">
			<h3>Contact</h3>
			<div className="container">
				<form onSubmit={handleSubmit}>
					<label htmlFor="fname">First Name</label>
					<input
						type="text"
						id="fname"
						name="fname"
						placeholder="Your name.."
						required
						value={form.fname}
						onChange={handleChange}
					/>

					<label htmlFor="lname">Last Name</label>
					<input
						type="text"
						id="lname"
						name="lname"
						placeholder="Your last name.."
						required
						value={form.lname}
						onChange={handleChange}
					/>

					<label htmlFor="subject">Subject</label>
					<textarea
						id="subject"
						name="subject"
						placeholder="Write something.."
						spellCheck
						required
						value={form.subject}
						onChange={handleChange}
					/>

					<input type="submit" value="Submit" />
				</form>
			</div>
		</section>
	);
}

export default ContactSection;
