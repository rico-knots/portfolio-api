export interface User {
	id: number;
	email: string;
	roles: Array<"Gast" | "Editor" | "Admin">;
}
