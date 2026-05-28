 # V2 Platform — Thiết kế & Kiến trúc

> **Công ty:** V2Secure.vn | **App:** V2 Platform | **Stack:** Flutter + NestJS/Go
> **Mục tiêu:** Một điểm truy cập thống nhất để giám sát toàn bộ giải pháp bảo mật

---

## 1. Tổng quan & Mục tiêu

### Bài toán
Đội ngũ SOC/NOC và khách hàng doanh nghiệp đang vận hành nhiều giải pháp bảo mật (SIEM, WAF, EDR, TI, SOAR...) nhưng **không có một điểm truy cập thống nhất** để:
- Theo dõi trạng thái hệ thống, service sống/chết, SSL/domain sắp hết hạn
- Nhận cảnh báo tấn công từ TI, EDR, WAF theo thời gian thực
- Xử lý công việc, SLA ticket, task được SOAR giao
- Ra quyết định và thao tác kỹ thuật (SSH, debug) ngay trên mobile
- Trò chuyện với AI để phân tích incident, hỏi đáp kỹ thuật

Mỗi nhóm người dùng có nhu cầu khác nhau — chủ doanh nghiệp cần tổng quan, kỹ sư cần công cụ đầy đủ — nhưng hiện tại không có giao diện nào phục vụ được cả hai.

### Giải pháp
**V2 Platform** — mobile app (Flutter) là một **SOC/NOC command center trên điện thoại**, kết nối qua API Gateway (NestJS/Go) tới các Connector Agent cài trong DMZ khách hàng, tổng hợp toàn bộ tín hiệu bảo mật vào một nơi duy nhất và phân phối đúng thông tin cho đúng người.

### Người dùng & nhu cầu

| Nhóm | Nhu cầu chính |
|---|---|
| Chủ doanh nghiệp / Quản lý | Xem tổng quan bằng màu sắc, báo cáo, không cần kỹ thuật |
| SOC Analyst (T2) | Nhận alert, xử lý SLA, nhận task từ SOAR, theo dõi incident |
| SOC/NOC Engineer (T3) | Toàn bộ T2 + SSH, debug, thao tác hệ thống, AI assistant |

### Ràng buộc cốt lõi
- Hệ thống khách hàng **đóng kín** — không cho phép inbound từ internet
- Log và thông tin nội bộ **không được lộ ra ngoài** dưới dạng raw
- Phục vụ đồng thời nhiều tổ chức (multi-tenant) với phân quyền chặt chẽ

---

## 2. Kiến trúc hệ thống

### 2.1 Sơ đồ tổng quan

```
[Mobile App - Flutter]
  Dashboard / Alert / Task / AI Chat / SSH / Report
        ↓ HTTPS + WebSocket (TLS)
[API Gateway - NestJS/Go]
  Auth & RBAC · Alert Engine · Task Engine
  AI Module · SSH Proxy · WebSocket Hub
  PostgreSQL (RLS) · Redis · BullMQ
        ↓ Outbound HTTPS port 443          → FCM / APNs (Push)
[Connector Agent - DMZ khách hàng]          → SOAR (nhận task)
  Sanitization Layer                        → SSL/Domain Checker
  SIEM · WAF · EDR · TI Adapter
        ↓ Internal API
[Hệ thống khách hàng - Đóng kín]
  SIEM · WAF · EDR · TI · NAC · PAM · DLP
```

### 2.2 Mô hình 3-Track phát triển song song

```
┌─────────────────────┐    ┌─────────────────────┐    ┌─────────────────────┐
│   TRACK A           │    │   TRACK B           │    │   TRACK C           │
│   Mobile App        │    │   API Gateway       │    │   Connector Agent   │
│   (Flutter)         │◄──►│   (NestJS/Go)       │◄──►│   (DMZ khách hàng) │
│                     │    │                     │    │                     │
│  UI / UX            │    │  Auth & RBAC        │    │  SIEM adapter       │
│  Dashboard          │    │  Alert Engine       │    │  WAF adapter        │
│  Alert Feed         │    │  Task Engine        │    │  EDR adapter        │
│  AI Chat UI         │    │  SSH Proxy          │    │  TI adapter         │
│  SSH Terminal       │    │  AI Proxy           │    │  Sanitize layer     │
│  Report             │    │  WebSocket Hub      │    │                     │
└─────────────────────┘    └─────────────────────┘    └─────────────────────┘
```

