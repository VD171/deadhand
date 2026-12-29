<!--
  ======================================================================
   DEADHAND  ::  panic wipe
   Crypto-shred of the FBE keys + factory reset on a configurable key-hold gesture. Ships DISARMED and in DRY_RUN.

   Copyright (C) 2026  VD171
   SPDX-License-Identifier: MIT

   Fork of nedorazrab0/abootloop (MIT). Free software under the MIT license;
   see LICENSE. NO WARRANTY: use is entirely at your own risk.

   Site           : https://vd171.ru
   Site           : https://vd.priv8.ru
   Site           : https://vd171.github.io/VD-Modules/
   Source         : https://github.com/VD171/deadhand
   GitHub         : @VD171 https://github.com/VD171
   XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
   Telegram       : @VD_Priv8 https://t.me/VD_Priv8
   Channel        : @Priv8_VD https://t.me/Priv8_VD
   Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
   E-mail         : vd.priv8@pm.me
  ======================================================================
-->

> **Languages:** [English](README.md) · [العربية](README.ar.md) · [Čeština](README.cs.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [فارسی](README.fa.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · Tiếng Việt · [中文](README.zh.md)

<p align="center">
  <img src="https://img.shields.io/badge/platform-KernelSU%20%7C%20APatch%20%7C%20Magisk-blue" alt="platform">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="license">
  <img src="https://img.shields.io/badge/trigger-Vol--%20%2B%20Vol%2B%20hold-orange" alt="trigger">
  <img src="https://img.shields.io/badge/result-CATASTROPHIC%20%26%20IRREVERSIBLE-red" alt="danger">
</p>

# deadhand

> Fork của [nedorazrab0/abootloop](https://github.com/Magisk-Modules-Alt-Repo/abootloop) (MIT).
> Mô-đun KernelSU / APatch / Magisk. Chỉ một chức năng duy nhất: **xóa sạch thiết bị** khi bạn
> **giữ đồng thời Giảm âm lượng + Tăng âm lượng trong 5 giây**.

---

## CẢNH BÁO, ĐỌC ĐIỀU NÀY TRƯỚC MỌI THỨ KHÁC

**Mô-đun này phá hủy TẤT CẢ dữ liệu trên thiết bị. Kết quả là THẢM KHỐC và KHÔNG THỂ ĐẢO NGƯỢC.**

- Không có nút "hoàn tác".
- Không thể khôi phục dữ liệu sau khi nó kích hoạt: các khóa mã hóa bị phá hủy, nên
  nội dung trở thành nhiễu toán học. Ngay cả pháp y cũng không lấy lại được.
- Một lần kích hoạt do vô ý có cái giá hệt như một lần thật: **một thiết bị bị xóa sạch**.
- Hãy đối xử với mô-đun này cẩn trọng như với một công cụ xóa sạch ổ đĩa. Bởi vì đó chính là bản
  chất của nó.

Nếu bạn không **hoàn toàn chắc chắn** rằng mình muốn điều này, **đừng kích hoạt nó và đừng
chuyển nó sang chế độ thực.** Bạn là người duy nhất chịu trách nhiệm về những gì xảy ra với
thiết bị của mình.

**Sao lưu mọi thứ quan trọng TRƯỚC KHI kích hoạt.** Sau đó bạn sẽ không thể.

---

## Nó làm gì

Khi **đã kích hoạt** và ở **chế độ thực**, khi phát hiện **Giảm âm lượng và Tăng âm lượng được
giữ đồng thời trong HOLD_SECONDS** (mặc định 5 giây), deadhand:

1. **Hủy khóa mã hóa (crypto-shred)**: ghi đè và xóa phần vật liệu khóa mã hóa của Android
   (FBE trong `/data/misc/vold`, khóa metadata trong `/metadata`, keystore, gatekeeper).
   Điều này khiến `userdata` không thể đọc được **ngay lập tức** và không thể đảo ngược.
2. **Khôi phục cài đặt gốc**: ghi lệnh `--wipe_data` vào BCB (bootloader control block, phân
   vùng `misc`) và khởi động lại vào recovery, nơi định dạng `userdata`.

Thả bất kỳ phím nào trước khi hết thời gian sẽ **hủy** nó. Chính việc giữ phím là khoảng thời
gian để bạn đổi ý.

### Tại sao làm theo cách này, mà không phải "ghi đè bằng dd"

Trên bộ nhớ hiện đại (eMMC/UFS có cân bằng hao mòn và dự phòng dung lượng), việc ghi đè phân
vùng **không** đảm bảo xóa sạch: các bản sao vật lý vẫn nằm ngoài tầm với của `dd`, nó chậm và
làm hao mòn bộ nhớ flash. Trên Android 10+ (FBE / mã hóa metadata), con đường **chất lượng** là
**hủy khóa mã hóa**: phá hủy các khóa AES được bọc bởi TEE. Không có khóa, văn bản mã hóa không
thể khôi phục ngay trong khoảnh khắc đó. Việc khôi phục cài đặt gốc được đưa vào như một cơ chế
thứ hai (thứ mà hệ thống gọi là "xóa mọi thứ"). Bảo đảm hai lớp cho chắc.

### Tại sao giữ hai phím, mà không phải nút Nguồn

Cơ chế kích hoạt là tổ hợp phím Âm lượng một cách có chủ đích. Trên Android 12+, hệ điều hành
chiếm lấy **các lần nhấn Nguồn nhanh** cho tính năng **SOS Khẩn cấp** của nó: nhấn Nguồn nhiều
lần thật nhanh sẽ bật trình quay số khẩn cấp (và có thể thực hiện cuộc gọi khẩn cấp). Vì vậy hệ
thống tranh giành các lần nhấn, và Nguồn vừa không đáng tin cậy vừa nguy hiểm khi dùng làm cơ
chế kích hoạt xóa. Các phím Âm lượng không bị chặn, không làm tối màn hình và được đọc rõ ràng.
Một thao tác **giữ hai nút** kéo dài cũng khó bị kích hoạt do vô ý hơn nhiều so với bất kỳ cử
chỉ một nút nào.

---

## Các rào chắn an toàn (tất cả đều bật theo mặc định)

Vì hành động này không thể đảo ngược, mô-đun được xuất xưởng ở trạng thái **khóa** và đòi hỏi
các bước có chủ ý để trở nên nguy hiểm:

| Rào chắn | Mặc định | Nó làm gì |
|---|---|---|
| **Đã tắt kích hoạt** (`ARMED=0`) | bật | Giữ tổ hợp phím **không làm gì cả**. Bạn phải kích hoạt nó một cách có chủ đích. |
| **Mô phỏng** (`DRY_RUN=1`) | bật | Dù đã kích hoạt, tổ hợp phím chỉ **rung và ghi nhật ký** "WOULD WIPE NOW". Không xóa. |
| **Giữ hai nút** (`HOLD_SECONDS=5`) | bật | Cần giữ **cả hai** phím Âm lượng **cùng nhau** trong suốt thời gian. Thả bất kỳ phím nào để hủy. |

Để mô-đun thực sự xóa, bạn phải **có chủ đích**: kích hoạt nó **và** đặt `DRY_RUN=0`. Hai công
tắc riêng biệt, để không một sự cố đơn lẻ nào là đủ.

Thiết bị rung một lần khi nó thấy cả hai phím được nhấn xuống (tín hiệu cho bạn biết việc giữ
phím đã bắt đầu). Nếu bạn tiếp tục giữ trong suốt thời gian, nó rung lần nữa và kích hoạt. Thả
ra để hủy.

---

## Cài đặt

1. Cài tệp zip qua KernelSU, APatch hoặc Magisk (Modules > Install from storage).
2. Khởi động lại. Daemon tự khởi động khi boot (nhưng ở trạng thái **đã tắt kích hoạt** và trong
   **mô phỏng**).

Nó không hỏi gì khi cài đặt và không chạm vào gì cho đến khi được kích hoạt.

---

## Cách dùng (theo thứ tự, đừng bỏ qua bước nào)

### 1. Kiểm tra trong chế độ mô phỏng (bắt buộc trước chế độ thực)

1. Kích hoạt nó bằng nút **Action** trên màn hình mô-đun trong trình quản lý (KernelSU/APatch/Magisk).
   Vì `DRY_RUN=1`, điều này an toàn.
2. Giữ Giảm âm lượng + Tăng âm lượng cùng nhau trong 5 giây.
3. Kiểm tra nhật ký:

   ```
   su -c 'tail -f /data/adb/deadhand/deadhand.log'
   ```

   Bạn sẽ thấy `WOULD WIPE NOW (no action taken)`. Nếu nó hiện ra, việc phát hiện hoạt động trên
   thiết bị **của bạn**. Nếu không, hãy kiểm tra nhật ký để tìm dòng "hold ... to trigger" và
   điều chỉnh `HOLD_SECONDS`, rồi thử lại. **Tuyệt đối không** chuyển sang chế độ thực nếu chưa
   thấy cơ chế kích hoạt xuất hiện trong nhật ký ở chế độ mô phỏng.

### 2. Chuyển sang chế độ thực (nguy hiểm)

Chỉ sau khi đã xác thực trong mô phỏng:

```sh
su -c 'sed -i "s/^DRY_RUN=.*/DRY_RUN=0/" /data/adb/deadhand/config'
```

Kể từ đây, khi mô-đun **đã kích hoạt**, giữ tổ hợp phím trong HOLD_SECONDS sẽ **xóa sạch thiết
bị**.

### 3. Kích hoạt / tắt kích hoạt hằng ngày

Dùng nút **Action** trên màn hình mô-đun (KernelSU/APatch/Magisk). Nó chuyển đổi giữa đã kích hoạt/đã tắt
kích hoạt và hiển thị trạng thái hiện tại + các dòng nhật ký gần nhất. Hãy giữ nó ở trạng thái
**đã tắt kích hoạt** bất cứ khi nào bạn không ở trong tình huống đáng để chấp nhận rủi ro.

---

## Cấu hình

Tệp: `/data/adb/deadhand/config`

| Khóa | Mặc định | Mô tả |
|---|---|---|
| `ARMED` | `0` | `1` kích hoạt. Nên dùng nút Action. |
| `DRY_RUN` | `1` | `1` mô phỏng (chỉ ghi nhật ký). `0` = **chế độ thực, xóa sạch**. |
| `HOLD_SECONDS` | `5` (≥ 3) | Cả hai phím Âm lượng phải được giữ cùng nhau bao lâu để kích hoạt. |
| `WIPE_REASON` | `deadhand` | Nhãn được ghi vào lệnh recovery. |

`ARMED` và `DRY_RUN` có hiệu lực ngay lập tức. Đã đổi `HOLD_SECONDS`? khởi động lại (daemon đọc nó khi boot).

---

## Cách hủy

Thả **một trong hai** phím Âm lượng trước khi hết HOLD_SECONDS. Việc xóa chỉ bắt đầu khi cả hai
phím đã được giữ cùng nhau trong suốt thời gian, sau thời điểm đó nó **không thể dừng lại**.

---

## Gỡ cài đặt

Xóa mô-đun khỏi trình quản lý và khởi động lại. Tùy chọn, xóa sạch trạng thái:

```sh
su -c 'rm -rf /data/adb/deadhand'
```

---

## Giới hạn và trách nhiệm

- Việc phát hiện phím dựa vào `getevent`, **luôn luôn** kiểm tra trong mô phỏng trên thiết bị
  của bạn trước khi chuyển sang chế độ thực. Daemon đọc tất cả các nút đầu vào, nên nó không phụ
  thuộc vào việc đoán nút nào mang các phím Âm lượng.
- Chế độ ngủ sâu khi tắt màn hình có thể làm trễ một daemon ở không gian người dùng, xác thực cử
  chỉ trong DRY_RUN trên chính thiết bị của bạn (kể cả khi tắt màn hình) là cách để xác nhận nó
  hoạt động đúng ở đó.
- Việc ghi BCB và hủy khóa mã hóa khác nhau tùy nhà sản xuất/ROM. Hủy khóa mã hóa đã khiến dữ
  liệu không thể khôi phục ngay cả khi việc khôi phục cài đặt gốc trong recovery thất bại.
- Không có bảo hành dưới bất kỳ hình thức nào (xem LICENSE). Việc sử dụng là **rủi ro của chính
  bạn**. Tác giả không chịu trách nhiệm về mất dữ liệu, lạm dụng, hoặc kích hoạt do vô ý.
- Đừng cài đặt cái này lên một thiết bị không phải của bạn, cũng không lên thiết bị của người
  khác mà không có sự đồng ý rõ ràng, có hiểu biết của họ.

---

## Ghi công

Fork của **abootloop** bởi [nedorazrab0](https://github.com/Magisk-Modules-Alt-Repo/abootloop),
theo giấy phép MIT. Khung phát hiện phím bằng `getevent` đến từ đó, cơ chế kích hoạt giữ hai
phím, việc hủy khóa mã hóa, việc khôi phục cài đặt gốc và các rào chắn an toàn thuộc về fork
này.

## Xem thêm

- **[COPG-VD](https://github.com/VD171/COPG-VD)**: giả mạo dấu vân tay thiết bị toàn cục / Play Integrity, cho toàn thiết bị với phạm vi theo từng ứng dụng và một WebUI.
- **[VDBackup](https://github.com/VD171/VD-Backup)**: sao lưu và khôi phục toàn bộ ứng dụng và dữ liệu với quyền root, điều khiển hoàn toàn từ một WebUI.
- **[VD-dropbear](https://github.com/VD171/VD-dropbear)**: một daemon SSH có quyền root độc lập (Dropbear).
- **[VD-Installer](https://github.com/VD171/VD-Installer)**: một trình cài đặt APK sideload bằng root mượt mà (đơn/hàng loạt/split), WebUI KernelSU/APatch/Magisk.
- **[VDGoogle](https://github.com/VD171/VD-Google)**: các dịch vụ Google của bạn (RCS, Wallet, chứng thực Play Integrity), đọc ngay trên thiết bị mà không cần internet.
- **[VDInfos](https://github.com/VD171/VD-Infos)**: một trình gỡ lỗi phương pháp thiết bị, đọc từng mục qua mọi phương pháp có thể đọc nó và so sánh chúng cạnh nhau.
- **[VDLiveUpdate](https://github.com/VD171/VDLiveUpdate)**: một engine tự cập nhật tăng dần, không cần flash, nhúng vào các mô-đun KernelSU/APatch/Magisk.
- **[VD-Modules](https://github.com/VD171/VD-Modules)**: ngôi nhà và danh mục của hệ sinh thái Android của VD171.
- **[@VictorGabriel7Dev/build.prop](https://github.com/VictorGabriel7Dev/build.prop)**: một tập dữ liệu dấu vân tay `build.prop` của Pixel (fork của [@T3SL4](https://github.com/0x11DFE)).
- **[@VictorGabriel7Dev/mtproto-store](https://github.com/VictorGabriel7Dev/mtproto-store)**: dùng Telegram làm kho lưu trữ đối tượng từ một Go CLI nhỏ gọn.

## Liên hệ

- https://vd171.ru
- https://vd.priv8.ru
- https://vd171.github.io/VD-Modules/
- **Telegram:** @VD_Priv8 https://t.me/VD_Priv8
- **Channel:** @Priv8_VD https://t.me/Priv8_VD
- **Discord:** @VD.Priv8 https://discord.com/users/1296831918989639721
- **E-mail:** vd.priv8@pm.me
- **XDA-Developers:** @VD171 https://xdaforums.com/m/vd171.4699873/
- **GitHub:** @VD171 https://github.com/VD171

## Giấy phép

deadhand được cấp phép theo giấy phép MIT, kế thừa từ abootloop thượng nguồn. Xem [LICENSE](LICENSE).
Nó được cung cấp MÀ KHÔNG CÓ BẢO HÀNH DƯỚI BẤT KỲ HÌNH THỨC NÀO, việc sử dụng hoàn toàn là rủi ro của chính bạn.

## Thương hiệu

Android, KernelSU, APatch và Magisk thuộc về các chủ sở hữu tương ứng của chúng. Dự án này độc
lập và không liên kết với hoặc được chứng thực bởi họ.

## Thẻ

`android` `root` `kernelsu` `apatch` `magisk` `security` `anti-theft` `panic` `wipe` `anti-forensics` `deadhand`

---

📣 **Tham gia kênh để nhận cập nhật:** @Priv8_VD https://t.me/Priv8_VD
