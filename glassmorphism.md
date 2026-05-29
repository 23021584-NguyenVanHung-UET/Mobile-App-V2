# Hướng dẫn thiết kế Glassmorphism trong Flutter

> Tài liệu tổng hợp từ tài liệu chính thức của Flutter (`BackdropFilter`), các package `glassmorphism` & `blur` trên pub.dev, và các nguyên tắc thiết kế UI/UX mới nhất (Nielsen Norman Group, Ramotion, Apple Liquid Glass 2025).

---

## 1. Glassmorphism là gì?

Glassmorphism (hiệu ứng "kính mờ") là phong cách thiết kế giao diện mô phỏng **tấm kính mờ phủ sương**. Nó tạo ra cảm giác chiều sâu bằng cách xếp lớp các thành phần bán trong suốt lên trên nền có màu sắc hoặc họa tiết.

Bốn đặc trưng cốt lõi:

1. **Trong suốt (Translucency)** — phần nền phía sau "lờ mờ" hiện ra qua bề mặt.
2. **Làm mờ nền (Background blur)** — chính là hiệu ứng "frosted glass", thứ phân biệt glassmorphism với một thẻ trong suốt bình thường.
3. **Viền mảnh và sáng (Subtle light border)** — đường viền nhẹ giúp tấm kính "nổi" lên khỏi nền.
4. **Đổ bóng mềm (Soft shadow)** — bóng nhẹ, lan tỏa, tạo cảm giác trôi nổi trên không.

Phong cách này phổ biến từ khoảng 2020–2021 khi Apple đưa vào macOS Big Sur và iOS, sau đó Microsoft áp dụng vào Fluent Design của Windows 11. Năm 2025, Apple nâng tầm với "Liquid Glass" trong iOS 26 / macOS Tahoe, đưa độ trong suốt vào slider, nút bấm và sidebar.

---

## 2. Nguyên lý kỹ thuật cốt lõi: `BackdropFilter`

Trong Flutter, "linh hồn" của glassmorphism là widget **`BackdropFilter`**. Nó áp một bộ lọc (filter) lên **toàn bộ nội dung đã được vẽ phía sau nó**, rồi mới vẽ widget con lên trên.

### Cách hoạt động

- Filter chỉ áp dụng trong vùng clip của widget cha/tổ tiên. **Nếu không có clip, filter sẽ áp lên toàn màn hình** — đây là lỗi thường gặp nhất.
- Vì vậy bạn gần như **luôn phải bọc `BackdropFilter` trong một widget clip** (ví dụ `ClipRRect` hoặc `ClipRect`) để giới hạn vùng làm mờ đúng bằng tấm kính.
- Kết quả của filter được trộn lại vào nền qua `blendMode` (mặc định `BlendMode.srcOver`, hợp với hầu hết trường hợp).

### Ví dụ chuẩn từ tài liệu Flutter

```dart
Stack(
  fit: StackFit.expand,
  children: <Widget>[
    Text('0' * 10000), // nội dung nền
    Center(
      child: ClipRect( // <-- clip đúng bằng Container 200x200 bên dưới
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 5.0,
            sigmaY: 5.0,
          ),
          child: Container(
            alignment: Alignment.center,
            width: 200.0,
            height: 200.0,
            child: const Text('Hello World'),
          ),
        ),
      ),
    ),
  ],
)
```

> Cần `import 'dart:ui' as ui;` để dùng `ui.ImageFilter.blur`.

### Lưu ý hiệu năng quan trọng

- `BackdropFilter` là hiệu ứng **tốn kém**, đặc biệt với filter phi cục bộ như blur.
- Nếu bạn chỉ cần làm mờ **một widget riêng lẻ** (chứ không phải làm mờ mọi thứ *phía dưới* nó), hãy dùng **`ImageFiltered`** thay vì `BackdropFilter`. Nó vừa dễ dùng hơn vừa rẻ hơn nhiều.

```dart
// Cách RẺ khi chỉ blur 1 widget:
ImageFiltered(
  imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
  child: Image.asset('image.png'),
)
```

- Với **nhiều tấm kính cùng lúc** (ví dụ danh sách dài), dùng `BackdropGroup` + `BackdropFilter.grouped` để engine chỉ thực hiện một thao tác blur duy nhất, giảm chi phí đáng kể:

