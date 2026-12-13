import {
	createContext,
	useContext,
	useEffect,
	useState,
	type ReactNode,
} from "react";
import type { User } from "../types/auth";
import {
	login as apiLogin,
	register as apiRegister,
	logout as apiLogout,
	fetchMe,
} from "../api/auth";
import { AppRoles } from "../types/roles";

interface AuthContextType {
	user: User | null;
	loading: boolean;
	login: (email: string, password: string) => Promise<void>;
	register: (email: string, password: string) => Promise<void>;
	logout: () => Promise<void>;
	isAdmin: boolean;
}

const AuthContext = createContext<AuthContextType | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
	const [user, setUser] = useState<User | null>(null);
	const [loading, setLoading] = useState(true);

	useEffect(() => {
		fetchMe()
			.then(setUser)
			.catch(() => setUser(null))
			.finally(() => setLoading(false));
	}, []);

	const login = async (email: string, password: string) => {
		await apiLogin(email, password);
		const me = await fetchMe();
		setUser(me);
	};

	const register = async (email: string, password: string) => {
		await apiRegister(email, password);
		const me = await fetchMe();
		setUser(me);
	};

	const logout = async () => {
		await apiLogout();
		setUser(null);
	};

	const canWrite =
		user?.roles.some((r) => r == AppRoles.Admin || r == AppRoles.Editor) ||
		false;

	return (
		<AuthContext.Provider
			value={{
				user,
				loading,
				login,
				register,
				logout,
				isAdmin: canWrite,
			}}
		>
			{children}
		</AuthContext.Provider>
	);
}

export function useAuth() {
	const ctx = useContext(AuthContext);
	if (!ctx) throw new Error("useAuth must be used within AuthProvider");
	return ctx;
}
