export interface Project {
	id: number;
	title: string;
	description: string;
	tags: string[];
	img: string;
	gitHubUrl: string;
	date: string;
}

export interface CreateProject {
	title: string;
	description: string;
	tags: string[];
	gitHubUrl: string;
	date: Date;
}
