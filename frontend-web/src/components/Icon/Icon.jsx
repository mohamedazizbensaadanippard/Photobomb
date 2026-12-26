// Petites icones en SVG (pas de librairie a installer)
const ICONES = {
  camera: ["M14.5 4h-5L8 6H5a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-3z", "M12 9a3.5 3.5 0 1 0 0 7 3.5 3.5 0 0 0 0-7z"],
  album: ["M5 4h12a2 2 0 0 1 2 2v14H7a2 2 0 0 1-2-2z", "M5 18a2 2 0 0 1 2-2h12"],
  images: ["M4 7h13v13H4z", "M7 4h13v13"],
  heart: ["M12 20s-7-4.5-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.5-7 10-7 10z"],
  users: ["M9 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6z", "M3 20a6 6 0 0 1 12 0", "M16 5.5a3 3 0 0 1 0 5.5", "M17 14a6 6 0 0 1 4 6"],
  search: ["M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14z", "M20 20l-4-4"],
  folder: ["M3 6h6l2 2h10v11H3z"],
  upload: ["M12 16V5", "M7.5 9.5L12 5l4.5 4.5", "M4 17v3h16v-3"],
  logout: ["M10 4H5v16h5", "M15 8l4 4-4 4", "M19 12H9"],
  plus: ["M12 5v14", "M5 12h14"],
  user: ["M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8z", "M4 20a8 8 0 0 1 16 0"],
};

function Icon(props) {
  return (
    <svg className="icone" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      {ICONES[props.name].map((d) => <path key={d} d={d} />)}
    </svg>
  );
}
export default Icon;
