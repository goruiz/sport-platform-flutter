/// Un texto traducible: la clave y los valores de sus `{nombre}`. La lógica pura lo devuelve sin traducir (así no depende del
/// idioma ni de Flutter y se puede probar) y la pantalla lo resuelve con `key.tr(namedArgs: args)`.
typedef AdminText = ({String key, Map<String, String> args});

/// Un [AdminText] sin valores que rellenar.
AdminText plainText(String key) => (key: key, args: const {});
