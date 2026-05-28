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