# V2 Platform — Design System
> **Phong cách:** Glassmorphism · Atmospheric Dark UI  
> **Màu chủ đạo:** Navy Blue  
> **Ứng dụng:** SOC/NOC Mobile Command Center

---

## 1. Triết lý thiết kế

### Tên phong cách: **"Deep Space Glassmorphism"**

Lấy cảm hứng từ trường phái **Atmospheric Dark UI** — nổi bật qua các sản phẩm như Zentra, Linear, Vercel, Raycast. Giao diện tạo cảm giác chiều sâu, không gian mở như nhìn vào vũ trụ, với các lớp kính mờ nổi lên trên nền gradient tối.

**3 nguyên tắc cốt lõi:**
1. **Depth over flat** — Mọi thứ đều có chiều sâu, layer, đổ bóng. Không có giao diện phẳng hoàn toàn.
2. **Light as accent** — Ánh sáng xanh là ngôn ngữ chính. Glow, bloom, gradient là công cụ thu hút sự chú ý.
3. **Space & Breathing** — Khoảng trắng rộng, typography lớn, không nhồi nhét — mọi element đều cần không gian để thở.

---

## 2. Color Palette

### Primary — Navy Blue

```
Background Deep:    #020818   (nền tối nhất — đáy màn hình)
Background Dark:    #050E1F   (nền chính)
Background Mid:     #0A1628   (nền card phụ)
Surface:            #0F1E35   (bề mặt card)
Surface Light:      #152440   (card hover / elevated)
```

### Accent — Blue Glow System

```
Blue Primary:       #1E5EFF   (CTA, button chính, link)
Blue Light:         #3B7BFF   (hover state, icon)
Blue Glow:          #1A4FCC   (shadow, glow color)
Cyan Accent:        #00D4FF   (highlight, badge active)
Cyan Soft:          #00AACC   (secondary accent)
```

### Atmospheric — Gradient Blobs

```
Nebula Blue:        #1A3A8F   (blob góc trên trái)
Nebula Deep:        #0D2560   (blob trung tâm)
Nebula Purple:      #2D1B6B   (blob góc dưới — depth)
Nebula Teal:        #0A4060   (blob phụ)
```

### Text

```
Text Primary:       #FFFFFF   (heading, label quan trọng)
Text Secondary:     #A8BFDA   (body, placeholder)
Text Tertiary:      #5A7A9F   (caption, footer, hint)
Text Disabled:      #2E4A6A   (disabled state)
```

### Semantic Colors

```
Success:            #00C896   (kết nối thành công, online)
Warning:            #FFB020   (SLA warning, expiry)
Error:              #FF4757   (critical alert, offline)
Info:               #00D4FF   (thông báo thường)

Severity Critical:  #FF2D55
Severity High:      #FF6B35
Severity Medium:    #FFB020
Severity Low:       #00C896
```

### Glass Surfaces

```
Glass Background:   rgba(255,255,255, 0.04)
Glass Border:       rgba(255,255,255, 0.08)
Glass Border Hover: rgba(255,255,255, 0.14)
Glass Shadow:       rgba(0,0,0, 0.40)
Backdrop Blur:      12–20px
```

---

## 3. Typography

### Font chọn: **Inter** (hoặc SF Pro trên iOS)

```
Display:   48px / Bold 700   / Letter-spacing: -0.5px  → Hero title
H1:        34px / Bold 700   / Letter-spacing: -0.3px  → Screen title
H2:        26px / SemiBold 600 / Letter-spacing: 0px   → Section header
H3:        20px / SemiBold 600 / Letter-spacing: 0px   → Card title
Body L:    16px / Regular 400 / Line-height: 1.6       → Content chính
Body M:    14px / Regular 400 / Line-height: 1.5       → Label, description
Body S:    13px / Regular 400 / Line-height: 1.4       → Secondary info
Caption:   11px / Medium 500  / Letter-spacing: 1.5px  → Badge, tag, status
Micro:     10px / Medium 500  / Letter-spacing: 2.0px  → Footer, metadata
```

### Gradient Text (cho heading quan trọng)

```
Title gradient:  White (#FFFFFF) → Light Blue (#90CAF9)
Accent gradient: Blue (#1E5EFF) → Cyan (#00D4FF)
```

---

## 4. Spacing & Layout

