export interface Blogpost {
	id: number;
	title: string;
	content: string;
	publishedAt: string;
}

export interface CreateBlogpost {
	title: string;
	content: string;
	publishedAt: string;
}