```dart
BackdropGroup(
  child: ListView.builder(
    itemCount: 60,
    itemBuilder: (context, index) {
      return ClipRect(
        child: BackdropFilter.grouped(
          filter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            color: Colors.black.withValues(alpha: 0.2),
            height: 200,
            child: const Text('Blur item'),
          ),
        ),
      );
    },
  ),
)
```

---

## 3. Tự xây một "Glass Card" từ con số 0

Đây là công thức đầy đủ kết hợp cả 4 đặc trưng. Hiểu cái này thì bạn không cần package nào cả.

```dart
import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;
  final double borderRadius;
  final double blur;

  const GlassCard({
    super.key,
    required this.child,
    this.width = 320,
    this.height = 200,
    this.borderRadius = 20,
    this.blur = 15,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect( // 1) Clip để blur không tràn ra toàn màn hình
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter( // 2) Làm mờ nền phía sau
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            // 3) Lớp phủ bán trong suốt (giữ opacity ~ 0.1–0.2)
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.05),
              ],
            ),
            // 4) Viền mảnh, sáng
            border: Border.all(
              width: 1.5,
              color: Colors.white.withOpacity(0.25),
            ),
            // 5) Bóng mềm, lan tỏa
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
```

Dùng nó trên một nền có gradient hoặc ảnh:

```dart
Stack(
  children: [
    // Nền cần có màu/họa tiết — glass chỉ đẹp khi có thứ gì đó để "nhìn xuyên qua"
    Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ),
    Center(
      child: GlassCard(
        child: Center(
          child: Text(
            'Glassmorphism',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
        ),
      ),
    ),
  ],
)
```

---

## 4. Dùng package có sẵn

### 4.1. Package `glassmorphism` (v3.0.0)

Đơn giản hóa việc tạo glass container. Cài đặt:

```yaml
dependencies:
  glassmorphism: ^3.0.0
```

**`GlassmorphicContainer`** — kích thước cố định:

```dart
GlassmorphicContainer(
  width: 350,
  height: 350,
  borderRadius: 20,
  blur: 20,
  alignment: Alignment.bottomCenter,
  border: 2,
  linearGradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFFffffff).withOpacity(0.1),
      const Color(0xFFFFFFFF).withOpacity(0.05),
    ],
    stops: const [0.1, 1],
  ),
  borderGradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFFffffff).withOpacity(0.5),
      const Color(0xFFFFFFFF).withOpacity(0.5),
    ],
  ),
  child: null,
)
```

**`GlassmorphicFlexContainer`** — co giãn theo kích thước widget con (responsive), thay `width/height` bằng `padding`.

Các tham số chính:

| Tham số | Kiểu | Vai trò |
|---|---|---|
| `height`, `width` | double | Kích thước (bắt buộc với Container thường) |
| `borderRadius` | double | Bo góc |
| `blur` | double | Độ mờ nền |
| `border` | double | Độ dày viền |
| `linearGradient` | LinearGradient | Màu nền bán trong suốt của tấm kính |
| `borderGradient` | LinearGradient | Màu gradient cho viền |
| `child` | Widget | Nội dung bên trong (tùy chọn) |
| `alignment` | Alignment | Căn lề (mặc định topLeft) |
| `padding`, `margin` | EdgeInsets | Khoảng đệm/lề |

### 4.2. Package `blur` (v4.0.2)

Linh hoạt hơn cho việc làm mờ bất kỳ widget nào, có sẵn extension tiện lợi. Cài đặt:

```yaml
dependencies:
  blur: ^4.0.2
```

```dart
import 'package:blur/blur.dart';
```

**Widget `Blur` cơ bản:**

```dart
Blur(
  blur: 2.5,
  blurColor: Theme.of(context).primaryColor,
  child: Padding(
    padding: const EdgeInsets.all(8.0),
    child: Text('Blur', style: Theme.of(context).textTheme.displaySmall),
  ),
)
```

**Extension `.blurred()` trên ảnh:**

```dart
Image.asset('assets/cat.png').blurred(
  colorOpacity: 0.2,
  borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
  blur: 5,
  overlay: Text('Cat', style: theme.textTheme.displayMedium),
)
```

