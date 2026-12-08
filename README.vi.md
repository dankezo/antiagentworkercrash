# AntiAgentWorkerCrash · Tiếng Việt

[English](README.md) · [简体中文](README.zh-CN.md) · [Français](README.fr.md) · [Русский](README.ru.md) · [Trang hướng dẫn](https://dankezo.github.io/antiagentworkercrash/)

## Chạy ngay: copy một dòng

> [!TIP]
> **Copy lệnh → dán vào Windows PowerShell → Enter.** Không cần Git hay quyền admin. Lệnh chỉ in hướng dẫn kiểm tra hồ sơ Edge đang dùng, không đổi cài đặt.

```powershell
& { $p = Join-Path ([IO.Path]::GetTempPath()) ('aawc-'+[guid]::NewGuid().ToString('N')+'.ps1'); try { Invoke-WebRequest 'https://raw.githubusercontent.com/dankezo/antiagentworkercrash/29864367fdbc1efc204f1835e3237dc5cebc6267/antiagent.ps1' -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 30 -OutFile $p -ErrorAction Stop; if ((Get-FileHash -LiteralPath $p -Algorithm SHA256 -ErrorAction Stop).Hash -ne 'E295C2E1258DBEA66EC09E5AFFD1F5641D697205D55D56B1561ED7F5F5E21CC3') { throw 'Download checksum mismatch; nothing was run.' }; & $p -Action CurrentProfile -Browser Edge } finally { if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p } } }
```

Dùng [trang chọn trình duyệt và lệnh](https://dankezo.github.io/antiagentworkercrash/?lang=vi#run) nếu cần Chrome, Firefox, Brave hoặc các tuỳ chọn mở một phiên, cài và hoàn tác.

Công cụ hỗ trợ chẩn đoán trên Windows, không phải bản vá lỗi trình duyệt. Không cần tạo hồ sơ mới cho các cách dưới đây.

1. **Ngay trong cửa sổ đang dùng:** Dùng lệnh `CurrentProfile` để xem địa chỉ trang cài đặt và tiện ích. Nếu nghi một tiện ích thông thường gây lỗi, tạm tắt đúng tiện ích đó, thử lại rồi bật lại. Đừng tắt tiện ích bảo mật hoặc do tổ chức quản lý. Công cụ không thể áp cờ khởi động vào tiến trình đang chạy.
2. **Thử một lần trên hồ sơ cũ:** Đọc phần cuối của **Profile Path** ở `edge://version`, `chrome://version` hoặc `brave://version`. Lưu công việc và thoát trình duyệt bằng menu Exit, rồi chạy `Session` bên dưới với đúng tên thư mục. Cờ tắt GPU chỉ dùng cho lần mở này; nếu lỗi quay lại ở phiên sau, có thể chạy lại. Không dùng `Session` cho Firefox.
3. **Giữ qua các lần mở sau:** Trong cài đặt trình duyệt, ghi lại trạng thái ban đầu của tăng tốc đồ hoạ, tắt nó và khởi động lại bình thường một lần. Sau đó không phải chạy lại lệnh. Firefox: trong phần Hiệu năng, bỏ chọn dùng cấu hình đề xuất để thấy tuỳ chọn tăng tốc. Cách này chỉ đáng thử với lỗi liên quan GPU và có thể ảnh hưởng nhiều hồ sơ Chromium. Muốn hoàn tác, trả thiết lập về trạng thái ban đầu rồi khởi động lại. Nếu thiết lập bị quản lý, không ghi đè.

```powershell
powershell -NoProfile -File .\antiagent.ps1 -Action CurrentProfile -Browser Edge
powershell -NoProfile -File .\antiagent.ps1 -Action Session -Browser Edge -ProfileDirectory "Profile 2"
```

Muốn thử hồ sơ riêng, xem [lệnh cài/mở/gỡ](README.md#optional-isolated-profile--install--launch--revert). `Revert` chỉ gỡ lối tắt riêng; không đổi thiết lập trình duyệt. Không tắt cảnh báo rò rỉ mật khẩu hoặc sửa Registry.
