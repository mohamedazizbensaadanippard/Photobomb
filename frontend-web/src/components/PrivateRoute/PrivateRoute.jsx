import { Navigate } from "react-router-dom";
import { useAuth } from "../../context/AuthContext.jsx";

// Page reservee : sans utilisateur connecte, on revient a l'accueil
function PrivateRoute(props) {
  const { user } = useAuth();
  if (user) {
    return props.children;
  }
  return <Navigate to="/" />;
}
export default PrivateRoute;