### Grid

```
Margin ngang:    24px (phone) / 32px (tablet)
Gutter giữa:    16px
Số cột:         4 (phone) / 8 (tablet)
```

### Spacing Scale (bội số 4)

```
2xs:  4px    → icon gap nhỏ
xs:   8px    → padding trong chip/badge
sm:   12px   → gap giữa icon và text
md:   16px   → padding card nhỏ
lg:   20px   → khoảng cách giữa các element
xl:   24px   → padding card chính
2xl:  32px   → section gap
3xl:  40px   → khoảng cách lớn giữa block
4xl:  56px   → hero section padding
```

### Border Radius

```
xs:   6px    → badge, chip
sm:   10px   → input field, button nhỏ
md:   14px   → card, modal nhỏ
lg:   20px   → card lớn, bottom sheet
xl:   28px   → hero card
full: 999px  → pill button, avatar
```

---

## 5. Atmospheric Background System

Đây là **linh hồn của phong cách này**. Background không phải màu đơn — là một cảnh quan ánh sáng động.

### Cấu trúc 3 lớp (từ dưới lên trên)

```
Layer 1 — Base Gradient (static)
  RadialGradient từ trung tâm-trên:
  Center: #0D1B3E → Mid: #060E20 → Edge: #020810

Layer 2 — Atmospheric Blobs (animated, opacity 8-15%)
  Blob 1: Blue  #1A3A8F, size 300-400px, góc trên trái, blur vô cực
  Blob 2: Deep  #0D2560, size 250-350px, trung tâm, pulse animation
  Blob 3: Purple #2D1B6B, size 200px, góc dưới phải, depth
  Blob 4: Teal  #0A4060, size 150px, góc dưới trái

Layer 3 — Fine Texture (optional)
  Starfield 40-60 dots, hoặc subtle noise texture
```

### Quy tắc Background

- Blob không bao giờ có edge rõ ràng — luôn fade 100% ra 0%
- Opacity tổng các blob không vượt quá 20% để nền vẫn tối
- Màu blob chỉ trong dải navy–purple–teal, không dùng màu khác
- Animate pulse nhẹ (scale 1.0→1.05, 3–4 giây) cho cảm giác sống

---

## 6. Glass Card System

### Card cơ bản

```
Background:      rgba(255,255,255, 0.04)
Border:          1px solid rgba(255,255,255, 0.08)
Border Radius:   16–20px
Backdrop Blur:   16px
Shadow:          0 8px 32px rgba(0,0,0, 0.4)
Padding:         20–24px
```

### Card elevated (modal, bottom sheet)

```
Background:      rgba(255,255,255, 0.07)
Border:          1px solid rgba(255,255,255, 0.12)
Border Radius:   24px
Backdrop Blur:   20px
Shadow:          0 20px 60px rgba(0,0,0, 0.6)
```

### Card với glow accent (alert critical, status active)

```
Border:          1px solid rgba(30,94,255, 0.3)
Inner shadow:    inset 0 0 20px rgba(30,94,255, 0.05)
Glow shadow:     0 0 30px rgba(30,94,255, 0.15)
```

### Khi nào dùng loại nào

| Tình huống | Card type |
|---|---|
| Dashboard widget | Basic |
| Alert item | Basic + glow (theo severity color) |
| Modal, dialog | Elevated |
| Bottom sheet | Elevated |
| CTA hero area | Elevated + accent glow |
| Input field | Background tối hơn, border mỏng |

---

## 7. Button System

### Primary Button (CTA chính)

```
Background:      LinearGradient(#1E5EFF → #0D3FCC)
Border Radius:   12–14px
Height:          52–56px
Text:            16px SemiBold, White
Shadow:          0 4px 20px rgba(30,94,255, 0.4)
Hover:           brightness 110%, shadow lớn hơn
Active:          scale 0.97
Disabled:        opacity 40%, no shadow
```

### Secondary Button (outline)

```
Background:      Transparent
Border:          1.5px solid rgba(255,255,255, 0.15)
Text:            16px Medium, #A8BFDA
Hover:           border rgba(255,255,255, 0.25), background rgba(255,255,255,0.04)
```

### Danger Button (cho action nguy hiểm)

```
Background:      rgba(255,45,85, 0.15)
Border:          1px solid rgba(255,45,85, 0.3)
Text:            #FF4757
Glow:            0 0 20px rgba(255,45,85, 0.2)
```

