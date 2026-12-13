import { BrowserRouter, Routes, Route } from "react-router";
import Layout from "./components/Layout";
import HomePage from "./pages/Home";
import ProjectPage from "./pages/Projects";
import BlogpostsPage from "./pages/Blogposts";

export default function App() {
	return (
		<BrowserRouter>
			<Routes>
				<Route element={<Layout />}>
					<Route index element={<HomePage />} />
					<Route path="projecten" element={<ProjectPage />} />
					<Route path="blog" element={<BlogpostsPage />} />

					{/* <Route path="*" element={<NotFoundPage />} /> */}
				</Route>
			</Routes>
		</BrowserRouter>
	);
}

/**
 * <Route index element={<HomePage />} />
					<Route path="projects" element={<ProjectsPage />} />
					{/* <Route
						path="projects/:id"
						element={<ProjectDetailPage />}
					/>
					<Route path="*" element={<NotFoundPage />} />
 */
