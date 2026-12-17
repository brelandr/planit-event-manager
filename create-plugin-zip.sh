#!/usr/bin/env bash
# LTWD zip hygiene: no ._*, .DS_Store, .git, node_modules, .cursor*, backups or secrets in any zip built here.
[ -r "$HOME/wordpress-plugins/_shared/zip-hygiene.sh" ] && . "$HOME/wordpress-plugins/_shared/zip-hygiene.sh"
# WordPress.org / manual upload zip with correct top-level folder layout.
#
# Output: Dist/planit-event-manager-{version}.{release}.zip under PLANIT_DEV_ROOT containing:
#   planit-event-manager/planit-event-manager.php
#
# Release number auto-increments per plugin version (1.0.17.1, 1.0.17.2, …).
# Override: PLANIT_ZIP_RELEASE=3 ./create-plugin-zip.sh  or  ./create-plugin-zip.sh --release 3
#
# The archive filename includes version + release; the folder inside the zip does not.
# A flat zip (files at archive root) causes WordPress to add planit-event-manager-1
# when the folder already exists, which breaks Premium's free-companion detection.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLANIT_DEV_ROOT="/Users/randy/wordpress-plugins/WordpressDev/planit"
ZIP_OUTPUT_DIR="${PLANIT_DEV_ROOT}/Dist"

PLUGIN_SLUG="planit-event-manager"
MAIN_FILE="${SCRIPT_DIR}/planit-event-manager.php"

PLUGIN_VERSION=$(awk -F': ' '/\* Version:/ { gsub(/[[:space:]]/, "", $2); print $2; exit }' "${MAIN_FILE}" || true)
if [[ -z "${PLUGIN_VERSION}" ]]; then
	echo "✗ Error: could not read Version from ${MAIN_FILE}"
	exit 1
fi

# Next .release for this plugin version (scans Dist/ for slug-version.N.zip).
planit_next_zip_release() {
	local slug="$1"
	local version="$2"
	local dist_dir="$3"
	local max=0
	local base prefix suffix

	shopt -s nullglob
	for archive in "${dist_dir}/${slug}-${version}".*.zip; do
		[[ -f "${archive}" ]] || continue
		base=$(basename "${archive}" .zip)
		prefix="${slug}-${version}."
		if [[ "${base}" == "${prefix}"* ]]; then
			suffix="${base#${prefix}}"
			if [[ "${suffix}" =~ ^[0-9]+$ ]] && (( suffix > max )); then
				max=${suffix}
			fi
		fi
	done
	shopt -u nullglob
	echo $(( max + 1 ))
}

RELEASE_NUMBER="${PLANIT_ZIP_RELEASE:-}"
for arg in "$@"; do
	case "${arg}" in
		--release)
			continue
			;;
		--release=*)
			RELEASE_NUMBER="${arg#*=}"
			;;
	esac
done
if [[ -z "${RELEASE_NUMBER}" ]] && [[ "${2:-}" == --release ]] && [[ "${3:-}" =~ ^[0-9]+$ ]]; then
	RELEASE_NUMBER="${3}"
elif [[ -z "${RELEASE_NUMBER}" ]] && [[ "${1:-}" =~ ^[0-9]+$ ]]; then
	RELEASE_NUMBER="${1}"
fi
if [[ -z "${RELEASE_NUMBER}" ]]; then
	RELEASE_NUMBER="$(planit_next_zip_release "${PLUGIN_SLUG}" "${PLUGIN_VERSION}" "${ZIP_OUTPUT_DIR}")"
fi
if [[ ! "${RELEASE_NUMBER}" =~ ^[0-9]+$ ]] || [[ "${RELEASE_NUMBER}" -lt 1 ]]; then
	echo "✗ Error: release number must be a positive integer (got: ${RELEASE_NUMBER})"
	exit 1
fi

ZIP_VERSION="${PLUGIN_VERSION}.${RELEASE_NUMBER}"
ZIP_NAME="${PLUGIN_SLUG}-${ZIP_VERSION}.zip"
ZIP_PATH="${ZIP_OUTPUT_DIR}/${ZIP_NAME}"
TEMP_DIR="${SCRIPT_DIR}/.zip-temp-$$"
TEMP_PLUGIN="${TEMP_DIR}/${PLUGIN_SLUG}"

cleanup() {
	if [[ -d "${TEMP_DIR}" ]]; then
		rm -rf "${TEMP_DIR}"
	fi
}
trap cleanup EXIT

echo "Creating WordPress plugin zip: ${ZIP_PATH}"
echo "  Plugin version: ${PLUGIN_VERSION}"
echo "  Release number: ${RELEASE_NUMBER} (zip version ${ZIP_VERSION})"
echo "  Install folder: ${PLUGIN_SLUG}/ (no version suffix)"

if [[ ! -f "${MAIN_FILE}" ]]; then
	echo "✗ Error: run from the planit-event-manager plugin root (planit-event-manager.php missing)."
	exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
	echo "✗ Error: 'zip' not found"
	exit 1