**Nguyên tắc:**
- Gateway là trung tâm — App và Connector đều giao tiếp qua Gateway, không kết nối trực tiếp nhau
- Connector chỉ kết nối **outbound HTTPS port 443** ra Gateway — khách không cần mở firewall inbound
- Schema chung định nghĩa từ tuần 1 — cả 3 track bắt buộc tuân theo, không tự phát minh format

### 2.3 Luồng dữ liệu chính

**Luồng Alert:**
```
[SIEM/WAF/EDR/TI phát hiện sự kiện]
        ↓
[Connector] sanitize + normalize → schema chung
        ↓ outbound HTTPS
[Gateway] Alert Engine → phân loại severity → BullMQ
        ↓
[Alert Router] T1: critical only | T2/T3: đầy đủ
        ↓
[WebSocket realtime] + [FCM/APNs: chỉ gửi "có alert mới"]
        ↓
[App] hiển thị + push notification
```

**Luồng Task từ SOAR:**
```
[SOAR (Cortex XSOAR / PagerDuty) giao task]
        ↓ webhook → Gateway
[Task Engine] tạo ticket + gán user + set SLA deadline
        ↓
[Push notification] → App
        ↓
[T2/T3 xử lý trên app] → update status → sync về SOAR
```

**Luồng SSH:**
```
[T3 mở SSH Terminal trên app]
        ↓ request qua Gateway
[SSH Proxy trên Gateway] xác thực device cert + tier T3
        ↓ tunnel qua Connector
[Connector] kết nối SSH vào server nội bộ
        ↓
[Mọi lệnh gõ] → audit log immutable → lưu Gateway
```

**Luồng AI Chat:**
```
[T2/T3 hỏi AI về incident]
        ↓
[Gateway AI Proxy] inject context: alert + org + lịch sử
        ↓
[Claude API] trả lời
        ↓
[App] hiển thị + lưu lịch sử hội thoại
```

### 2.4 Tech Stack

| Layer | Công nghệ | Vai trò |
|---|---|---|
| Mobile | Flutter 3.x + Riverpod + GoRouter | UI, state management, navigation |
| HTTP Client | Dio + Retrofit | API calls, interceptor |
| WebSocket Client | web_socket_channel | Real-time alert |
| Local Storage | Hive (encrypted) | Cache, offline data |
| Charts | fl_chart | Biểu đồ report |
| Biometric | local_auth | FaceID / fingerprint |
| SSH Terminal | xterm.js (WebView) / ssh2 | Remote access in-app |
| Backend | NestJS (TypeScript) | API Gateway, business logic |
| Database | PostgreSQL (RLS) | Multi-tenant data store |
| Cache | Redis | Session, real-time state, queue |
| Queue | BullMQ | Async alert processing |
| WebSocket Server | Socket.io | Real-time hub |
| Push | FCM + APNs | Mobile notification |
| AI | Claude API (Anthropic) | AI Chat assistant |
| Connector | NestJS / Go | On-prem data collector |
| Monitoring | Sentry + Grafana | Error tracking, ops dashboard |
| CI/CD | GitHub Actions | Auto build + deploy |
| Deploy | Docker + Nginx | Container runtime |

---

## 3. Multi-tenant & RBAC 3 Tier

### Mô hình Tier per-user

Tier **gán tại cấp user**, không cố định theo tổ chức. Admin org tự quản lý tier cho user trong org mình, trong giới hạn V2Secure cấp.

| Tier | Tên | Quyền | Nội dung thấy được |
|---|---|---|---|
| T1 | Viewer | Chỉ xem | Tổng quan, trạng thái dịch vụ, alert critical |
| T2 | Analyst | Xem + tương tác | Alert feed, ack, escalate, log, báo cáo |
| T3 | Engineer | Toàn quyền | T2 + raw data, cấu hình, AI assistant |

### Kiến trúc phân quyền

```
[JWT Token]
  user_id + org_id + tier
        ↓
[Auth Middleware — Gateway]
  Verify token + check tier per endpoint
        ↓
[PostgreSQL RLS]
  WHERE org_id = $current_org (tự động)
  V2Secure engineer: super admin, switch org
  Mọi action T3: ghi audit log đầy đủ
```

### Multi-tenant isolation
- Mọi bảng có `org_id`, RLS tự động filter — không thể query chéo org
- V2Secure engineer xem được tất cả org, mọi action phải có audit log
- Cross-org penetration test bắt buộc trước khi release

---

## 4. Connector & On-premise Integration

Connector Agent cài trong DMZ khách hàng, chỉ kết nối **outbound HTTPS port 443** ra Gateway — khách hàng không cần mở firewall inbound.