**`.frosted()` — làm mờ phần nền phía sau widget (gần nhất với glassmorphism):**

```dart
Stack(
  alignment: Alignment.center,
  children: [
    Image.asset('assets/cat.png', scale: 3.5),
    Text('Frost', style: theme.textTheme.headlineMedium).frosted(
      blur: 5,
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(8),
    ),
  ],
)
```

### So sánh nhanh

| Tiêu chí | Tự viết (`BackdropFilter`) | `glassmorphism` | `blur` |
|---|---|---|---|
| Kiểm soát | Tối đa | Cao (qua tham số) | Trung bình–cao |
| Dễ dùng | Trung bình | Rất dễ | Dễ |
| Gradient viền | Tự code | Có sẵn | Không sẵn |
| Làm mờ ảnh trực tiếp | Tự code | Không | Có (`.blurred`) |
| Phù hợp khi | Cần tối ưu/tùy biến sâu | Card kính tiêu chuẩn | Blur linh hoạt nhiều loại widget |

---

## 5. Nguyên tắc thiết kế (để glass đẹp và dùng được)

Đẹp về mặt kỹ thuật chưa đủ — đây là các quy tắc đúc kết từ NN/g, Ramotion và cộng đồng thiết kế 2025.

### Nên làm ✅

- **Giữ độ trong suốt dưới 30–40%.** Trong quá sẽ mất khả năng đọc.
- **Đặt trên nền tương phản mạnh** — gradient sặc sỡ hoặc ảnh nhiều màu. Tấm kính chỉ có ý nghĩa khi có thứ gì đó phía sau để nhìn xuyên qua.
- **Bóng mềm, lan tỏa** để giữ cảm giác "trôi nổi".
- **Dùng tiết chế** — chỉ 1–2 tấm kính mỗi màn hình là đủ. Glassmorphism nên làm rõ, không phải để trang trí.
- **Lớp phủ mờ phía sau text** (semi-opaque overlay) để đảm bảo chữ luôn đọc được.
- **Tạo phân cấp thị giác**: blur tự nhiên hướng sự chú ý bằng cách tách vùng sắc nét (tiêu điểm) khỏi vùng mờ.

### Nên tránh ❌

- Form nhiều chữ, bảng dữ liệu dày đặc, giao diện cần đọc tối đa.
- Các thẻ chồng lên nhau với độ tương phản thấp.
- Quá nhiều lớp kính cùng lúc (rối + tốn hiệu năng).
- Hy sinh khả năng tiếp cận (accessibility) — **tương phản luôn là vua**.

### Khả năng tiếp cận (Accessibility)

- Tuân thủ tỉ lệ tương phản tối thiểu của WCAG cho text trên nền kính.
- Cân nhắc media query `prefers-reduced-transparency`: với người dùng bật chế độ giảm trong suốt, hãy thay tấm kính bằng nền đặc.
- Kiểm thử trên nhiều điều kiện ánh sáng, kích thước màn hình và nhóm người dùng khác nhau.

### Gợi ý giá trị blur/opacity

- **Blur (sigma):** 5–10 cho hiệu ứng nhẹ; 15–25 cho frosted rõ rệt; 30–40 cho danh sách lớn (dùng kèm `BackdropGroup`).
- **Opacity nền kính:** 0.05–0.20 (gradient từ sáng → tối nhẹ tạo chiều sâu).
- **Opacity viền:** 0.20–0.50, màu trắng để mô phỏng ánh sáng phản chiếu trên cạnh kính.

---

## 6. Checklist triển khai

- [ ] Có nền màu/họa tiết tương phản phía sau?
- [ ] Đã bọc `BackdropFilter` trong widget clip (`ClipRRect`/`ClipRect`)?
- [ ] Blur sigma hợp lý (không quá cao gây giật)?
- [ ] Lớp phủ bán trong suốt giữ opacity ≤ 0.4?
- [ ] Viền mảnh + bóng mềm để tạo cảm giác trôi nổi?
- [ ] Chữ trên kính vẫn đạt tương phản WCAG?
- [ ] Chỉ dùng tiết chế (1–2 tấm/màn hình)?
- [ ] Nếu blur nhiều widget rời rạc → dùng `ImageFiltered`/`BackdropGroup` để tối ưu?

