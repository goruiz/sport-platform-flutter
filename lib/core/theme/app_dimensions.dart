/// Separaciones de la interfaz: todo margen, relleno o espacio entre elementos sale de aquí
/// para que todas las pantallas respiren igual.
class AppSpacing {
  /// Lo mínimo que separa dos líneas de un mismo bloque (un título y su subtítulo).
  static const double hairline = 2;
  static const double xs = 4;

  /// Entre un icono y su texto.
  static const double tight = 6;
  static const double sm = 8;

  /// Entre un avatar o un escudo y lo que lo acompaña.
  static const double snug = 10;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  /// Espacio entre los bloques grandes de una pantalla (las secciones del inicio).
  static const double section = 28;
  static const double xxxl = 32;

  /// Relleno de un control o de una fila compacta (una ficha de filtro, una fila de partido).
  static const double control = 14;

  /// Relleno interior de la entrada del próximo partido.
  static const double ticket = 18;

  /// Margen lateral de casi todas las pantallas.
  static const double page = 16;

  /// Margen inferior de las listas largas, para que el último elemento no quede pegado al borde.
  static const double listBottom = 28;
}

/// Esquinas redondeadas.
class AppRadius {
  static const double sm = 10;

  /// Las filas y fichas compactas de una lista.
  static const double compact = 12;

  /// Los controles: campos, botones, selectores.
  static const double md = 14;

  /// La fila de un partido.
  static const double row = 18;

  /// Las opciones de una hoja y los cuadros de una lista.
  static const double option = 16;

  /// Las tarjetas.
  static const double lg = 20;

  /// La entrada del próximo partido.
  static const double ticket = 24;

  /// El panel del formulario que se solapa con la cabecera del login.
  static const double panel = 26;

  /// Las hojas inferiores.
  static const double sheet = 28;

  /// Las esquinas de abajo de una cabecera verde.
  static const double heroBottom = 30;
  static const double pill = 999;
}

/// Tamaños mínimos que garantizan que todo se pueda tocar con el dedo.
class AppSizes {
  /// Alto de los botones de un formulario (los de una acción suelta miden [touchTarget]).
  static const double button = 52;

  /// Lado mínimo de cualquier zona tocable (recomendación de Material y de Apple: 44–48) y alto de los botones de acción.
  static const double touchTarget = 48;

  /// Alto de una ficha de filtro.
  static const double chip = 36;

  /// Alto del selector segmentado («Mi equipo / Todos»).
  static const double segmentedControl = 38;

  /// Alto de una pastilla de estado.
  static const double statusPill = 24;

  /// Alto de una fila de la tabla de posiciones.
  static const double tableRow = 58;

  /// Lado mínimo del contador redondo de una insignia (las invitaciones pendientes).
  static const double countBadge = 19;

  /// Alto del chip del equipo activo (el escudo, el nombre y la flecha).
  static const double teamChip = 40;

  /// Alto del cuadro de un icono en un estado vacío o de error.
  static const double stateIconTile = 64;

  /// Lado del chip de resultado (G, E, P) y del escudo de una fila de partido y del chip del equipo.
  static const double formChip = 26;
  static const double crestRow = 26;

  /// Escudos de la entrada del próximo partido y de las cabeceras de un partido.
  static const double crestTicket = 58;
  static const double crestHeader = 64;

  /// Ancho de la columna de la hora en una fila de partido.
  static const double matchTimeColumn = 50;

  /// El hueco que dejan las muescas de la entrada del próximo partido.
  static const double ticketNotch = 22;

  /// Lo que sube sobre la cabecera la tarjeta que se solapa con ella (la entrada del Inicio, las acciones de un
  /// partido, el panel del login) y el relleno de abajo que le deja sitio a cada variante de cabecera.
  static const double heroOverlapHome = 60;
  static const double heroOverlapMatch = 26;
  static const double heroOverlapPanel = 40;
  static const double heroBottomHome = 88;
  static const double heroBottomMatch = 48;
  static const double heroBottomCompact = 26;

  /// La barra superior de una pantalla con menú lateral: solo el botón y el título, sin saludo debajo.
  static const double heroBottomBar = 14;
  static const double heroBottomPanel = 64;

  /// Avatares de los líderes de un torneo: el del podio (el primero, más grande), el de las filas de la lista y la insignia con
  /// su puesto.
  static const double podiumAvatar = 46;
  static const double podiumAvatarFirst = 56;
  static const double leaderAvatar = 40;
  static const double rankBadge = 20;

  /// La tarjeta de árbitro dibujada (amarilla o roja) junto a su cuenta.
  static const double cardGlyphWidth = 11;
  static const double cardGlyphHeight = 15;

  /// Ancho máximo del contenido de la app: más ancho que esto (tablet, web, escritorio) se centra una columna.
  static const double maxContentWidth = 600;
}
