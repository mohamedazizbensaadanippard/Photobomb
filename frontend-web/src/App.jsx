import { Routes, Route, Navigate } from "react-router-dom";
import { useAuth } from "./context/AuthContext.jsx";
import Shell from "./components/Shell.jsx";
import PrivateRoute from "./components/PrivateRoute.jsx";
import Login from "./pages/Login.jsx";
import Register from "./pages/Register.jsx";
import Dashboard from "./pages/Dashboard.jsx";
import Albums from "./pages/Albums.jsx";
import Profile from "./pages/Profile.jsx";

export default function App() {
  const { user } = useAuth();

  const routes = (
    <Routes>
      <Route path="/login" element={<Login />} />
      <Route path="/register" element={<Register />} />

      {/* Pages reservees aux utilisateurs connectes */}
      <Route path="/dashboard" element={<PrivateRoute><Dashboard /></PrivateRoute>} />
      <Route path="/albums" element={<PrivateRoute><Albums /></PrivateRoute>} />
      <Route path="/profil" element={<PrivateRoute><Profile /></PrivateRoute>} />

      <Route path="*" element={<Navigate to="/dashboard" />} />
    </Routes>
  );

  // Connecte : menu + barre du haut. Sinon : page seule (login / inscription)
  return user ? <Shell>{routes}</Shell> : <main className="auth-page">{routes}</main>;
}