---

## Nguồn tham khảo

- Flutter API — `BackdropFilter` class (api.flutter.dev)
- pub.dev — package `glassmorphism` v3.0.0
- pub.dev — package `blur` v4.0.2
- Nielsen Norman Group — *Glassmorphism: Definition and Best Practices*
- Ramotion — *What is Glassmorphism: Principles, Practices & Examples*
- Các phân tích xu hướng thiết kế 2025 (Adaptive Glass, Apple Liquid Glass)

# Hệ thống Button — App SOC Navy + Glassmorphism

> Hướng dẫn thiết kế nút cho app bảo mật (SIEM/SOAR/TI/EDR/WAF/NIPS/DLP) theo phong cách navy dark-first + glassmorphism.
> Nguyên tắc xuyên suốt: **kính tối đa ở chỗ an toàn, đặc và rõ ở chỗ quan trọng** — nhìn vào là hiểu nút làm gì.

---

## 1. Triết lý: glass ở đâu, đặc ở đâu?

Bạn muốn glassmorphism nhiều nhất có thể — hoàn toàn được, nhưng với app SOC có một ranh giới phải tôn trọng: **hành động càng hệ trọng, nút càng phải rõ ràng, không được mờ ảo.**

Glass đẹp vì nó "lùi lại", hòa vào nền. Đó chính là lý do nó **không hợp** với nút mà người dùng buộc phải thấy ngay và không được bấm nhầm — như "Cô lập host", "Chặn IP", "Chạy playbook". Một nút "Block all traffic" mà mờ như sương thì đó là lỗi thiết kế, không phải phong cách.

Quy tắc vàng:

| Loại hành động | Kiểu nút | Glass? |
|---|---|---|
| Hành động chính của màn (1 nút/màn) | Primary đặc | ❌ Đặc, tương phản cao |
| Hành động phá hủy / hệ trọng | Danger | ❌ Đặc + màu đỏ + xác nhận |
| Hành động phụ trợ | Secondary | ✅ Glass |
| Hành động nhẹ / tùy chọn | Ghost / Text | ✅ Trong suốt |
| Icon nav / toolbar / close / refresh | Icon button | ✅ Glass |
| Chuyển tab / lọc | Segmented / Chip | ✅ Glass |

Diễn giải ngắn: **glass phủ ~70% số nút trong app** (phụ trợ, toolbar, lọc, nav) — đủ để "nhiều nhất có thể". Chỉ ~30% còn lại (primary + danger) là đặc, và đó đúng là những nút cần nổi bật nhất.

Một lưu ý nền tảng: **glass chỉ "ra chất kính" khi có thứ gì đó phía sau để nhìn xuyên qua.** Nút glass đặt trên nền gradient/glow (màn marketing, header) sẽ lung linh; đặt trên surface đặc phẳng (`#0F1729`) thì gần như không thấy hiệu ứng — lúc đó dùng nền bán trong suốt thay vì blur thật (vừa đẹp hơn vừa nhẹ máy).

---

## 2. Phân cấp nút (5 cấp)

### 2.1. Primary — nút chính (ĐẶC)

Mỗi màn chỉ nên có **một** nút primary. Đây là hành động bạn muốn người dùng làm tiếp theo: "Tiếp tục", "Chạy truy vấn", "Lưu thay đổi".

- Nền: đặc, màu xanh tương tác `#3B82F6` hoặc gradient navy `#2E6BE6 → #1E3A8A`.
- Chữ: trắng `#FFFFFF`, weight 500.
- Bo góc: 14–16px (đồng bộ với card).
- Tuyệt đối **không glass** — nó phải là vật thể đặc, rõ, tương phản cao nhất màn hình.

### 2.2. Secondary — nút phụ trợ (GLASS) ⭐

Đây là "sân nhà" của glassmorphism. Các hành động đi kèm primary: "Hủy", "Xuất file", "Bộ lọc".

- Nền: kính — `rgba(255,255,255,0.06)` + blur.
- Viền: `rgba(255,255,255,0.16)`, dày 1px.
- Chữ: `#E8EDF7`, weight 500.
- Cùng kích thước/bo góc với primary để đặt cạnh nhau cân đối.