### Icon Button

```
Size:            40x40px
Background:      rgba(255,255,255, 0.06)
Border:          1px solid rgba(255,255,255, 0.08)
Border Radius:   10px
Icon color:      #A8BFDA
Hover:           background rgba(255,255,255, 0.10)
```

---

## 8. Input Field System

```
Background:      rgba(255,255,255, 0.04)
Border:          1px solid rgba(255,255,255, 0.08)
Border Radius:   12px
Height:          52px
Padding:         0 16px
Text:            16px, White
Placeholder:     16px, #5A7A9F
Icon leading:    #5A7A9F, size 20px

Focus state:
  Border:        1px solid rgba(30,94,255, 0.6)
  Glow:          0 0 0 3px rgba(30,94,255, 0.12)
  Background:    rgba(30,94,255, 0.04)

Error state:
  Border:        1px solid rgba(255,71,87, 0.6)
  Glow:          0 0 0 3px rgba(255,71,87, 0.10)
```

---

## 9. Icon System

- **Style:** Outlined, stroke 1.5px (dùng Lucide hoặc Phosphor icons)
- **Size chuẩn:** 20px (inline), 24px (tab bar), 16px (badge)
- **Color:** Theo context — primary #A8BFDA, active #1E5EFF, alert theo severity
- **Không dùng filled icons** trừ khi tab active hoặc badge

---

## 10. Animation Principles

### Timing

```
Micro:       100–150ms  → Ripple, checkbox, icon swap
Short:       200–250ms  → Fade, tooltip, chip
Medium:      300–400ms  → Card appear, modal slide
Long:        500–700ms  → Page transition, hero entrance
Extra long:  1000ms+    → Splash, onboarding
```

### Easing

```
Enter:       easeOut (Curves.easeOut)         → Elements vào màn hình
Exit:        easeIn  (Curves.easeIn)          → Elements rời màn hình
Interactive: easeInOut (Curves.easeInOut)     → Button press, toggle
Bounce:      elasticOut (Curves.elasticOut)   → Logo appear, success
```

### Screen Transitions

```
Push:        Slide từ phải + fade in (300ms easeOut)
Pop:         Slide về phải + fade out (250ms easeIn)
Modal:       Slide từ dưới lên (400ms easeOut)
Alert:       Fade + scale từ 0.95→1.0 (250ms easeOut)
```

### Atmospheric Animations

```
Blob pulse:   scale 1.0 ↔ 1.05, 3500ms, ease-in-out, repeat
Star twinkle: opacity 0.2 ↔ 1.0, random 1-3s, each star độc lập
Orbit:        rotate 360° liên tục, 6000ms linear
Glow pulse:   shadow size 20px ↔ 40px, 2500ms, ease-in-out, repeat
```

---

## 11. Status & Severity Visual Language

### Severity Badge

```
Critical:  bg rgba(255,45,85,0.15)   · border rgba(255,45,85,0.3)  · text #FF2D55
High:      bg rgba(255,107,53,0.15)  · border rgba(255,107,53,0.3) · text #FF6B35
Medium:    bg rgba(255,176,32,0.15)  · border rgba(255,176,32,0.3) · text #FFB020
Low:       bg rgba(0,200,150,0.15)   · border rgba(0,200,150,0.3)  · text #00C896
Info:      bg rgba(0,212,255,0.12)   · border rgba(0,212,255,0.25) · text #00D4FF
```

### Connection Status Dot

```
Online:    #00C896, size 8px, pulse animation 2s
Offline:   #FF4757, size 8px, static
Warning:   #FFB020, size 8px, blink 1s
Unknown:   #5A7A9F, size 8px, static
```

---

## 12. Navigation

### Bottom Navigation Bar

```
Background:      rgba(5,14,31, 0.95)
Backdrop blur:   20px
Border top:      1px solid rgba(255,255,255, 0.06)
Height:          72px + safe area
Icon inactive:   #5A7A9F, 24px
Icon active:     #1E5EFF, 24px, glow 0 0 12px rgba(30,94,255,0.5)
Label:           10px Medium, inactive #5A7A9F / active #1E5EFF
Indicator:       2px line trên đầu icon active, màu #1E5EFF
```

