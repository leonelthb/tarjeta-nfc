const contenidoPortfolio = document.getElementById("contenido-portfolio");

const visorPortfolio = document.getElementById("visor-portfolio");
const fotoVisor = document.getElementById("foto-visor-portfolio");
let fotoActiva;

visorPortfolio.addEventListener("close", () => {
    fotoVisor.removeAttribute("src");
    fotoActiva?.focus({ preventScroll: true });
});

function mostrarCategorias() {
    contenidoPortfolio.replaceChildren(...categoriasPortfolio.map((categoria) => {
        const boton = document.createElement("button");
        boton.type = "button";
        boton.className = "galeria-categoria";
        const portada = document.createElement("img");
        portada.src = categoria.fotos[0];
        portada.alt = "";
        portada.loading = "lazy";
        const titulo = document.createElement("span");
        titulo.textContent = categoria.nombre;
        boton.append(portada, titulo);
        boton.addEventListener("click", () => mostrarCategoria(categoria));
        return boton;
    }));
}

function mostrarCategoria(categoria) {
    const encabezado = document.createElement("div");
    encabezado.className = "galeria-categoria-cabecera";
    const titulo = document.createElement("h3");
    titulo.textContent = categoria.nombre;
    const volver = document.createElement("button");
    volver.type = "button";
    volver.textContent = "Todas las categorías";
    volver.addEventListener("click", () => {
        mostrarCategorias();
        contenidoPortfolio.querySelector(".galeria-categoria").focus();
    });
    encabezado.append(titulo, volver);

    const fotos = categoria.fotos.map((ruta, indice) => {
        const enlace = document.createElement("a");
        enlace.href = ruta;
        enlace.setAttribute("aria-label", categoria.nombre + ", foto " + (indice + 1) + " en tamaño completo");
        const imagen = document.createElement("img");
        imagen.src = ruta;
        imagen.alt = "";
        imagen.loading = "lazy";
        imagen.decoding = "async";
        enlace.append(imagen);
        enlace.addEventListener("click", (evento) => {
            if (evento.ctrlKey || evento.metaKey || evento.shiftKey || evento.altKey ||
                typeof visorPortfolio.showModal !== "function") return;

            fotoActiva = enlace;
            fotoVisor.src = ruta;
            fotoVisor.alt = categoria.nombre + ", foto " + (indice + 1);
            visorPortfolio.showModal();
            evento.preventDefault();
        });
        return enlace;
    });
    contenidoPortfolio.replaceChildren(encabezado, ...fotos);
    volver.focus();
}

mostrarCategorias();
window.addEventListener("hashchange", () => {
    if (location.hash === "#portfolio") mostrarCategorias();
});
