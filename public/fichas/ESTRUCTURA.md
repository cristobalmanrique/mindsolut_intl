# Convención de estructura de archivos — Fichas PDF
# Mindsolut — última actualización: abril 2026
#
# ESTRUCTURA BASE en /public/fichas/
# ════════════════════════════════════════════════════════════════
#
# /public/fichas/
# └── [locale]/
#     └── [subject-slug]/
#         └── [grado-slug]/
#             └── [tema-slug]/
#                 └── [subtema-slug]/       ← solo si aplica
#                     ├── [recurso-slug].pdf
#                     └── [recurso-slug]-preview.jpg
#
# EJEMPLOS REALES:
# ════════════════════════════════════════════════════════════════
#
# /public/fichas/es-es/matematicas/1-primaria/numeros-naturales/
#   ├── conteo-hasta-100.pdf
#   ├── conteo-hasta-100-preview.jpg
#   ├── conteo-hasta-100-solucion.pdf       ← archivo de solución
#   └── ordenar-numeros-del-1-al-20.pdf
#
# /public/fichas/es-es/matematicas/3-primaria/multiplicacion-y-division/
#   └── tablas-de-multiplicar/
#       ├── tabla-del-2.pdf
#       ├── tabla-del-2-preview.jpg
#       ├── tabla-del-2-solucion.pdf
#       └── tablas-del-2-al-5.pdf
#
# /public/fichas/es-co/matematicas/3-primaria/multiplicacion-y-division/
#   └── tablas-de-multiplicar/
#       └── tabla-del-2.pdf                ← misma ficha, locale diferente
#
# CONVENCIÓN DE NOMBRES DE ARCHIVOS:
# ════════════════════════════════════════════════════════════════
#
# Formato:  [descripcion-corta]-[dificultad].pdf
# Dificultad: facil | medio | dificil (omitir si solo hay una versión)
#
# Ejemplos:
#   sumas-sin-llevadas-facil.pdf
#   sumas-con-llevadas-medio.pdf
#   problemas-de-suma-dificil.pdf
#   tabla-del-6.pdf                         ← sin dificultad si hay una sola versión
#
# ARCHIVOS ASOCIADOS A CADA FICHA:
# ════════════════════════════════════════════════════════════════
#
# [slug].pdf                → ficha principal (para descargar)
# [slug]-preview.jpg        → imagen de vista previa (400×566px, 72dpi)
# [slug]-solucion.pdf       → archivo de solución (opcional, solo premium)
#
# REGISTRO EN BASE DE DATOS (tabla resources):
# ════════════════════════════════════════════════════════════════
#
# file_path:    /fichas/es-es/matematicas/3-primaria/multiplicacion-y-division/tablas-de-multiplicar/tabla-del-2.pdf
# preview_path: /fichas/es-es/matematicas/3-primaria/multiplicacion-y-division/tablas-de-multiplicar/tabla-del-2-preview.jpg
#
# NOTA: el prefijo /public/ NO se incluye en file_path ni preview_path
#       porque Next.js sirve /public/ como raíz estática automáticamente.
#
# SLUGS DE MATERIAS:
# ════════════════════════════════════════════════════════════════
#
# Matemáticas: matematicas
# (otras asignaturas se definen cuando se incorporen)
#
# LÍMITES EN MVP (Vercel hobby plan):
# ════════════════════════════════════════════════════════════════
#
# Máximo recomendado: ~500 fichas o 1GB total en /public/
# Cuando se supere este umbral → migrar a Cloudflare R2
# La ruta en file_path no cambia al migrar — solo el origen del archivo