### 2.3. Ghost / Text — nút nhẹ (TRONG SUỐT)

Hành động ít quan trọng, không muốn hút mắt: "Bỏ qua", "Xem thêm", "Để sau".

- Nền: trong suốt hoàn toàn.
- Chữ: `#94A3B8` (hoặc `#3B82F6` nếu là link hành động).
- Khi hover/nhấn: hiện nhẹ nền `rgba(255,255,255,0.04)`.

### 2.4. Danger — nút phá hủy / hệ trọng (ĐẶC + ĐỎ + XÁC NHẬN)

Nhóm quan trọng nhất với app SOC: "Cô lập host", "Chặn IP", "Xóa rule", "Quarantine file". Bấm nhầm là hậu quả thật.

- Nền: đặc đỏ `#F43F5E` (hành động ngay), **hoặc** glass-viền-đỏ `rgba(244,63,94,0.12)` + viền `#F43F5E` cho bước đầu rồi mới hiện nút đỏ đặc khi xác nhận.
- Luôn kèm **icon cảnh báo** + **bước xác nhận** (dialog/long-press/slide-to-confirm).
- Không bao giờ để dạng glass mờ thuần — người dùng phải thấy ngay đây là hành động nguy hiểm.

### 2.5. Icon button / Toolbar (GLASS)

Nút tròn/vuông chỉ có icon: đóng (×), refresh, settings, thông báo, back. Ứng viên glass tuyệt vời.

- Hình tròn `rgba(255,255,255,0.06)` + viền `rgba(255,255,255,0.14)` + blur.
- Kích thước tối thiểu **44×44px** vùng chạm (xem mục 4).
- **Bắt buộc** có `tooltip`/`aria-label` vì icon đứng một mình dễ gây mơ hồ.

---

## 3. Nội dung & icon — "nhìn vào là hiểu"

Đây là phần bạn nhấn mạnh, và nó quan trọng ngang với màu sắc.

### Nhãn (label)

- **Bắt đầu bằng động từ, hướng hành động.** "Cô lập host" thay vì "Host". "Chạy truy vấn" thay vì "Truy vấn".
- **Ngắn, 1–3 từ.** Nút không phải chỗ giải thích.
- **Cụ thể, tránh mơ hồ.** Thay "OK" / "Gửi" bằng "Lưu thay đổi" / "Xác nhận chặn". Người dùng phải biết bấm xong sẽ ra cái gì.
- **Sentence case**, không VIẾT HOA TOÀN BỘ, không Viết Hoa Mỗi Từ.
- Nhãn phải khớp kết quả: nút ghi "Xóa" thì bấm xong phải xóa, không phải mở thêm menu.

### Icon

- **Ghép icon + chữ** cho các hành động hệ trọng hoặc dễ nhầm — icon củng cố nghĩa, mắt nhận ra nhanh hơn đọc chữ.
- Icon đứng một mình **chỉ** dùng cho hành động phổ quát ai cũng hiểu (đóng, tìm kiếm, refresh) và **bắt buộc có tooltip**.
- Icon nên khớp ngữ nghĩa SOC: khiên (bảo vệ), khiên-gạch-chéo (chặn), mắt (giám sát), tường lửa (WAF), tam giác cảnh báo (alert).
- Một kích cỡ icon nhất quán: 18px trong nút thường, 20px cho nút lớn.

### Thứ tự đọc

Đặt nút primary ở vị trí mắt dừng lại cuối cùng (góc phải-dưới trên mobile), nút phụ/hủy bên trái. Đừng để hai nút đặc cạnh nhau cùng độ nổi — người dùng sẽ phân vân "bấm cái nào".

---

## 4. Kích thước & vùng chạm

| Cỡ | Chiều cao | Padding ngang | Dùng cho |
|---|---|---|---|
| Large | 52–56px | 24px | Primary toàn chiều rộng, CTA |
| Medium (mặc định) | 48px | 20px | Hầu hết nút |
| Small | 40px | 14px | Trong toolbar, chip, list dày |

