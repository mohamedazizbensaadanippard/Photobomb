import { useEffect, useRef, useState } from "react";
import { useSearchParams } from "react-router-dom";
import { listerPhotos, chercherPhotos, modifierPhoto, supprimerPhoto } from "../api/photos.js";
import PhotoCard from "../components/PhotoCard.jsx";
import Squelettes from "../components/Squelettes.jsx";
import Bouton from "../components/Bouton.jsx";
import { useToast } from "../context/ToastContext.jsx";

// Regroupe les photos par date (date de prise de vue, sinon date d'upload)
function grouperParDate(photos) {
  const groupes = {};
  for (const p of photos) {
    const date = p.datePriseDeVue || (p.dateUpload || "").slice(0, 10);
    (groupes[date] ||= []).push(p);
  }
  return Object.entries(groupes).sort((a, b) => b[0].localeCompare(a[0]));
}

export default function Dashboard() {
  const [params] = useSearchParams();
  const mot = params.get("q") || ""; // vient de la barre de recherche (Shell.jsx)
  const [photos, setPhotos] = useState([]);
  const [page, setPage] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [total, setTotal] = useState(0);
  const [erreur, setErreur] = useState("");
  const [chargement, setChargement] = useState(true);
  const [chargementPlus, setChargementPlus] = useState(false);
  const notifier = useToast();
  const motActuel = useRef(mot);
  motActuel.current = mot;

  const demander = (p) => (motActuel.current ? chercherPhotos(motActuel.current, p) : listerPhotos(p));

  // Recharge depuis la page 0
  async function charger() {
    try {
      setErreur("");
      const data = await demander(0);
      setPhotos(data.content);
      setPage(data.page);
      setTotalPages(data.totalPages);
      setTotal(data.totalElements);
    } catch (err) {
      setErreur(err.message);
    } finally {
      setChargement(false);
    }
  }

  async function chargerPlus() {
    setChargementPlus(true);
    try {
      const data = await demander(page + 1);
      setPhotos((actuelles) => [...actuelles, ...data.content.filter((p) => !actuelles.some((a) => a.id === p.id))]);
      setPage(data.page);
      setTotalPages(data.totalPages);
      setTotal(data.totalElements);
    } catch (err) {
      notifier(err.message, "erreur");
    } finally {
      setChargementPlus(false);
    }
  }

  useEffect(() => { setChargement(true); charger(); }, [mot]);

  // Déclenché par la fenêtre d'upload (Shell.jsx) quand de nouvelles photos sont ajoutées
  useEffect(() => {
    window.addEventListener("photos:changed", charger);
    return () => window.removeEventListener("photos:changed", charger);
  }, [mot]);

  // Relance l'erreur pour que PhotoCard reste en mode édition
  async function sauvegarder(id, description, motsCles) {
    try {
      await modifierPhoto(id, description, motsCles);
    } catch (err) {
      notifier(err.message, "erreur");
      throw err;
    }
    notifier("Photo modifiée");
    charger();
  }

  async function supprimer(id) {
    if (!confirm("Supprimer cette photo ?")) return;
    try {
      await supprimerPhoto(id);
      notifier("Photo supprimée");
      charger();
    } catch (err) {
      notifier(err.message, "erreur");
    }
  }

  return (
    <>
      <div className="entete">
        <div>
          <h1>{mot ? `Résultats pour "${mot}"` : "Toutes les photos"}</h1>
          <p className="sous-titre">{total} photo{total > 1 ? "s" : ""}</p>
        </div>
      </div>

      {erreur && <p className="erreur">{erreur}</p>}
      {chargement && <Squelettes />}
      {!chargement && !erreur && photos.length === 0 && <p>Aucune photo pour le moment.</p>}

      {grouperParDate(photos).map(([date, liste]) => (
        <section key={date}>
          <h2>{date ? new Date(date).toLocaleDateString("fr-FR", { dateStyle: "long" }) : "Sans date"}</h2>
          <div className="grille">
            {liste.map((p, i) => (
              <PhotoCard key={p.id} index={Math.min(i, 12)} photo={p} onSave={sauvegarder} onDelete={supprimer} />
            ))}
          </div>
        </section>
      ))}

      {page < totalPages - 1 && (
        <div className="plus">
          <Bouton className="btn btn-clair" onClick={chargerPlus} chargement={chargementPlus}>Charger plus</Bouton>
        </div>
      )}
    </>
  );
}
