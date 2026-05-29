#!/usr/bin/env bash

generate_qrcode() {
    local data="${1}"
    local output_path="${2:-}"

    if command -v qrencode &>/dev/null; then
        if [[ -n "${output_path}" ]]; then
            qrencode -t PNG -o "${output_path}" "${data}"
            log_info "QR code saved to: ${output_path}"
        else
            qrencode -t ANSIUTF8 "${data}"
        fi
    elif command -v python3 &>/dev/null && python3 -c "import qrcode" &>/dev/null 2>&1; then
        python3 << PYQR
import qrcode, sys
qr = qrcode.QRCode(version=1, box_size=1, border=1)
qr.add_data('${data}')
qr.make(fit=True)
qr.print_ascii(invert=True)
PYQR
    else
        log_warn "QR code generation requires qrencode or python3-qrcode"
        log_info "Config URL: ${data}"
    fi
}

install_qrcode_tool() {
    if ! command -v qrencode &>/dev/null; then
        ${PKG_MANAGER} install -y -qq qrencode 2>/dev/null || \
        pip3 install qrcode[pil] 2>/dev/null || \
        log_warn "Could not install QR code tool"
    fi
}
