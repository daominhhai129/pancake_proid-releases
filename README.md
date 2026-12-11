# Pancake Light Redesign — Tự động build CRX3 & cập nhật qua Chrome Policy

## Cấu trúc
- `pancake-redesign/` — mã nguồn extension (Manifest V3).
- `.github/workflows/release.yml` — tự động ký `.crx` (CRX3), tạo `update.xml` và đẩy lên GitHub Pages (`daominhhai129/pancake_proid-releases`) mỗi khi bạn `git push`.
- `deploy/` — bộ cài đặt Policy cho máy nhân viên Windows (`install-chrome-policy.ps1`, `install-chrome-policy.reg`, `uninstall-chrome-policy.reg`).

## Cách phát hành bản cập nhật mới (không cần đóng gói hay upload tay)
1. Sửa code trong `pancake-redesign/`.
2. Tăng `"version"` trong `pancake-redesign/manifest.json` (ví dụ `1.7.1` -> `1.7.2`).
3. Commit và `git push`.
4. GitHub Actions tự chạy, ký `pancake-redesign.crx` với khóa bí mật cố định (`CRX_PRIVATE_KEY`), cập nhật `update.xml` trên GitHub Pages, và tạo GitHub Release. Các máy nhân viên tự nhận bản mới trong chu kỳ kiểm tra của Chrome (hoặc ngay khi bấm **Update** trong `chrome://extensions` ở chế độ Developer mode / khởi động lại Chrome).

## Lưu ý quan trọng trên Windows (Workgroup vs Domain / Chrome Enterprise Core)
Google Chrome trên Windows chỉ cho phép ép cài (`ExtensionInstallForcelist`) extension tự host ngoài Chrome Web Store khi máy thuộc một trong 3 trường hợp:
1. Join **Active Directory**, hoặc
2. Join **Microsoft Entra ID (Azure AD)**, hoặc
3. Đã gắn **Chrome Enterprise Core** (miễn phí \$0 từ Google, chỉ cần xác minh tên miền như `proid.vn` tại `admin.google.com` để lấy `EnrollmentToken`).

Chạy `deploy/install-chrome-policy.ps1` với quyền **Run as Administrator**:
```powershell
.\install-chrome-policy.ps1 -EnrollmentToken "DAN_TOKEN_VAO_DAY"
```
(Nếu máy đã join Domain hoặc Entra ID, bỏ tham số `-EnrollmentToken`).
