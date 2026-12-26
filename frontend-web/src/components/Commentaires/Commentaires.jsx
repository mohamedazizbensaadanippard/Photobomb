import { useEffect, useState } from "react";
import { useAuth } from "../../context/AuthContext.jsx";
import { listerCommentaires, ajouterCommentaire, supprimerCommentaire } from "../../api/commentaires.js";

// Sprint 3 : la liste des commentaires d'une photo + le formulaire pour en ajouter un
function Commentaires(props) {
  const { user } = useAuth();
  const [commentaires, setCommentaires] = useState([]);
  const [texte, setTexte] = useState("");
  const [erreur, setErreur] = useState({});

  // Charge les commentaires quand on change de photo
  useEffect(() => {
    charger();
  }, [props.photoId]);

  async function charger() {
    try {
      const liste = await listerCommentaires(props.photoId);
      setCommentaires(liste);
    } catch (err) {
      setErreur({ general: err.message });
    }
  }

  // Envoie le nouveau commentaire puis recharge la liste
  async function handleSubmit(e) {
    e.preventDefault();

    let newerreur = {};
    if (texte.trim() === "") {
      newerreur.texte = "Écrivez un commentaire";
    } else if (texte.length > 500) {
      newerreur.texte = "500 caractères maximum";
    }
    if (Object.keys(newerreur).length > 0) {
      setErreur(newerreur);
      return;
    }

    setErreur({});
    try {
      await ajouterCommentaire(props.photoId, texte);
      setTexte("");
      charger();
    } catch (err) {
      setErreur({ general: err.message });
    }
  }

  // Supprime un de mes commentaires
  async function supprimer(id) {
    try {
      await supprimerCommentaire(id);
      charger();
    } catch (err) {
      setErreur({ general: err.message });
    }
  }

  return (
    <div className="commentaires">
      <h3>Commentaires ({commentaires.length})</h3>
      {erreur.general && <p className="erreur">{erreur.general}</p>}

      {commentaires.length === 0 && <p className="commentaires-vide">Pas encore de commentaire.</p>}
      <ul>
        {commentaires.map((c) => (
          <li key={c.id}>
            <strong>{c.auteur.alias || c.auteur.nom}</strong>
            <small> · {new Date(c.dateCommentaire).toLocaleDateString("fr-FR")}</small>
            <p>{c.texte}</p>
            {c.auteur.id === user.id && (
              <button className="lien danger" onClick={() => supprimer(c.id)}>Supprimer</button>
            )}
          </li>
        ))}
      </ul>

      <form onSubmit={handleSubmit} noValidate>
        <input value={texte} onChange={(e) => setTexte(e.target.value)} placeholder="Ajouter un commentaire..." />
        <button className="btn btn-petit" type="submit">Envoyer</button>
      </form>
      {erreur.texte && (<span className="erreur-champ">{erreur.texte}</span>)}
    </div>
  );
}
export default Commentaires;
