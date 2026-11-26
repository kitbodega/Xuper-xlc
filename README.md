# Xuper-xlc
Port no oficial de Xuper-xlc para Roku. Fork de [XpertvPortRoku](https://github.com/hgarpersonal-ops/XpertvPortRoku). Probado en Roku TV 32" (TCL), Roku Express 4K y Roku 2 (si lo probaste en otro modelo, escríbeme al privado para agregarlo). Uso bajo tu propio riesgo: no me hago responsable por daños a tus sistemas/dispositivos ni por el mal uso o malas prácticas de la app.

# Xuper-xlc para Roku

Port no oficial de **Xuper-xlc** adaptado y optimizado para dispositivos **Roku** (Roku OS). Este proyecto permite ejecutar la interfaz y funcionalidades de Xuper-xlc directamente en televisores y reproductores Roku mediante instalación manual (Sideloading / Modo Desarrollador).

## Características principales
* Interfaz adaptada a la navegación con control remoto Roku.
* Soporte para resoluciones HD y Full HD.
* Optimizado para un rendimiento fluido en dispositivos Roku compatibles.
* Esta versión incluye mejoras en la interfaz y fluidez
* Filtro de peliculas y series con el boton asterisco (*) para filtrar contenido H264 (Rokus viejos) Y H265 (Rokus Nuevos)

## ✅ Dispositivos probados y testeados
Esta versión ha sido probada y verificada con éxito en los siguientes modelos:
* **Roku TV 32" (TCL)**
* **Roku Express 4K**
* **Roku 2**

> **¿Lo probaste en otro modelo?** Si instalaste y testeaste este port en un dispositivo Roku diferente y quieres que lo agregue a la lista de compatibilidad, **escríbeme al privado** con el modelo exacto y tu experiencia.

## ¿Cómo instalar? ##
*Debes tener modo desarrollador encendido y configurado con su contraseña de resto no funcionará.*

> Si lo prefieres puedes ejecutar el .exe en tu ordenador, pc Laptop, para mejor eficiencia y rapidez, el mismo .exe te dará un paso guiado de como realizar la instalación, automáticamente busca tu equipo en la red y se conecta con la contraseña que tu mismo pusiste.
De no preferir el .exe o hacerlo desde el móvil puedes solo descargarte el .zip conectandote por el navegador en la IP correspondiente y subiendo el archivo.

## Instalar desde Android (Termux, sin PC)

1. En el Roku: **Ajustes → Sistema → Configuración avanzada del sistema → Modo desarrollador**, actívalo y anota la **IP** y la **contraseña** que aparecen en pantalla (reinicias el Roku una vez).
2. Instala **Termux** (desde F-Droid, no la de Play Store) y prepara el entorno:
   ```bash
   pkg update && pkg install curl unzip
   termux-setup-storage
   ```
3. Descarga `Xuper-xlc-v49.zip` en el teléfono (queda en `Download`).
4. Ejecuta el script:
   ```bash
   curl -O https://raw.githubusercontent.com/kitbodega/Xuper-xlc/main/tools/roku-instalar.sh
   bash roku-instalar.sh ~/storage/downloads/Xuper-xlc-v49.zip
   ```
   Detecta el Roku en tu red, pide la contraseña de desarrollador, instala y abre el canal.

**A mano** (si prefieres una sola línea):
```bash
curl --digest -u rokudev:TU_CLAVE \
  -F "mysubmit=Install" -F "archive=@/sdcard/Download/Xuper-xlc-v49.zip" \
  http://IP_DEL_ROKU/plugin_install
curl -X POST http://IP_DEL_ROKU:8060/launch/dev
```

> El ZIP debe tener `manifest` en la raíz (no la carpeta del canal). El script lo verifica y te avisa.
> El Puente PC (HEVC → H.264) sigue necesitando un ordenador; el resto del canal funciona solo con el Roku.

## Nuevas versiones se publicaran acá mientras se solventa lo de actualización vía OTA ##

*Versión Inicial 25-11-2026*
*Edicion Manguangua, ya que esta version es modificada por modders venezolanos*
---

## ⚠️ Aviso Legal y Descargo de Responsabilidad

Este software se proporciona **"tal cual" (as-is)**, únicamente con fines educativos, experimentales y de desarrollo. 

Al descargar, instalar o utilizar esta aplicación, aceptas los siguientes términos:
* **Sin responsabilidad por daños:** El autor y los colaboradores de este proyecto **no se hacen responsables** por cualquier daño directo, indirecto, incidental o consecuente ocasionado a tus dispositivos Roku, televisores, redes o sistemas informáticos derivados de la instalación o el uso de esta aplicación.
* **Uso indebido y malas prácticas:** El desarrollador no respalda, promueve ni se responsabiliza por el mal uso, malas prácticas o cualquier actividad irregular que los usuarios puedan realizar a través de la aplicación.
* **Sin afiliación oficial:** Este es un port independiente creado por la comunidad y no está afiliado, asociado, autorizado ni respaldado de ninguna manera por Roku, Inc. ni por los creadores originales de Xuper-xlc.

**El uso de este software corre estrictamente bajo tu propio riesgo.**

---

## Licencia

Este proyecto se distribuye bajo la licencia **MIT**. Consulta el archivo [LICENSE](LICENSE).

Basado en el port no oficial [XpertvPortRoku](https://github.com/hgarpersonal-ops/XpertvPortRoku) de **hgarpersonal-ops**, que no incluía licencia; la licencia MIT aplica únicamente a los cambios de este fork. XuperTV y sus marcas pertenecen a sus respectivos autores.

