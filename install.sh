#!/bin/bash
# 최신 공개 릴리스의 My Notebook을 이 Mac의 /Applications에 설치하거나 업데이트한다.
#
#   curl -fsSL https://raw.githubusercontent.com/sudal26/my-notebook-releases/main/install.sh | bash
#
# MY_NOTEBOOK_INSTALL_DIR로 설치 폴더를 바꿀 수 있다. curl로 받은 파일에는 격리
# 속성이 붙지 않으므로 처음 열 때 Gatekeeper 확인 창이 뜨지 않는다.
set -euo pipefail

readonly repo="sudal26/my-notebook-releases"
readonly app="My Notebook.app"

fail() {
	echo "$1" >&2
	exit 1
}

cleanup() {
	if [[ -d "$work/mnt" ]]; then
		hdiutil detach -quiet "$work/mnt" || true
	fi
	rm -rf "$work"
}

main() {
	local install_dir="${MY_NOTEBOOK_INSTALL_DIR:-/Applications}"
	local target="$install_dir/$app"

	[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] ||
		fail "Apple Silicon Mac에서만 설치할 수 있습니다."
	[[ -d "$install_dir" ]] || fail "설치 폴더가 없습니다: $install_dir"

	# releases/latest는 최신 태그 페이지로 리디렉션된다.
	local latest tag version
	latest="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")"
	tag="${latest##*/}"
	[[ "$tag" == v[0-9]* ]] || fail "최신 릴리스를 찾지 못했습니다."
	version="${tag#v}"

	if [[ -e "$target" ]]; then
		local current answer
		current="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$target/Contents/Info.plist" 2>/dev/null || echo "알 수 없는 버전")"
		read -r -p "$target ($current)이 이미 있습니다. $version(으)로 바꿀까요? [y/N] " answer </dev/tty ||
			fail "확인할 터미널이 없어 설치를 취소했습니다."
		if [[ "$answer" != [yY]* ]]; then
			echo "설치를 취소했습니다."
			return
		fi
	fi

	local dmg="My.Notebook_${version}_aarch64.dmg"
	local url="https://github.com/$repo/releases/download/$tag/$dmg"
	work="$(mktemp -d)"
	trap cleanup EXIT

	echo "My Notebook $version 내려받는 중"
	curl -fL --progress-bar -o "$work/$dmg" "$url"
	curl -fsSL -o "$work/$dmg.sha256" "$url.sha256"
	(cd "$work" && shasum -a 256 -c "$dmg.sha256" >/dev/null) ||
		fail "체크섬이 맞지 않아 설치를 중단합니다."

	hdiutil attach -quiet -nobrowse -noautoopen -readonly -mountpoint "$work/mnt" "$work/$dmg"
	[[ -d "$work/mnt/$app" ]] || fail "DMG에 ${app}이 없습니다."

	local sudo=""
	if [[ ! -w "$install_dir" ]]; then
		echo "${install_dir}에 쓸 권한이 없어 sudo로 복사합니다. 관리자 암호를 입력하세요."
		sudo="sudo"
	fi
	$sudo rm -rf "$target"
	$sudo ditto "$work/mnt/$app" "$target"

	echo "설치했습니다: $target ($version)"
}

work=""
main "$@"
