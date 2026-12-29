# Azúcar y Ceniza — Godot

Proyecto Godot 4 pensado para Android en formato vertical 9:16. El prototipo conserva la aventura de terror/pastelería y cambia la cocina a interacciones táctiles directas.

## Abrir

1. Instala Godot 4.2 o posterior.
2. En el Project Manager, importa `godot/project.godot`.
3. Ejecuta el proyecto con **F6/F5** o selecciona `Main.tscn`.
4. Para Android, configura una plantilla de exportación Android en Godot y exporta en orientación portrait.

## Gestos de cocina

- **Harina:** arrastra horizontalmente para abrir el paquete.
- **Huevo:** toca dos veces el huevo para cascarlo.
- **Leche:** mantén el dedo sobre la jarra para verter.
- **Mezcla:** dibuja tres vueltas circulares dentro del tazón.
- **Horno:** pulsa/actúa para subir la temperatura y atina a la zona verde.

La aventura también incluye controles en pantalla: flechas visibles y **A · Seleccionar**. En teclado funcionan las flechas, WASD, Enter y espacio. Los gestos se procesan sobre el área de escena.

El motor Godot no está instalado en el entorno de creación, así que los archivos están preparados para Godot 4 pero no pude ejecutar una validación dentro del editor aquí.
