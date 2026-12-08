#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$ROOT/TimelineApp.xcodeproj"
DERIVED_DATA="$ROOT/.build/ci"
RESOLVED="$PROJECT/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"

simulator_id() {
    if [[ -n "${SIMULATOR_ID:-}" ]]; then
        echo "$SIMULATOR_ID"
        return
    fi
    xcrun simctl list devices available iPhone \
        | grep -oE '[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}' \
        | tail -1
}

run() {
    if command -v xcbeautify >/dev/null 2>&1; then
        "$@" | xcbeautify --disable-logging
    else
        "$@"
    fi
}

resolve_packages() {
    echo ""
    echo "▶ Resolvendo as dependências"
    if [[ "${LATEST_PACKAGES:-0}" == "1" ]]; then
        rm -f "$RESOLVED"
    fi
    xcodebuild -resolvePackageDependencies \
        -project "$PROJECT" \
        -scheme TimelineApp \
        -derivedDataPath "$DERIVED_DATA" \
        -skipPackagePluginValidation > /dev/null
    echo "HTTPContractKit $(/usr/bin/python3 -c "import json,sys; print(next(p['state'].get('version') or p['state'].get('revision') for p in json.load(open(sys.argv[1]))['pins'] if p['identity'] == 'httpcontractkit'))" "$RESOLVED")"
}

test_library() {
    local device_id checkout source
    device_id="$(simulator_id)"
    if [[ -z "$device_id" ]]; then
        echo "Nenhum simulador de iPhone disponível. Instale um pelo Xcode (Settings ▸ Components)."
        exit 1
    fi
    resolve_packages
    checkout="$DERIVED_DATA/SourcePackages/checkouts/HTTPContractKit"
    source="$ROOT/.build/HTTPContractKit"
    rm -rf "$source"
    mkdir -p "$source"
    # Copia a versão resolvida pelo app, para testar exatamente o que o app usa sem mexer no cache do SwiftPM.
    (cd "$checkout" && tar --exclude .git -cf - .) | (cd "$source" && tar -xf -)
    echo ""
    echo "▶ Testando o HTTPContractKit (versão usada pelo app) no simulador"
    echo "Simulador: $(xcrun simctl list devices | grep "$device_id" | sed 's/^ *//')"
    xcrun simctl bootstatus "$device_id" -b > /dev/null
    (cd "$source" && run xcodebuild test \
        -scheme HTTPContractKit \
        -destination "id=$device_id" \
        -derivedDataPath "$ROOT/.build/ci-library" \
        -parallel-testing-enabled NO \
        -skipPackagePluginValidation)
    echo "✅ Testes do HTTPContractKit OK"
}

build_app() {
    resolve_packages
    echo ""
    echo "▶ Compilando o TimelineApp para iPhone"
    run xcodebuild build \
        -project "$PROJECT" \
        -scheme TimelineApp \
        -destination "generic/platform=iOS" \
        -derivedDataPath "$DERIVED_DATA" \
        -skipPackagePluginValidation \
        CODE_SIGNING_ALLOWED=NO
    echo "✅ TimelineApp compilado"
}

test_app() {
    local device_id
    device_id="$(simulator_id)"
    if [[ -z "$device_id" ]]; then
        echo "Nenhum simulador de iPhone disponível. Instale um pelo Xcode (Settings ▸ Components)."
        exit 1
    fi
    resolve_packages
    echo ""
    echo "▶ Testando o TimelineApp no simulador"
    echo "Simulador: $(xcrun simctl list devices | grep "$device_id" | sed 's/^ *//')"
    xcrun simctl bootstatus "$device_id" -b > /dev/null
    run xcodebuild test \
        -project "$PROJECT" \
        -scheme TimelineApp \
        -destination "id=$device_id" \
        -derivedDataPath "$DERIVED_DATA" \
        -parallel-testing-enabled NO \
        -skipPackagePluginValidation
    echo "✅ Testes do TimelineApp OK"
}

case "${1:-all}" in
    library) test_library ;;
    build) build_app ;;
    test) test_app ;;
    all)
        LATEST_PACKAGES=1 test_library
        LATEST_PACKAGES=0 build_app
        LATEST_PACKAGES=0 test_app
        echo ""
        echo "✅ Ecossistema OK: HTTPContractKit testado, TimelineApp compilado e testado"
        ;;
    *)
        echo "Uso: $0 [all|library|build|test]"
        exit 1
        ;;
esac