### App Bar

```
Background:      Transparent (scroll) → rgba(5,14,31,0.9) + blur (sticky)
Title:           18px SemiBold, White
Back icon:       White, Lucide ChevronLeft
Action icons:    #A8BFDA
Border bottom:   Chỉ hiện khi scroll — 1px rgba(255,255,255,0.06)
```

---

## 13. Tier-based Visual Differentiation

App phục vụ 3 tier user — mỗi tier có tông màu badge riêng:

```
T1 Viewer:    #6EA8FE (xanh nhạt)    — badge, icon label
T2 Analyst:   #3D7EFF (xanh vừa)    — badge, icon label
T3 Engineer:  #1E5EFF (xanh đậm)    — badge + glow nhẹ
```

---

## 14. Component Inventory

Các component cần xây dựng theo thứ tự:

### Phase 1 — Foundation
- [ ] `V2Background` — Atmospheric background widget (dùng lại ở mọi screen)
- [ ] `V2Card` — Glass card với các variant
- [ ] `V2Button` — Primary, secondary, danger, icon
- [ ] `V2Input` — Text field với focus/error state
- [ ] `V2Badge` — Severity, status, tier

### Phase 2 — Navigation
- [ ] `V2AppBar` — Transparent + sticky variant
- [ ] `V2BottomNav` — 5 tab với indicator
- [ ] `V2TabBar` — Segment control trong screen

### Phase 3 — Data Display
- [ ] `V2AlertCard` — Alert item với severity glow
- [ ] `V2TaskCard` — Task + SLA timer
- [ ] `V2StatusDot` — Online/offline indicator
- [ ] `V2MetricTile` — Number + label + trend
- [ ] `V2SectionHeader` — Section divider với label

### Phase 4 — Feedback
- [ ] `V2LoadingOverlay` — Loading state
- [ ] `V2SnackBar` — Toast notification
- [ ] `V2Dialog` — Confirm / alert dialog
- [ ] `V2BottomSheet` — Action sheet

---

## 15. Do & Don't