- **Vùng chạm tối thiểu 44×44px** (chuẩn Apple HIG) — kể cả icon button nhỏ, vùng tap phải đủ 44px dù phần nhìn thấy nhỏ hơn.
- Khoảng cách giữa hai nút ≥ 8px để tránh bấm nhầm.
- Bo góc: 14–16px cho nút thường; bo tròn hoàn toàn (pill) cho chip/segmented.

---

## 5. Trạng thái nút (states)

Mọi nút phải định nghĩa đủ các trạng thái — thiếu trạng thái là dấu hiệu app làm vội.

| Trạng thái | Xử lý |
|---|---|
| Default | Như spec từng cấp ở mục 2 |
| Hover (web/desktop) | Sáng nền/viền lên ~1 nấc; glass tăng opacity từ 0.06 → 0.10 |
| Pressed | `scale(0.97–0.98)` + tối nhẹ; phản hồi tức thì |
| Focused | **Focus ring** rõ (viền `#3B82F6` 2px) — bắt buộc cho accessibility |
| Disabled | Opacity ~0.4, bỏ blur, con trỏ "không cho phép"; giữ nguyên kích thước |
| Loading | Thay nhãn bằng spinner, **giữ nguyên kích thước nút** để layout không nhảy |

Với app SOC: nút danger nên có thêm trạng thái **"đang xác nhận"** — sau lần bấm đầu, nút đổi nhãn ("Bấm lần nữa để chặn") hoặc hiện slider xác nhận, rồi mới thực thi.

---

## 6. Glassmorphism kỹ thuật cho nút

### Hai cách dựng glass

1. **Blur thật (`BackdropFilter`)** — khi nút nằm trên nền có họa tiết/gradient/ảnh. Cho hiệu ứng kính chuẩn nhất.
2. **Bán trong suốt (không blur)** — khi nút nằm trên surface đặc phẳng. Chỉ cần `Colors.white.withOpacity(0.06)` + viền sáng. Nhẹ hơn nhiều và trông vẫn "glass" vì không có gì phía sau để mà làm mờ.

### Lưu ý hiệu năng (rất quan trọng cho list dài)

- **Đừng** bọc mỗi nút trong một danh sách cuộn bằng `BackdropFilter` — sẽ giật. Dùng cách 2 (bán trong suốt) cho nút trong list.
- Nếu buộc phải blur nhiều nút glass cùng lúc, dùng `BackdropGroup` + `BackdropFilter.grouped` để engine gộp thành một thao tác blur.
- Luôn bọc `BackdropFilter` trong `ClipRRect`, nếu không blur sẽ tràn ra ngoài hình nút.

### Thông số glass khuyến nghị

- Blur sigma: 8–12 cho nút.
- Fill: `rgba(255,255,255,0.05–0.08)`.
- Viền: `rgba(255,255,255,0.12–0.18)`, dày 1px.
- Giữ độ trong suốt dưới 30–40% như chuẩn glassmorphism.

---

## 7. Code Flutter mẫu

### Hằng số màu (dùng lại từ hệ màu app)

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const canvas       = Color(0xFF0A0F1E);
  static const surface      = Color(0xFF0F1729);
  static const surfaceHigh  = Color(0xFF16203A);
  static const navy         = Color(0xFF1E3A8A);
  static const primary      = Color(0xFF3B82F6); // xanh tương tác
  static const cyan         = Color(0xFF38BDF8);
  static const textPrimary  = Color(0xFFE8EDF7);
  static const textSecond   = Color(0xFF94A3B8);
  static const textMuted    = Color(0xFF5B6B85);

  // Severity (tách riêng vì là logic nghiệp vụ)
  static const critical = Color(0xFFF43F5E);
  static const high     = Color(0xFFFB923C);
  static const medium   = Color(0xFFFBBF24);
  static const low      = Color(0xFF38BDF8);
  static const healthy  = Color(0xFF34D399);

  // Glass
  static final glassFill   = Colors.white.withOpacity(0.06);
  static final glassBorder = Colors.white.withOpacity(0.16);
}
```

### Nút Primary (đặc)

```dart
class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  const PrimaryButton({super.key, required this.label, this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(label),
          ],
        ),
      ),
    );
  }
}
```

### Nút Glass (secondary) — có blur thật

```dart
import 'dart:ui';

