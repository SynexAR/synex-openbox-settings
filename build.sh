#!/bin/bash
#
# Synex Openbox Settings - Build Script
# Construye el paquete .deb
#

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PKG_NAME="synex-openbox-settings"
PKG_VERSION=$(dpkg-parsechangelog -S Version)

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Synex Openbox Settings - Build${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Verificar dependencias de build
echo -e "${YELLOW}[1/7]${NC} Verificando dependencias de build..."
for tool in dpkg-buildpackage fakeroot tar; do
    if ! command -v $tool &> /dev/null; then
        echo -e "${RED}ERROR:${NC} $tool no encontrado"
        echo "Instalar con: sudo apt install build-essential devscripts"
        exit 1
    fi
done
echo -e "${GREEN}✔${NC} Dependencias OK"
echo ""

# Verificar archivos requeridos
echo -e "${YELLOW}[2/7]${NC} Verificando archivos requeridos..."
required_files=(
    "skel/.config/jgmenu/jgmenurc"
    "skel/.config/sakura/sakura.conf"
    "skel/.config/nitrogen/bg-saved.cfg"
    "skel/.config/nitrogen/nitrogen.cfg"
    "themes/Synex/openbox-3/themerc"
    "xdg/openbox/rc.xml"
    "xdg/openbox/autostart"
    "xdg/tint2/tint2rc"
    "xdg/mimeapps.list"
    "synex-jgmenu"
    "synex-restore-appearance"
    "synex-restore-appearance.desktop"
    "debian/changelog"
    "debian/control"
    "debian/copyright"
    "debian/install"
    "debian/rules"
    "debian/preinst"
    "debian/postrm"
)

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}ERROR:${NC} Archivo faltante: $file"
        exit 1
    fi
done
echo -e "${GREEN}✔${NC} Todos los archivos presentes"
echo ""

# Limpiar builds anteriores
echo -e "${YELLOW}[3/7]${NC} Limpiando builds anteriores..."
rm -rf debian/.debhelper debian/${PKG_NAME} debian/files debian/debhelper-build-stamp
rm -f ../${PKG_NAME}_*.deb ../${PKG_NAME}_*.buildinfo ../${PKG_NAME}_*.changes ../${PKG_NAME}_*.tar.gz
echo -e "${GREEN}✔${NC} Limpieza completada"
echo ""

# Dar permisos de ejecución
echo -e "${YELLOW}[4/7]${NC} Configurando permisos..."
chmod +x debian/rules debian/postrm debian/preinst
echo -e "${GREEN}✔${NC} Permisos configurados"
echo ""

# Crear tar.gz de sources
echo -e "${YELLOW}[5/7]${NC} Creando tarball de sources..."
tar -czvf ../${PKG_NAME}_${PKG_VERSION}.tar.gz \
    --transform "s,^,${PKG_NAME}-${PKG_VERSION}/," \
    --exclude='debian' \
    skel themes xdg
echo -e "${GREEN}✔${NC} Tarball creado: ../${PKG_NAME}_${PKG_VERSION}.tar.gz"
echo ""

# Construir el paquete
echo -e "${YELLOW}[6/7]${NC} Construyendo paquete..."
echo ""
dpkg-buildpackage -us -uc
echo ""
echo -e "${GREEN}✔${NC} Paquete construido exitosamente"
echo ""

# Mostrar resultado
echo -e "${YELLOW}[7/7]${NC} Verificando resultado..."

DEB_FILE=$(ls ../${PKG_NAME}_${PKG_VERSION}_*.deb 2>/dev/null | head -n1)

if [ -f "$DEB_FILE" ]; then
    echo -e "${GREEN}✔${NC} Paquete generado: $DEB_FILE"
    echo ""
    echo -e "${BLUE}Información del paquete:${NC}"
    dpkg-deb -I "$DEB_FILE" | grep -E "Package:|Version:|Architecture:|Depends:"
    echo ""
    echo -e "${BLUE}Contenido del paquete:${NC}"
    dpkg-deb -c "$DEB_FILE"
    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  BUILD COMPLETADO EXITOSAMENTE${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "${BLUE}Para instalar:${NC}"
    echo "  sudo dpkg -i $DEB_FILE"
    echo ""
else
    echo -e "${RED}ERROR:${NC} No se generó el paquete .deb"
    exit 1
fi