Trước khi data rời on-prem, Connector bắt buộc đi qua **Sanitization Layer**: lọc, hash các thông tin nhạy cảm, chỉ đẩy metadata cần thiết — không đẩy raw log, IP thật, credentials.

Push notification hoạt động theo nguyên tắc **"dumb push, smart pull"**: FCM/APNs chỉ báo "có alert mới", app tự pull chi tiết về sau — cloud không thấy nội dung thật.

Connector v1.0 hỗ trợ: **SIEM, WAF, EDR, TI**.

---

## 5. Schema chung (API Contract)

Schema chung là **hợp đồng bắt buộc** giữa 3 track. Connector phải normalize data về schema này trước khi đẩy lên — Gateway không xử lý raw format của từng giải pháp.

Có 2 object chính: **SolutionStatus** (trạng thái giải pháp) và **Alert** (cảnh báo). Cả hai đều chứa `org_id` để đảm bảo multi-tenant isolation.

Schema được lock sau tuần 2, có versioning, mọi thay đổi phải qua review Lead.

---

## 6. Alert Engine & Real-time

Alert từ Connector vào Gateway được xử lý qua **Rule Engine** phân loại severity, đưa vào **BullMQ queue** async để không mất alert khi tải cao, sau đó router theo tier (T1 chỉ nhận critical, T2/T3 nhận đầy đủ).

Kết quả được đẩy ra hai kênh song song: **WebSocket** cho real-time trong app và **FCM/APNs** cho push notification khi app đóng.

Gateway giám sát health từng connector qua heartbeat — tự động cảnh báo khi connector offline.

---

## 7. Các module chức năng

### 7.1 Auth Module
- Đăng nhập email/password + TOTP (Google Authenticator)
- Biometric: FaceID / TouchID / fingerprint
- JWT access token + refresh token rotation
- Auto-lock sau thời gian không dùng
- Session management, revoke token khi logout

### 7.2 Dashboard Module *(tất cả tier)*
- **T1 (Chủ/Quản lý):** Tổng quan bằng màu sắc (xanh/vàng/đỏ), health score từng giải pháp, không có chi tiết kỹ thuật
- **T2/T3:** Alert feed real-time, status grid chi tiết, metrics 24h, danh sách service sống/chết
- Cảnh báo SSL sắp hết hạn, domain sắp hết hạn
- WebSocket update tự động, không cần refresh tay

### 7.3 Alert & Cảnh báo Module
- Nhận alert từ TI (Threat Intelligence), EDR, WAF, SIEM
- Cảnh báo tấn công: brute force, malware, lateral movement...
- Cảnh báo hạ tầng: service down, SSL < 30 ngày, domain < 30 ngày
- Filter severity / nguồn / thời gian
- **T2:** Acknowledge, escalate, ghi chú
- **T3:** Toàn quyền xử lý, đóng alert, assign
- Deep link từ push notification vào thẳng alert detail

### 7.4 Task & Workflow Module *(T2/T3)*
- Nhận task được giao từ SOAR (PagerDuty, Cortex XSOAR...)
- Xử lý SLA ticket — hiển thị deadline, trạng thái, ưu tiên
- Workflow incident: Open → In Progress → Resolved
- Lịch sử xử lý, audit trail từng bước
- Thông báo khi task sắp breach SLA

### 7.5 AI Chat Module *(T2/T3)*
- Trò chuyện với AI về alert, incident đang xảy ra
- Hỏi đáp kỹ thuật: phân tích log, giải thích CVE, đề xuất fix
- Context inject: alert hiện tại + org + lịch sử incident
- Lưu lịch sử hội thoại theo session
- Rate limit kiểm soát chi phí API

### 7.6 Remote Access Module *(T3)*
- SSH vào server/thiết bị trong hệ thống khách hàng (qua tunnel)
- Terminal in-app với full audit log (mọi lệnh gõ đều được ghi lại)
- Debug, kiểm tra log trực tiếp
- Whitelist lệnh nguy hiểm — một số lệnh yêu cầu xác nhận thêm

### 7.7 Report Module *(T1/T2/T3)*
- **T1:** Báo cáo tóm tắt — số incident, tình trạng bảo mật tháng, SLA đạt được
- **T2/T3:** Biểu đồ chi tiết, alert trend, severity breakdown, drill-down theo giải pháp
- Filter thời gian, export PDF/CSV

### 7.8 Admin Module *(V2Secure internal)*
- Quản lý org, user, tier