### ✅ DO
- Luôn dùng backdrop blur cho card quan trọng
- Dùng gradient text cho heading chính của màn hình
- Thêm glow shadow màu tương ứng vào button và badge
- Giữ background tối (< #0F1E35) để contrast text đủ
- Dùng `rgba` cho màu nền — không dùng màu solid trên glass
- Animation enter phải có slide + fade kết hợp
- Padding 24px ngang cho nội dung chính

### ❌ DON'T
- Không dùng màu trắng thuần làm background bất kỳ element nào
- Không stack quá 3 glass layer — mất depth, trở thành muddy
- Không blur text — chỉ blur background
- Không dùng quá 2 màu accent trên cùng 1 màn hình
- Không animate mọi thứ — chỉ animate element mang ý nghĩa
- Không để font size < 10px
- Không dùng border radius < 6px

---

---

## 16. Organic Background System (Cập nhật)

> **Quy tắc quan trọng nhất:** Gradient KHÔNG BAO GIỜ chạy thẳng theo trục dọc hay ngang.  
> Mọi blob phải đặt ở góc nghiêng, chồng chéo lộn xộn — tạo cảm giác chất lỏng, plasma, aurora.

### Tại sao phải "organic"?

Gradient thẳng (top→bottom, left→right) trông rẻ tiền và nhàm. Background đẹp phải trông như:
- **Aurora borealis** — ánh sáng uốn cong không có hướng cố định
- **Plasma / liquid ink** — các màu chảy vào nhau theo đường cong
- **Nebula** — khí quyển không gian, không có góc vuông

### Công thức đặt blob

```
ĐÚNG — Organic, không theo trục:

  Blob 1: center(-30%, 15%),  rotation: 135°, size: 60% screen width
  Blob 2: center(110%, 70%),  rotation: -45°, size: 50% screen width
  Blob 3: center(50%, 120%),  rotation: 200°, size: 70% screen width
  Blob 4: center(20%, 80%),   rotation: 320°, size: 35% screen width

SAI — Thẳng theo trục:

  Blob top-center → Blob bottom-center  ← quá đối xứng
  LinearGradient(top, bottom, [...])    ← trông như gradient thô
```

### Blueprint cho V2 Platform Background

```
Lớp 1 — Nền tuyệt đối (không animate)
  Color: #010610 (gần đen, tím rất nhạt)

Lớp 2 — Blob chính (animate pulse nhẹ)
  Blob A — "Primary Core"
    Shape:    Ellipse, nghiêng 120°
    Position: (-15%, 5%) → tràn góc trên trái
    Size:     55vw × 70vh
    Color:    #0D2A6E (navy đậm) → transparent
    Opacity:  0.9
    Blur:     80px (vô cực, không có edge)

  Blob B — "Deep Ocean"
    Shape:    Ellipse, nghiêng -30°
    Position: (80%, 60%) → góc dưới phải
    Size:     60vw × 50vh
    Color:    #1A3A8F (navy mid)
    Opacity:  0.7
    Blur:     100px

  Blob C — "Accent Glow"
    Shape:    Circle, no rotation
    Position: (40%, 85%) → dưới trung tâm, lệch phải
    Size:     40vw × 40vw
    Color:    #0066CC (blue sáng hơn)
    Opacity:  0.4
    Blur:     120px

  Blob D — "Shadow Depth"
    Shape:    Ellipse, nghiêng 60°
    Position: (70%, -10%) → góc trên phải
    Size:     45vw × 35vh
    Color:    #091840 (navy rất tối)
    Opacity:  0.6
    Blur:     60px

Lớp 3 — Micro texture (optional)
  Noise pattern 3–5% opacity, hoặc 50 ngôi sao nhỏ
```

### Flutter implementation — Organic blobs

```dart
// Cách đặt blob ĐÚNG trong Flutter
// Dùng Positioned với top/left âm (tràn viền), Transform.rotate

Stack(
  children: [
    // Blob A — tràn góc trên trái, nghiêng
    Positioned(
      top: -80,
      left: -60,
      child: Transform.rotate(
        angle: 2.1, // 120 độ
        child: Container(
          width: screenW * 0.7,
          height: screenH * 0.5,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: RadialGradient(
              colors: [
                Color(0xFF0D2A6E).withValues(alpha: 0.9),
                Color(0xFF0D2A6E).withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    ),
    // Blob B — góc dưới phải, nghiêng ngược
    Positioned(
      bottom: -100,
      right: -80,
      child: Transform.rotate(
        angle: -0.5, // -30 độ
        child: Container(
          width: screenW * 0.75,
          height: screenH * 0.45,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: RadialGradient(
              colors: [
                Color(0xFF1A3A8F).withValues(alpha: 0.7),
                Color(0xFF1A3A8F).withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    ),
    // Blob C — dưới-giữa, lệch phải, accent sáng
    Positioned(
      bottom: screenH * 0.05,
      right: screenW * 0.05,
      child: Container(
        width: screenW * 0.55,
        height: screenW * 0.55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Color(0xFF0066CC).withValues(alpha: 0.4),
              Color(0xFF0066CC).withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  ],
)
```

### Animate blob (pulse organic)

```dart
// Mỗi blob pulse KHÁC NHAU — không đồng bộ → trông tự nhiên như plasma
AnimationController blobA: duration 4200ms, repeat reverse
AnimationController blobB: duration 5800ms, repeat reverse  
AnimationController blobC: duration 3600ms, repeat reverse

// Scale: 1.0 ↔ 1.08 (nhẹ tay — không scale mạnh quá)
// Opacity: giữ nguyên hoặc ±0.05
// KHÔNG dịch chuyển position — chỉ scale và fade nhẹ
```

---

## 17. Floating Pill Navbar

Học từ ảnh tham khảo: bottom nav là capsule nổi, không dính sát đáy màn hình.

### Thiết kế

```
Shape:           Capsule (borderRadius = height/2)
Position:        Float — margin bottom 24px (+ safe area)
Margin ngang:    40px mỗi bên (không full width)
Height:          64px
Width:           Tự động theo content, khoảng 70–75% screen

Background:      rgba(255,255,255, 0.06)
Border:          1px solid rgba(255,255,255, 0.10)
Backdrop blur:   20px
Shadow:          0 8px 32px rgba(0,0,0, 0.50)
                 0 0 0 1px rgba(255,255,255, 0.04) inset

Icon spacing:    Đều nhau, padding ngang 16px mỗi bên
```

### Active tab indicator

```
Style:           Filled circle behind icon (KHÔNG phải underline)
Size:            44x44px
Background:      #1E5EFF (blue solid)
Border Radius:   22px (full circle)
Shadow:          0 0 16px rgba(30,94,255, 0.5)  ← glow xanh
Icon color:      White khi active, #5A7A9F khi inactive
Transition:      AnimatedContainer 250ms easeOut
```

### Flutter structure

```dart
Align(
  alignment: Alignment.bottomCenter,
  child: Padding(
    padding: EdgeInsets.only(bottom: 24 + safeAreaBottom),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 64,
          margin: EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 32, offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: tabs.map((tab) => _NavItem(tab)).toList(),
          ),
        ),
      ),
    ),
  ),
)

// Active indicator
AnimatedContainer(
  duration: Duration(milliseconds: 250),
  curve: Curves.easeOut,
  width: isActive ? 44 : 0,
  height: 44,
  decoration: BoxDecoration(
    color: isActive ? Color(0xFF1E5EFF) : Colors.transparent,
    borderRadius: BorderRadius.circular(22),
    boxShadow: isActive ? [
      BoxShadow(
        color: Color(0xFF1E5EFF).withValues(alpha: 0.5),
        blurRadius: 16,
      ),
    ] : [],
  ),
  child: Icon(tab.icon, color: Colors.white, size: 22),
)
```

### 5 tabs cho V2 Platform

```
Tab 1: Dashboard   → Icons.grid_view_rounded
Tab 2: Alerts      → Icons.notifications_rounded  (badge count)
Tab 3: Tasks       → Icons.task_alt_rounded
Tab 4: AI Chat     → Icons.smart_toy_rounded
Tab 5: Reports     → Icons.bar_chart_rounded
```

---

## 18. Glassmorphism Cards — Chi tiết kỹ thuật

Học từ Smart Home Dashboard: card kính trong suốt với blur mạnh, thấy xuyên qua background.

### 3 mức độ glass

```
Level 1 — Subtle (widget nhỏ, metric tile)
  Background:    rgba(255,255,255, 0.03)
  Border:        1px solid rgba(255,255,255, 0.06)
  Blur:          8px
  Shadow:        none hoặc rất nhẹ

Level 2 — Standard (card chính, alert item)
  Background:    rgba(255,255,255, 0.05)
  Border:        1px solid rgba(255,255,255, 0.09)
  Blur:          16px
  Shadow:        0 4px 24px rgba(0,0,0, 0.35)

Level 3 — Prominent (modal, highlighted card)
  Background:    rgba(255,255,255, 0.08)
  Border:        1px solid rgba(255,255,255, 0.13)
  Blur:          24px
  Shadow:        0 8px 40px rgba(0,0,0, 0.50)
                 inset 0 1px 0 rgba(255,255,255, 0.12)  ← top highlight
```

### "Top highlight" — bí quyết làm glass trông thật

```
Thêm inset shadow hoặc gradient overlay phía trên của card:

gradient: LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    Colors.white.withValues(alpha: 0.06),  // top — sáng nhẹ
    Colors.white.withValues(alpha: 0.00),  // bottom — tắt dần
  ],
  stops: [0.0, 0.3],
)

// Tạo cảm giác ánh sáng chiếu từ trên xuống, glass đang phản chiếu
```

### Flutter glass card template

```dart
class V2GlassCard extends StatelessWidget {
  final Widget child;
  final int level;   // 1, 2, 3

  Widget build(BuildContext context) {
    final configs = [
      (alpha: 0.03, border: 0.06, blur: 8.0),
      (alpha: 0.05, border: 0.09, blur: 16.0),
      (alpha: 0.08, border: 0.13, blur: 24.0),
    ];
    final c = configs[level - 1];

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: c.blur, sigmaY: c.blur),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: c.alpha + 0.03),
                Colors.white.withValues(alpha: c.alpha),
              ],
              stops: [0.0, 0.4],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: c.border),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
```

### Quy tắc khi dùng glass card

```
✅ Blob background phải "lộ" qua card — đó là điểm mấu chốt
   Nếu card che hết background → không còn là glassmorphism

✅ Blur phải đủ mạnh (≥ 12px) để thấy background bị làm mờ
   Blur < 8px trông như transparent, không phải glass

✅ Cards KHÔNG nên cùng màu nền — chúng phải khác biệt rõ

✅ Nested glass: card trong card giảm 1 level
   Outer: Level 2, Inner widget: Level 1

❌ Không dùng glass trên nền quá tối (#000 thuần) — không thấy effect
   Background phải có màu (blob) để glass mới đẹp

❌ Không stack quá 3 lớp glass — sẽ bị muddy, mất trong suốt
```

---

## 19. Button Refinement — Organic Style

Học từ ảnh: button không phải màu solid đơn giản, mà có depth và texture.

### Primary Button — Gradient + Glow

```
Background:    LinearGradient(
                 135°,              ← NGHIÊNG, không ngang/dọc
                 #2563EB → #1E4FCC
               )
Height:        52px
BorderRadius:  14px
Shadow top:    inset 0 1px 0 rgba(255,255,255, 0.15)  ← highlight
Shadow bottom: 0 4px 20px rgba(30,94,255, 0.45)
Text:          16px SemiBold, White, letterSpacing: 0.3px

Pressed state:
  scale: 0.97
  Shadow: giảm 50%
  Gradient: shift tối hơn 10%
```

### Glass Button (secondary)

```
Background:    rgba(255,255,255, 0.07)
Border:        1px solid rgba(255,255,255, 0.12)
Blur:          10px (BackdropFilter)
Height:        52px
BorderRadius:  14px
Text:          White hoặc #A8BFDA

// Hover — không có hover trên mobile,
// nhưng pressed: background tăng lên 0.12
```

### Danger Button (confirm xóa, hành động nguy hiểm)

```
Background:    rgba(255,45,85, 0.10)
Border:        1px solid rgba(255,45,85, 0.25)
Blur:          8px
Text:          #FF4757
Shadow:        0 0 20px rgba(255,45,85, 0.15)

Pressed: background tăng lên 0.18, shadow mạnh hơn
```

### Pill Button (tag, chip, filter)

```
Height:        32px
Padding:       0 14px
BorderRadius:  999px (full pill)
Background:    rgba(30,94,255, 0.12) khi active
               rgba(255,255,255, 0.05) khi inactive
Border:        1px solid rgba(30,94,255, 0.25) active
               1px solid rgba(255,255,255, 0.08) inactive
Text:          12px Medium, #3B7BFF active / #5A7A9F inactive
```

---

## 20. Gradient Direction Rules

> **Không bao giờ dùng gradient theo chiều dọc hoặc ngang thuần túy.**

### Bảng góc độ được phép dùng

```
45°  — Diagonal ↗  (sáng từ trái dưới → phải trên)
135° — Diagonal ↘  (sáng từ trái trên → phải dưới) ← phổ biến nhất
210° — Diagonal ↙  (sáng từ phải trên → trái dưới)
300° — Diagonal ↖  (sáng từ phải dưới → trái trên)

RadialGradient tâm lệch:
  center: Alignment(-0.7, -0.5)  ← tâm lệch trái trên
  center: Alignment(0.8, 0.6)    ← tâm lệch phải dưới
  center: Alignment(-0.3, 0.9)   ← tâm lệch trái dưới
```

### Cấm

```
0°   — Ngang thuần (left → right)   ❌
90°  — Dọc thuần (top → bottom)     ❌
180° — Ngang ngược                  ❌
270° — Dọc ngược                    ❌
center: Alignment.center            ❌ (quá đối xứng)
center: Alignment.topCenter         ❌ (quá giữa)
```

### Ví dụ thực tế trong Flutter

```dart
// ✅ ĐÚNG — gradient nghiêng 135°
LinearGradient(
  begin: Alignment(-1.0, -0.5),   // trái-trên lệch
  end: Alignment(0.8, 1.0),       // phải-dưới lệch
  colors: [Color(0xFF1E5EFF), Color(0xFF0A1628)],
)

// ✅ ĐÚNG — RadialGradient tâm lệch
RadialGradient(
  center: Alignment(-0.6, -0.4),  // lệch trái trên
  radius: 1.3,
  colors: [Color(0xFF0D2A6E), Color(0xFF010610)],
)

// ❌ SAI — thẳng trên xuống dưới
LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [...],
)
```

---

*V2Secure.vn · Design System v1.1 · 2026 — Cập nhật: Organic Background, Floating Navbar, Glass Cards, Button Refinement*
