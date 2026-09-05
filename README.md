# 🏷️ Hostname Manager CLI (`hostname-manager.sh`)

[![Bash](https://img.shields.io/badge/Language-Bash%204%2B-green?logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Debian%20%7C%20Parrot%20%7C%20Ubuntu%20%7C%20Arch-blue?logo=linux&logoColor=white)](https://www.linux.org/)
[![Safety](https://img.shields.io/badge/Safety-set%20-euo%20pipefail-red)](hostname-manager.sh)
[![License](https://img.shields.io/badge/License-MIT-brightgreen)](LICENSE)

> **Utilidad de línea de comandos bilingüe (Español / Inglés) para la administración, cambio seguro y reversión atómica de hostnames y mapeo `/etc/hosts` en distribuciones Linux.**

---

## ⚡ Características Principales

- **Bilingüe Automático:** Interfaz interactiva seleccionable en Español o Inglés.
- **Backups Atómicos:** Crea instantáneas completas de `/etc/hostname` y `/etc/hosts` antes de cualquier modificación en `~/.hostname_manager/`.
- **Validación RFC 1123:** Comprueba que el nuevo hostname cumpla con los estándares de nombres de dominio (solo alfanuméricos y guiones, sin caracteres especiales no permitidos).
- **Rollback Instantáneo:** Función de restauración con 1 solo clic para revertir al hostname original en caso de incompatibilidades con servicios de red.
- **Programación Defensiva:** Implementado bajo `set -euo pipefail` para prevenir ejecuciones con variables no definidas o fallos silenciosos.

---

## 🚀 Instalación y Uso

### 1. Clonar el Repositorio
```bash
git clone https://github.com/rodrigo47363/hostname-manager.sh.git
cd hostname-manager.sh
```

### 2. Otorgar Permisos de Ejecución
```bash
chmod +x hostname-manager.sh
```

### 3. Ejecutar con Privilegios Root
```bash
sudo ./hostname-manager.sh
```

---

## 📋 Opciones del Menú

1. **Guardar Hostname:** Crea un respaldo en frío del hostname actual y la tabla de resolución local `/etc/hosts`.
2. **Cambiar Hostname:** Solicita el nuevo identificador, valida su formato RFC y actualiza `/etc/hostname` y `/etc/hosts` simultáneamente.
3. **Restaurar Hostname:** Recupera la última configuración funcional respaldada.
4. **Salir:** Finaliza el script de forma limpia.

---

## ⚖️ Licencia
Distribuido bajo la Licencia **MIT**. Consulta el archivo de licencia para más detalles.