fi

mkdir -p "${ZIP_OUTPUT_DIR}" "${TEMP_PLUGIN}"

if command -v rsync >/dev/null 2>&1; then
	rsync -a \
		--exclude='.zip-temp-*' \
		--exclude='.git' \
		--exclude='.gitignore' \
		--exclude='.github' \
		--exclude='.cursorrules' \
		--exclude='.cursor' \
		--exclude='.vscode' \
		--exclude='.idea' \
		--exclude='node_modules' \
		--exclude='vendor' \
		--exclude='dist' \
		--exclude='Dist' \
		--exclude='build' \
		--exclude='assets' \
		--exclude='tests' \
		--exclude='.cache' \
		--exclude='*.log' \
		--exclude='.DS_Store' \
		--exclude='*.swp' \
		--exclude='*.swo' \
		--exclude='*~' \
		--exclude='*.tmp' \
		--exclude='*.temp' \
		--exclude='*.md' \
		--exclude='phpcs.xml' \
		--exclude='phpcs.xml.dist' \
		--exclude='phpunit.xml' \
		--exclude='phpunit.xml.dist' \
		--exclude='.phpunit.result.cache' \
		--exclude='.pcpignore' \
		--exclude='composer.json' \
		--exclude='composer.lock' \
		--exclude='PLUGIN-IDENTIFIER.txt' \
		--exclude='release-data.json' \
		--exclude='*.zip' \
		--exclude='*.sh' \
		--exclude='*.gz' \
		--exclude='*.tar' \
		--exclude='*.tar.gz' \
		--exclude='*.tgz' \
		--exclude='*.rar' \
		--exclude='*.7z' \
		--exclude='*.bz2' \
		--exclude='*.xz' \
		"${SCRIPT_DIR}/" "${TEMP_PLUGIN}/"
else
	echo "✗ Error: rsync is required for this script (macOS/Linux)."
	exit 1
fi

rm -f "${ZIP_PATH}"

# Belt-and-suspenders: never ship nested distribution archives.
find "${TEMP_PLUGIN}" -type f -name '*.zip' -delete

(
	cd "${TEMP_DIR}" || exit 1
	zip -qr "${ZIP_PATH}" "${PLUGIN_SLUG}" -x "*.zip" "*/*.zip" "*/*/*.zip" "*/*/*/*.zip"
)

echo "✓ Zip file created: ${ZIP_PATH}"
echo "  File size: $(ls -lh "${ZIP_PATH}" | awk '{print $5}')"
echo ""
echo "Verifying zip layout and exclusions..."

ZIP_LISTING=$( unzip -l "${ZIP_PATH}" 2>/dev/null || true )

if echo "${ZIP_LISTING}" | grep -qF "${PLUGIN_SLUG}/planit-event-manager.php"; then
	echo "✓ Confirmed: main file is under ${PLUGIN_SLUG}/"
else
	echo "✗ ERROR: expected ${PLUGIN_SLUG}/planit-event-manager.php — zip layout is wrong."
	exit 1
fi

if echo "${ZIP_LISTING}" | grep -qE "${PLUGIN_SLUG}-${PLUGIN_VERSION}(\.[0-9]+)?/"; then
	echo "✗ ERROR: zip contains a versioned install folder — WordPress must install to ${PLUGIN_SLUG}/ only."
	exit 1
else
	echo "✓ Confirmed: no version suffix on install folder"
fi

if echo "${ZIP_LISTING}" | grep -qE '^[[:space:]]+[0-9]+[[:space:]]+[0-9-]+[[:space:]]+[0-9:]+[[:space:]]+planit-event-manager\.php$'; then
	echo "✗ ERROR: planit-event-manager.php is at zip root (flat layout). WordPress may install planit-event-manager-1."
	exit 1
fi

if echo "${ZIP_LISTING}" | grep -qE '^[[:space:]]+[0-9]+[[:space:]]+[0-9-]+[[:space:]]+[0-9:]+[[:space:]].+\.zip$'; then
	echo "✗ ERROR: .zip files must not be included inside the distribution archive."
	echo "${ZIP_LISTING}" | grep -E '^[[:space:]]+[0-9]+[[:space:]]+[0-9-]+[[:space:]]+[0-9:]+[[:space:]].+\.zip$' || true
	exit 1
else
	echo "✓ Confirmed: no .zip files inside archive"
fi

if echo "${ZIP_LISTING}" | grep -qE '(\.cursorrules|\.cursor/|/\.git/|create-plugin-zip\.sh|\.sh$|tests/|phpcs\.xml|phpunit\.xml|\.pcpignore)'; then
	echo "⚠ WARNING: dev files may be present — review listing"
	echo "${ZIP_LISTING}" | grep -E '(\.cursorrules|\.cursor/|/\.git/|create-plugin-zip\.sh|\.sh$|tests/|phpcs\.xml|phpunit\.xml|\.pcpignore)' || true
else
	echo "✓ Confirmed: dev exclusions look good"
fi
