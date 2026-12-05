import { createContext, useContext, useState, useCallback } from "react";

const ToastContext = createContext(() => {});

// Petites notifications qui apparaissent en bas a droite puis disparaissent
export function ToastProvider({ children }) {
  const [toasts, setToasts] = useState([]);

  const notifier = useCallback((message, type = "ok") => {
    const id = Date.now() + Math.random();
    setToasts((liste) => [...liste, { id, message, type }]);
    setTimeout(() => setToasts((liste) => liste.filter((t) => t.id !== id)), 3200);
  }, []);

  return (
    <ToastContext.Provider value={notifier}>
      {children}
      <div className="toasts" role="status" aria-live="polite">
        {toasts.map((t) => <div key={t.id} className={`toast toast-${t.type}`}>{t.message}</div>)}
      </div>
    </ToastContext.Provider>
  );
}

// Utilisation : const notifier = useToast();  notifier("Album créé");  notifier("Erreur", "erreur");
export const useToast = () => useContext(ToastContext);
