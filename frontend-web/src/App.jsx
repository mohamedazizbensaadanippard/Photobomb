import "./App.css";
import { Routes, Route, Navigate } from "react-router-dom";
import { useAuth } from "./context/AuthContext.jsx";
import Shell from "./components/Shell/Shell.jsx";
import PrivateRoute from "./components/PrivateRoute/PrivateRoute.jsx";
import Home from "./pages/Home.jsx";
import Login from "./pages/Login.jsx";
import Register from "./pages/Register.jsx";
import TableauDeBord from "./pages/TableauDeBord.jsx";
import Photos from "./pages/Photos.jsx";
import AlbumsPartages from "./pages/AlbumsPartages.jsx";
import Albums from "./pages/Albums.jsx";
import AlbumDetail from "./pages/AlbumDetail.jsx";
import Profile from "./pages/Profile.jsx";
import RechercheAvancee from "./pages/RechercheAvancee.jsx";

function App() {
  const { user } = useAuth();

  // Pas connecte : accueil, connexion, inscription
  if (!user) {
    return (
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route path="*" element={<Navigate to="/" />} />
      </Routes>
    );
  }

  // Connecte : le cadre (menu + barre du haut) autour des pages
  return (
    <Shell>
      <Routes>
        <Route path="/dashboard" element={<PrivateRoute><TableauDeBord /></PrivateRoute>} />
        <Route path="/photos" element={<PrivateRoute><Photos /></PrivateRoute>} />
        <Route path="/partages" element={<PrivateRoute><AlbumsPartages /></PrivateRoute>} />
        <Route path="/albums" element={<PrivateRoute><Albums /></PrivateRoute>} />
        <Route path="/albums/:id" element={<PrivateRoute><AlbumDetail /></PrivateRoute>} />
        <Route path="/profil" element={<PrivateRoute><Profile /></PrivateRoute>} />
        <Route path="/recherche" element={<PrivateRoute><RechercheAvancee /></PrivateRoute>} />
        <Route path="*" element={<Navigate to="/dashboard" />} />
      </Routes>
    </Shell>
  );
}
export default App;
