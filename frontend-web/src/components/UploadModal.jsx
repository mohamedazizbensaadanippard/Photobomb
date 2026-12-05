import { useEffect, useRef, useState } from "react";
import { useToast } from "../context/ToastContext.jsx";
import { uploadPhoto } from "../api/photos.js";
import Bouton from "./Bouton.jsx";
import Icon from "./Icon.jsx";

const TYPES = ["image/jpeg", "image/png", "image/gif", "image/webp"];
const TAILLE_MAX = 10 * 1024 * 1024; // 10 Mo, comme dans application.properties

// Date locale AAAA-MM-JJ (la date de modification du fichier sert de date de prise de vue)
function dateDuFichier(timestamp) {
  const d = new Date(timestamp);
  const deux = (n) => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${deux(d.getMonth() + 1)}-${deux(d.getDate())}`;
}

// Fenêtre d'upload : choisir ou glisser des photos, ajouter description et mots-clés, envoyer
export default function UploadModal({ onClose, onDone }) {
  const notifier = useToast();
  const champFichier = useRef(null);
  const [fichiers, setFichiers] = useState([]); // [{ id, file, apercu }]
  const [description, setDescription] = useState("");
  const [motsCles, setMotsCles] = useState("");
  const [erreur, setErreur] = useState("");
  const [envoi, setEnvoi] = useState(false);
  const [survol, setSurvol] = useState(false);

  // On garde la liste a jour dans une ref pour liberer les apercus a la fermeture
  const liste = useRef(fichiers);
  liste.current = fichiers;
  useEffect(() => () => liste.current.forEach((f) => URL.revokeObjectURL(f.apercu)), []);

  // Echap ferme la fenetre (sauf pendant l'envoi)
  useEffect(() => {
    const touche = (e) => { if (e.key === "Escape" && !envoi) onClose(); };
    window.addEventListener("keydown", touche);
    return () => window.removeEventListener("keydown", touche);
  }, [envoi, onClose]);

  function ajouter(nouveaux) {
    const valides = [];
    let refus = "";
    for (const file of nouveaux) {
      if (!TYPES.includes(file.type)) refus = `${file.name} : format non pris en charge (jpg, png, gif, webp)`;
      else if (file.size > TAILLE_MAX) refus = `${file.name} : image trop lourde (10 Mo maximum)`;
      else valides.push({ id: `${file.name}-${file.size}-${file.lastModified}-${Math.random()}`, file, apercu: URL.createObjectURL(file) });
    }
    setErreur(refus);
    setFichiers((actuels) => [...actuels, ...valides]);
  }

  function retirer(id) {
    const f = fichiers.find((x) => x.id === id);
    if (f) URL.revokeObjectURL(f.apercu);
    setFichiers((actuels) => actuels.filter((x) => x.id !== id));
  }

  function deposer(e) {
    e.preventDefault();
    setSurvol(false);
    ajouter([...e.dataTransfer.files]);
  }

  async function envoyer(e) {
    e.preventDefault();
    if (fichiers.length === 0) return;
    setEnvoi(true);
    setErreur("");

    const echecs = [];
    let reussis = 0;
    for (const f of fichiers) {
      try {
        await uploadPhoto(f.file, {
          description: description.trim(),
          motsCles: motsCles.trim(),
          datePriseDeVue: dateDuFichier(f.file.lastModified),
        });
        reussis++;
      } catch (err) {
        echecs.push(f);
        setErreur(`${f.file.name} : ${err.message}`);
      }
    }
    setEnvoi(false);

    if (reussis > 0) onDone();
    if (echecs.length === 0) {
      notifier(reussis > 1 ? `${reussis} photos ajoutées` : "Photo ajoutée");
      onClose();
    } else {
      setFichiers(echecs); // on garde seulement celles qui ont echoue pour pouvoir reessayer
    }
  }

  return (
    <div className="modal-fond" onMouseDown={() => !envoi && onClose()}>
      <form className="modal" role="dialog" aria-modal="true" aria-label="Uploader des photos"
            onMouseDown={(e) => e.stopPropagation()} onSubmit={envoyer}>
        <div className="modal-tete">
          <h2>Ajouter des photos</h2>
          <button type="button" className="icone-btn" onClick={onClose} disabled={envoi} aria-label="Fermer">✕</button>
        </div>

        <div
          className={`depot ${survol ? "depot-actif" : ""}`}
          onClick={() => champFichier.current.click()}
          onDragOver={(e) => { e.preventDefault(); setSurvol(true); }}
          onDragLeave={() => setSurvol(false)}
          onDrop={deposer}
          role="button" tabIndex={0}
          onKeyDown={(e) => (e.key === "Enter" || e.key === " ") && champFichier.current.click()}
        >
          <Icon name="upload" />
          <p><strong>Glissez vos photos ici</strong><br /><small>ou cliquez pour choisir (jpg, png, gif, webp - 10 Mo max)</small></p>
          <input ref={champFichier} type="file" accept={TYPES.join(",")} multiple hidden
                 onChange={(e) => { ajouter([...e.target.files]); e.target.value = ""; }} />
        </div>

        {fichiers.length > 0 && (
          <div className="apercus">
            {fichiers.map((f) => (
              <div key={f.id} className="apercu">
                <img src={f.apercu} alt={f.file.name} />
                {!envoi && <button type="button" onClick={() => retirer(f.id)} aria-label={`Retirer ${f.file.name}`}>✕</button>}
              </div>
            ))}
          </div>
        )}

        <input value={description} onChange={(e) => setDescription(e.target.value)} placeholder="Description (pour toutes les photos)" maxLength={255} />
        <input value={motsCles} onChange={(e) => setMotsCles(e.target.value)} placeholder="Mots-clés (plage, été)" maxLength={255} />

        {erreur && <p className="erreur">{erreur}</p>}

        <div className="modal-pied">
          <button type="button" className="btn btn-clair" onClick={onClose} disabled={envoi}>Annuler</button>
          <Bouton className="btn btn-plein" type="submit" chargement={envoi} disabled={fichiers.length === 0}>
            {fichiers.length > 1 ? `Envoyer ${fichiers.length} photos` : "Envoyer"}
          </Bouton>
        </div>
      </form>
    </div>
  );
}
