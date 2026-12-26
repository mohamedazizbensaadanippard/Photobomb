import { urlFichier } from "../../api/client.js";

// Photo de profil ronde, ou les initiales si l'utilisateur n'a pas de photo
function Avatar(props) {
  const initiales = (props.user.alias || props.user.nom || "?").slice(0, 2).toUpperCase();
  const classe = props.grand ? "avatar avatar-grand" : "avatar";

  if (props.user.photoProfil) {
    return <img src={urlFichier(props.user.photoProfil)} alt="" className={classe} />;
  }
  return <span className={classe}>{initiales}</span>;
}
export default Avatar;