class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double blur;
  const GlassButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.blur = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect( // bắt buộc, để blur không tràn
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Material(
          color: AppColors.glassFill,
          child: InkWell(
            onTap: onPressed,
            splashColor: Colors.white.withOpacity(0.08),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.glassBorder, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: AppColors.textPrimary),
                    const SizedBox(width: 8),
                  ],
                  Text(label, style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15, fontWeight: FontWeight.w500,
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

> Mẹo: trong list cuộn, thay phần `BackdropFilter` bằng `Container(color: AppColors.glassFill)` (bỏ blur) để khỏi giật — trên surface đặc trông vẫn ra "glass".

### Nút Danger (đặc + xác nhận)

```dart
class DangerButton extends StatefulWidget {
  final String label;             // vd: "Cô lập host"
  final String confirmLabel;      // vd: "Bấm lần nữa để cô lập"
  final VoidCallback onConfirmed;
  const DangerButton({
    super.key,
    required this.label,
    required this.confirmLabel,
    required this.onConfirmed,
  });

  @override
  State<DangerButton> createState() => _DangerButtonState();
}

class _DangerButtonState extends State<DangerButton> {
  bool _arming = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () {
          if (_arming) {
            widget.onConfirmed();
            setState(() => _arming = false);
          } else {
            setState(() => _arming = true);
          }
        },
        icon: const Icon(Icons.warning_amber_rounded, size: 18),
        label: Text(_arming ? widget.confirmLabel : widget.label),
        style: ElevatedButton.styleFrom(
          backgroundColor: _arming ? AppColors.critical
                                   : AppColors.critical.withOpacity(0.85),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
```

### Icon button glass

```dart
Widget glassIconButton(IconData icon, VoidCallback onTap, String tooltip) {
  return Tooltip(
    message: tooltip, // bắt buộc cho icon đứng một mình
    child: ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: AppColors.glassFill,
          shape: CircleBorder(side: BorderSide(color: AppColors.glassBorder)),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44, height: 44, // vùng chạm tối thiểu
              child: Icon(icon, size: 20, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    ),
  );
}
```

---

## 8. Bảng tổng hợp nhanh

| Cấp | Nền | Viền | Chữ | Glass? | Khi nào |
|---|---|---|---|---|---|
| Primary | `#3B82F6` đặc | — | trắng | ❌ | 1 hành động chính/màn |
| Secondary | trắng 0.06 | trắng 0.16 | `#E8EDF7` | ✅ | phụ trợ |
| Ghost/Text | trong suốt | — | `#94A3B8` | ✅ | tùy chọn nhẹ |
| Danger | `#F43F5E` đặc | — | trắng | ❌ | phá hủy/hệ trọng |
| Icon/Toolbar | trắng 0.06 | trắng 0.14 | `#E8EDF7` | ✅ | nav, close, refresh |

---

## 9. Checklist trước khi ship

- [ ] Mỗi màn chỉ có **một** nút primary nổi bật nhất?
- [ ] Nút danger (cô lập/chặn/xóa) là **đặc + đỏ + có bước xác nhận**, không phải glass mờ?
- [ ] Nhãn bắt đầu bằng động từ, ngắn, cụ thể, sentence case?
- [ ] Icon-only đều có tooltip/aria-label?
- [ ] Vùng chạm ≥ 44×44px, khoảng cách giữa nút ≥ 8px?
- [ ] Đủ 6 trạng thái: default / hover / pressed / focused / disabled / loading?
- [ ] Focus ring rõ cho accessibility?
- [ ] Nút glass trong list dùng bán-trong-suốt (không `BackdropFilter`) để tránh giật?
- [ ] Mọi `BackdropFilter` đều bọc trong `ClipRRect`/`ClipOval`?
- [ ] Độ trong suốt glass giữ dưới 30–40%?

---

## Nguồn tham khảo

- Flutter API — `BackdropFilter`, `ImageFiltered`, `BackdropGroup`
- Apple Human Interface Guidelines — vùng chạm tối thiểu 44pt
- Nielsen Norman Group — *Glassmorphism: Definition and Best Practices*
- Hệ màu navy + severity đã thống nhất ở các tài liệu trước của dự án