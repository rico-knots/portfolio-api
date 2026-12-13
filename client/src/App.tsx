import { BrowserRouter, Routes, Route } from "react-router";
import Layout from "./components/Layout";
import HomePage from "./pages/Home";
import ProjectPage from "./pages/Projects";
import BlogPage from "./pages/Blogposts";
import ProjectDetail from "./pages/ProjectDetail";
import BlogPostDetail from "./pages/BlogpostDetail";
import NotFound from "./pages/NotFound";

import { AuthProvider } from "./context/AuthContext";
import Login from "./pages/Login";

export default function App() {
	return (
		<AuthProvider>
			<BrowserRouter>
				<Routes>
					<Route element={<Layout />}>
						<Route index element={<HomePage />} />
						<Route path="projecten" element={<ProjectPage />} />
						<Route
							path="/projecten/:id"
							element={<ProjectDetail />}
						/>

						<Route path="blog" element={<BlogPage />} />
						<Route path="/blog/:id" element={<BlogPostDetail />} />

						<Route path="/login" element={<Login />} />
						<Route path="*" element={<NotFound />} />
					</Route>
				</Routes>
			</BrowserRouter>
		</AuthProvider>
	);
}