- Quản lý connector registry
- Xem audit log toàn hệ thống
- Switch org (V2Secure engineer)

---

## 8. Tech Stack

| Layer | Công nghệ | Track |
|---|---|---|
| Mobile | Flutter 3.x (Dart) | A |
| State management | Riverpod | A |
| Navigation | GoRouter | A |
| HTTP | Dio + Retrofit | A |
| WebSocket client | web_socket_channel | A |
| Local storage | Hive (encrypted) | A |
| Charts | fl_chart | A |
| Biometric | local_auth | A |
| Backend | NestJS (TypeScript) | B |
| Database | PostgreSQL (RLS) | B |
| Cache | Redis | B |
| Queue | BullMQ | B |
| WebSocket server | Socket.io | B |
| Push notification | FCM + APNs | B |
| AI | Claude API (Anthropic) | B |
| Connector runtime | NestJS / Go | C |
| Monitoring | Sentry + Grafana | B/C |
| CI/CD | GitHub Actions | A/B/C |
| Deploy | Docker + Nginx | B/C |

---

## 9. Database

### Các bảng chính

```
organizations          — org_id, name, max_tier, config
users                  — user_id, org_id, email, tier, biometric_enabled
user_sessions          — session_id, user_id, device_info, last_active
connectors             — connector_id, org_id, solution_type, status, last_heartbeat
solution_statuses      — theo schema chung, partitioned by org_id
alerts                 — theo schema chung, partitioned by org_id
alert_actions          — alert_id, user_id, action, note, timestamp
reports                — org_id, type, period, generated_at, data
audit_logs             — user_id, org_id, action, ip, device, timestamp
ai_conversations       — user_id, org_id, messages[], created_at
push_subscriptions     — user_id, device_token, platform, tier
```

### Multi-tenant strategy

```sql
-- RLS policy mẫu
CREATE POLICY org_isolation ON alerts
  USING (org_id = current_setting('app.current_org_id')::uuid);

-- V2Secure engineer bypass
CREATE POLICY v2secure_admin ON alerts
  USING (current_setting('app.is_superadmin')::bool = true);
```

---

## 10. Bảo mật

### Mobile
- Certificate pinning — mọi API call, chặn MITM
- Jailbreak / Root detection — cảnh báo hoặc block app
- Encrypt at rest — Keychain (iOS) / Keystore (Android), Hive encrypted
- Audit log client — ghi action + màn hình + timestamp
- Biometric bắt buộc khi mở lại sau auto-lock

### Gateway
- OWASP API Top 10 — review toàn bộ endpoint
- Rate limiting per-user và per-org
- Input validation toàn bộ endpoint
- Audit log server — mọi action T3 kèm IP + timestamp
- Pentest: SQL injection, auth bypass, IDOR, mass assignment

### Connector
- Auth token rotation định kỳ giữa Connector ↔ Gateway
- mTLS hoặc TLS 1.3 cho transport
- Least privilege — chỉ quyền đọc, không ghi vào hệ thống khách
- Immutable audit log local trước khi sync về Gateway

### Kiểm thử bảo mật
- OWASP Mobile Top 10 checklist
- Cross-org isolation test — thử lấy data org khác
- Pentest nội bộ cả 3 track trước release
- Fix toàn bộ lỗ hổng tìm được

---

## 11. Checklist trước khi code

```
[ ] Xác định khách hàng mục tiêu v1.0 (nội bộ hay ship cho khách?)
[ ] Xác định SIEM/WAF/EDR cụ thể cần tích hợp
[ ] Khảo sát API nội bộ từng giải pháp — format, endpoint, stability
[ ] Định nghĩa whitelist field được phép rời on-prem
[ ] Lock schema chung sau tuần 2
[ ] Apple Enterprise Program đã đăng ký ($299/năm)
[ ] Môi trường dev/staging/prod đã tách biệt
[ ] PostgreSQL RLS đã setup và test isolation từ ngày 1
[ ] Mock data service sẵn sàng (Track A không chờ Track B/C)
[ ] CI/CD pipeline tự động build + deploy
[ ] Sentry + Grafana đã cấu hình
[ ] Definition of done đã thống nhất trong team
[ ] Quy trình thay đổi schema đã có người phụ trách
[ ] Quy trình xử lý bug nghiêm trọng giữa sprint đã rõ
[ ] Quyết định cắt feature khi milestone trễ do ai đưa ra
```

---

*V2Secure.vn | Cập nhật: 05/2026 | Version: 1.0*
