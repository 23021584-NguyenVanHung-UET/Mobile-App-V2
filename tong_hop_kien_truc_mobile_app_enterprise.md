# TỔNG HỢP: KIẾN TRÚC MOBILE APP CHO HỆ THỐNG ENTERPRISE
## Từ tổng quan đến giải pháp cyber security & case study Splunk

> **Phiên bản:** 1.0
> **Phạm vi:** Từ kế hoạch dự án Flutter cơ bản → kiến trúc mobile cho hệ thống đóng kín → case study Splunk Secure Gateway

---

## MỤC LỤC

- [Phần I — Kế hoạch phát triển app Flutter cơ bản](#phần-i--kế-hoạch-phát-triển-app-flutter-cơ-bản)
- [Phần II — Luồng xử lý hệ thống lớn có mobile app](#phần-ii--luồng-xử-lý-hệ-thống-lớn-có-mobile-app)
- [Phần III — 4 hướng giải pháp cho hệ thống đóng kín](#phần-iii--4-hướng-giải-pháp-cho-hệ-thống-đóng-kín)
- [Phần IV — Bài toán cyber security on-premise (WAF/SIEM/EDR/NAC)](#phần-iv--bài-toán-cyber-security-on-premise)
- [Phần V — Case study chi tiết: Splunk Secure Gateway + Spacebridge](#phần-v--case-study-chi-tiết-splunk-secure-gateway--spacebridge)
- [Phần VI — Khuyến nghị áp dụng](#phần-vi--khuyến-nghị-áp-dụng)

---

# PHẦN I — KẾ HOẠCH PHÁT TRIỂN APP FLUTTER CƠ BẢN

## 1.1 Tổng quan dự án

Phát triển ứng dụng mobile đa nền tảng (iOS & Android) bằng Flutter phục vụ:
- **Nhân viên nội bộ:** Quản lý công việc, tra cứu thông tin, giao tiếp nội bộ
- **Khách hàng:** Trải nghiệm dịch vụ, tra cứu, hỗ trợ và tương tác

## 1.2 Tech Stack đề xuất

| Thành phần | Công nghệ |
|---|---|
| Framework | Flutter 3.x (Dart) |
| State Management | flutter_bloc (BLoC/Cubit) |
| HTTP Client | Dio + Retrofit |
| Local Storage | Hive / SharedPreferences |
| Navigation | GoRouter |
| Push Notification | Firebase Cloud Messaging (FCM) |
| Authentication | JWT + Refresh Token |
| CI/CD | GitHub Actions / GitLab CI |
| Analytics | Firebase Analytics |
| Crash Reporting | Firebase Crashlytics |

## 1.3 Kiến trúc Flutter (Clean Architecture)

```
lib/
├── core/                   # Shared utilities, constants, theme
│   ├── api/                # API client, interceptors
│   ├── auth/               # Auth logic, token management
│   ├── storage/            # Local storage
│   └── theme/              # Colors, typography, spacing
├── features/
│   ├── internal/           # Module nội bộ
│   └── customer/           # Module khách hàng
├── shared/                 # Widget dùng chung
└── main.dart
```

## 1.4 Roadmap 18 tuần — 5 giai đoạn

1. **Khởi động & Thiết kế** (Tuần 1–3): UI/UX, kiến trúc core
2. **Core & Module Nội bộ** (Tuần 4–8): Auth, dashboard, tasks
3. **Module Khách hàng** (Tuần 9–13): Đăng ký, sản phẩm, đặt hàng
4. **Kiểm thử & Hoàn thiện** (Tuần 14–16): Testing, tối ưu
5. **Triển khai** (Tuần 17–18): Deploy stores, monitoring

---

# PHẦN II — LUỒNG XỬ LÝ HỆ THỐNG LỚN CÓ MOBILE APP

## 2.1 Kiến trúc 7 tầng

Các hệ thống lớn thường có 7 tầng theo thứ tự:

### Tầng 1: Client Layer
- Flutter app (iOS/Android), Web app
- Giao tiếp qua HTTPS/TLS
- **Không bao giờ gọi thẳng vào DB hay service nội bộ**

### Tầng 2: API Gateway
- Cổng vào duy nhất
- Xử lý: xác thực token, rate limiting, routing, ghi log
- Mobile chỉ cần biết 1 endpoint

### Tầng 3: Load Balancer
- Phân tải request ra nhiều instance
- Scale ngang khi user tăng

### Tầng 4: Microservices
- Mỗi service làm 1 việc:
  - Auth Service (JWT, OAuth)
  - Business Service (logic chính)
  - Notification Service (FCM, email, SMS)

### Tầng 5: Cache + Message Queue
- **Redis cache:** Lưu data hot, session, kết quả query phổ biến
- **Message Queue (Kafka/RabbitMQ):** Xử lý bất đồng bộ — gửi email, notification không cần chờ

### Tầng 6: Data Layer
- Primary DB (ghi)
- Read Replica (đọc, giảm tải)
- NoSQL/S3 cho file media

### Tầng 7: Observability
- Firebase Crashlytics
- Prometheus, Grafana
- Sentry, ELK Stack
- Alert khi có sự cố

## 2.2 Sơ đồ luồng

```
[Mobile/Web Client]
        ↓ HTTPS
[API Gateway] ─────→ [CDN]
        ↓
[Load Balancer]
        ↓
[Auth] [Business] [Notification] ← Microservices
        ↓
[Redis Cache] [Message Queue]
        ↓
[Primary DB] [Read Replica] [NoSQL/S3]
        ↓
[Monitoring · Tracing · Alerting]
```

---

# PHẦN III — 4 HƯỚNG GIẢI PHÁP CHO HỆ THỐNG ĐÓNG KÍN

Khi bán giải pháp cho doanh nghiệp có hệ thống on-premise/đóng kín (không expose internet), có **4 hướng chính**:

## 3.1 Hướng ① — API Gateway / Reverse Proxy

**Phổ biến nhất.** Dựng API Gateway ở DMZ, khách hàng chỉ mở port 443 ra ngoài. Toàn bộ hệ thống nội bộ vẫn đóng.

**Sản phẩm tham khảo:** Kong Gateway, AWS API Gateway, Nginx reverse proxy, Cloudflare Tunnel.

**Ưu/Nhược:**
- ✅ Dễ triển khai, không cần sửa hệ thống cũ
- ❌ Phải mở 1 cổng ra ngoài (dù chỉ 443)

## 3.2 Hướng ② — VPN / Tunnel

User phải bật VPN trước khi dùng app. UX kém — phù hợp app nội bộ nhân viên (B2E), không phù hợp B2C.

**Sản phẩm tham khảo:** Cisco AnyConnect, WireGuard, ZeroTier, Tailscale.

**Ưu/Nhược:**
- ✅ Bảo mật cao, không đổi hạ tầng
- ❌ UX kém — user phải bật VPN
- ❌ Không phù hợp khách hàng B2C

## 3.3 Hướng ③ — Hybrid Cloud Agent ⭐ (Xu hướng hiện đại nhất)

Cài một **agent nhỏ** trong mạng khách hàng. Agent **chủ động kết nối ra** cloud (outbound) — IT khách hàng không cần mở bất kỳ firewall inbound nào.

**Sản phẩm tham khảo:**
- Cloudflare Tunnel (cloudflared)
- Azure Hybrid Connection
- AWS PrivateLink
- MuleSoft Runtime Agent
- Boomi Atom
- Workato On-prem Agent

**Ưu/Nhược:**
- ✅ Hệ thống khách không cần mở port
- ✅ UX tốt như cloud
- ✅ Kết hợp được cloud features
- ❌ Cần cài agent trên máy khách

## 3.4 Hướng ④ — Full On-Premise

Toàn bộ stack được deploy trong hạ tầng khách hàng. Không có kết nối cloud.

**Sản phẩm tham khảo:** Đóng gói Helm Chart / Docker Compose tự bán cho khách.

**Ưu/Nhược:**
- ✅ Dữ liệu không rời khỏi hệ thống khách
- ✅ Tuân thủ compliance cao nhất
- ❌ Chi phí triển khai cao
- ❌ Khó update / bảo trì
- ❌ Push notification cần giải pháp riêng (không dùng FCM được)

---

# PHẦN IV — BÀI TOÁN CYBER SECURITY ON-PREMISE

## 4.1 Bối cảnh bài toán

Khách hàng đang vận hành full bộ giải pháp bảo mật **on-premise**:
- **WAF** — bảo vệ web app
- **SIEM** — Splunk, QRadar, ArcSight
- **EDR** — CrowdStrike, SentinelOne, Defender
- **NAC** — Cisco ISE, Aruba ClearPass
- **Firewall** — Palo Alto, Fortinet, Check Point

**Ràng buộc:**
- Hệ thống **đóng kín**
- Toàn bộ **log và thông tin nội bộ** không được lộ ra ngoài
- Tuân thủ compliance nghiêm ngặt

**Yêu cầu:**
- SOC analyst giám sát từ xa qua mobile app
- Có thể ra quyết định trên app (block IP, isolate host, quarantine)
- Push notification real-time
- Audit trail đầy đủ

## 4.2 Bốn pattern các vendor lớn đang dùng

| Pattern | Phù hợp với | Vendor tham khảo |
|---|---|---|
| ① Vendor Cloud Bridge | Doanh nghiệp tư nhân, ngân hàng | Palo Alto Cortex XSOAR, CrowdStrike Falcon, SentinelOne, MS Defender |
| ② Read-only Mirror / Data Diode | Quân đội, hạ tầng trọng yếu | Owl Cyber Defense, Waterfall Security, Fox-IT |
| ③ Push Notification ngược | Mọi giải pháp có mobile | Splunk Mobile, IBM QRadar Mobile, MS Sentinel |
| ④ Approval Workflow | Khi cần ra lệnh từ mobile | Cortex XSOAR, ServiceNow SecOps, CyberArk PAM |

## 4.3 Pattern ① — Vendor Cloud Bridge

**Mô tả:** Vendor cung cấp cloud service làm cầu nối. Collector Agent cài trong DMZ khách hàng, chỉ kết nối **outbound HTTPS** ra cloud, đẩy *tập hợp con đã lọc* dữ liệu.

**Sanitize trước khi rời on-prem:**
- ✅ Hash/anonymize PII
- ✅ Drop raw payload
- ✅ Whitelist field
- ✅ Filter theo severity
- ❌ KHÔNG đẩy: raw log, IP nội bộ thật, credentials, file samples

## 4.4 Pattern ② — Data Diode (Air-gap thật sự)

**Mô tả:** Sử dụng data diode hardware (chỉ truyền một chiều vật lý) đẩy log từ production sang mirror zone. Mobile chỉ đọc, **không có đường ngược lại**.

**Đặc điểm:**
- Không thể quay ngược về vật lý
- Mobile chỉ giám sát, không can thiệp
- Muốn ra lệnh phải gọi cho NOC nội bộ

**Phù hợp:** Quân đội, an ninh quốc gia, hạ tầng trọng yếu (điện, nước, dầu khí, hạt nhân).

## 4.5 Pattern ③ — "Dumb Push, Smart Pull"

**Bài toán:** FCM/APNs cần internet — không gọi được từ on-prem đóng kín.

**Giải pháp:**
1. SIEM tạo alert → Connector sanitize, encrypt, sign
2. Connector đẩy outbound HTTPS ra Vendor Relay
3. Relay forward FCM/APNs với payload **trống** chỉ chứa "có alert mới"
4. App nhận push → user mở app
5. App **pull chi tiết qua agent tunnel** về on-prem để lấy dữ liệu thật

**Kết quả:** Cloud relay là zero-knowledge — không thấy nội dung alert thực sự.

## 4.6 Pattern ④ — Approval Workflow cho lệnh từ mobile

**7 tầng bảo vệ trên đường lệnh đi:**
1. 🔐 Mobile: device certificate + biometric + PIN
2. 📝 Cloud: validate JWT signature + role + scope
3. ⏱️ Cloud: TTL ngắn (30s–5min)
4. 👥 Optional 4-eyes: cần 2 analyst duyệt
5. 🛡️ Agent: verify lại chữ ký + check policy nội bộ
6. 📋 Agent: local audit log immutable + sync về SIEM
7. 🚦 Whitelist action: chỉ một số lệnh được phép từ mobile

**Whitelist action điển hình:**
- ✅ Cho phép từ mobile: Isolate endpoint, Block IP, Quarantine file, Acknowledge alert, Tag incident
- ❌ Không cho phép từ mobile: Sửa firewall rule, Sửa SIEM rule, Tạo/xóa user, Disable EDR, Export raw log

---

# PHẦN V — CASE STUDY CHI TIẾT: SPLUNK SECURE GATEWAY + SPACEBRIDGE

## 5.1 Tổng quan

Splunk đã giải bài toán mobile cho on-premise đóng kín bằng kiến trúc tên là **Splunk Secure Gateway (SSG) + Spacebridge** — đây là một trong những reference architecture tốt nhất trên thị trường.

## 5.2 Hai thành phần cốt lõi

### Splunk Secure Gateway (SSG)
- Một app cài thẳng vào Splunk Enterprise instance trong on-prem khách hàng
- Đóng vai trò back-end infrastructure để giao tiếp giữa mobile và Splunk platform

### Spacebridge
- Cloud relay được Splunk host trên hạ tầng cloud chung
- Làm trung gian định tuyến dữ liệu **đã mã hóa** giữa mobile và Splunk platform
- Endpoint: `prod.spacebridge.spl.mobi`
- Có sẵn ở nhiều region: North America, Europe, Asia Pacific

## 5.3 Cách kết nối — Điểm hay nhất

**SSG chỉ yêu cầu mở port 443 outbound** đến `prod.spacebridge.spl.mobi`. Spacebridge định tuyến hai chiều dữ liệu mã hóa qua **WebSocket / gRPC**.

**Hệ quả:**
- Khách hàng **KHÔNG cần mở bất kỳ inbound port nào**
- SSG chủ động kết nối ra (giống "agent phone home")
- Mobile cũng kết nối ra Spacebridge
- Spacebridge ghép 2 đầu lại với nhau

```
[Mobile App] ──→ outbound 443 ──→ [Spacebridge Cloud] ←── outbound 443 ←── [SSG on-prem]
                                  prod.spacebridge.spl.mobi
                                  (chỉ relay encrypted blobs)
```

## 5.4 End-to-End Encryption (chi tiết kỹ thuật)

**Thuật toán:**
- **Libsodium** + **TLS 1.2** (mã hóa nhiều tầng)
- **ECIES** (Elliptic Curve Integrated Encryption Scheme) — hybrid encryption

**Keypair:**
- Mobile: tự sinh keypair **ECC 256-bit** khi load app
- SSG: tự sinh keypair **ECC 256-bit** khi cài app
- Spacebridge KHÔNG có private key — chỉ thấy public key hash

**Luồng đăng ký device:**
1. Connected Experiences app cung cấp authentication code (refresh mỗi 15 phút)
2. User nhập code vào Splunk Mobile
3. Client gửi public key + metadata đến Spacebridge
4. Client poll registration với auth code + client ID
5. SSG gửi auth code đến Spacebridge
6. Spacebridge gửi device public key + metadata đến SSG
7. SSG gửi auth code, client ID, app public key, encrypted credentials đến Spacebridge
8. Client nhận encrypted credentials và app public keys → đăng ký hoàn tất

**Trong quá trình truyền tin:**
- Sender mã hóa payload bằng public key của receiver
- Client identify với Spacebridge bằng hash của public key
- Toàn bộ payload được sign bằng private key của sender
- Spacebridge verify signature và verify sender được phép gửi cho receiver
- **Routing information được anonymize** — danh tính sender/receiver là private

**Spacebridge chỉ là "postman":**
- Cầm "phong bì" mã hóa, đưa qua đưa lại
- Không có chìa khóa để mở
- KHÔNG lưu data — chỉ lưu thông tin định tuyến đã anonymize
- KHÔNG persist user data

## 5.5 Compliance

**Đã đạt chứng nhận:**
- ✅ SOC2 Type 2
- ✅ ISO 27001
- ✅ HIPAA (cho Splunk Cloud regulated environment)
- ✅ PCI-DSS (cho Splunk Cloud regulated environment)

**Giới hạn:**
- ❌ KHÔNG dùng FIPS 140-2 validated Splunk Cryptographic Module
- ❌ KHÔNG có sẵn cho GovCloud hoặc FedRAMP environments

## 5.6 Private Spacebridge — variant cho khách cực đóng kín

Splunk có sẵn variant **Private Spacebridge** cho khách hàng không muốn dùng cloud của Splunk.

**Trường hợp sử dụng:**
- Khách muốn deploy Connected Experiences apps trên **closed network**
- Khách không thể dùng Spacebridge global hosted (do compliance, privacy laws)

**Triển khai kỹ thuật:**
- Deploy qua **Helm chart**
- Chạy trên Kubernetes namespace `spacebridge`
- Pod: `spacebridge-service`
- DaemonSet: `fluentd` (cho log forwarding)
- Network policy: chỉ accept ingress từ 2 ports TCP (gRPC và HTTP)
- Network policy: hạn chế egress khỏi spacebridge namespace, ngoại trừ Splunk log forwarding
- Internal resources (Redis...) không thể truy cập từ bên ngoài namespace
- Yêu cầu admin quen với Kubernetes và Helm

**Trade-off quan trọng:**
- ❌ **Private Spacebridge KHÔNG hỗ trợ push notifications cho mobile devices**
- Mobile users vẫn có thể xem dashboards
- Nhưng KHÔNG nhận được alert notifications

→ **Lý do:** Push notification phải đi qua FCM (Android) / APNs (iOS), mà các kênh này phải đi qua Splunk-hosted Spacebridge. Self-host thì mất tính năng push.

## 5.7 Sơ đồ kiến trúc Splunk

```
┌─────────────────────┐                                 ┌─────────────────────┐
│   Splunk Mobile     │                                 │  Splunk Enterprise  │
│   (Client Device)   │                                 │   (On-premise)      │
│                     │                                 │                     │
│  ECC 256-bit        │                                 │  Splunk Secure      │
│  keypair            │                                 │  Gateway (SSG) app  │
│                     │                                 │                     │
│  Connected          │                                 │  ECC 256-bit        │
│  Experience apps    │                                 │  keypair            │
└──────────┬──────────┘                                 └──────────┬──────────┘
           │                                                       │
           │ outbound 443                       outbound 443       │
           │ WebSocket/gRPC                     WebSocket/gRPC     │
           │ over TLS 1.2                       over TLS 1.2       │
           │                                                       │
           ▼                                                       ▼
┌──────────────────────────────────────────────────────────────────────────┐
│                    SPACEBRIDGE (Splunk Cloud)                            │
│                    prod.spacebridge.spl.mobi                             │
│                                                                          │
│  • WebSocket/gRPC Router — relay encrypted blobs                         │
│  • Anonymized Routing — chỉ thấy public key hash                         │
│  • Push Notification Hub — FCM/APNs gateway                              │
│  • Hybrid encryption: Libsodium ECIES + TLS 1.2                          │
│  • Verify signatures, verify sender authorization                        │
│                                                                          │
│  ⚠️  KHÔNG lưu data · KHÔNG decrypt được · CHỈ relay                     │
│  ✅  SOC2 Type 2 · ISO 27001 · HIPAA · PCI-DSS                           │
└──────────────────────────────────────────────────────────────────────────┘
```

## 5.8 3 Bài học rút ra từ Splunk

Splunk đã chứng minh **3 nguyên tắc** sau là khả thi và được khách hàng enterprise toàn cầu chấp nhận:

### Nguyên tắc 1: Outbound-only connection
- Không cần khách mở firewall inbound
- Đây là kiến trúc thân thiện nhất với IT khách hàng
- Cả mobile và SSG đều khởi tạo outbound

### Nguyên tắc 2: Zero-knowledge cloud relay
- Cloud relay không có private key
- Kể cả nếu cloud bị compromise cũng không lộ data
- Routing information được anonymize hoàn toàn

### Nguyên tắc 3: Có sẵn variant self-host
- Cho khách hàng cực nhạy cảm
- Chấp nhận trade-off (mất push notification)
- Đóng gói qua Helm chart, Kubernetes-native

---

# PHẦN VI — KHUYẾN NGHỊ ÁP DỤNG

## 6.1 Kiến trúc đề xuất cho giải pháp của bạn

Áp dụng pattern **Splunk-style** kết hợp với **Approval Workflow** từ Cortex XSOAR:

```
┌─────────────────────────────────────────────────────────────────┐
│                    MOBILE APP (Flutter)                          │
│       MDM enrolled · Device cert · Biometric · MFA              │
│              ECC 256-bit keypair (E2E encryption)               │
└──────────────────────────┬──────────────────────────────────────┘
                           │ outbound 443 (WebSocket/gRPC + TLS)
┌──────────────────────────▼──────────────────────────────────────┐
│              CLOUD RELAY (Spacebridge-style)                     │
│                                                                  │
│  • WebSocket Router — relay encrypted blobs                      │
│  • Zero-knowledge — không decrypt được                           │
│  • Anonymized routing                                            │
│  • Push notification hub (FCM/APNs)                              │
│  • Approval queue (signed JWT + TTL)                             │
└────────────────────────┬─────────────────────────────────────────┘
                         │ outbound 443 (poll-based)
┌────────────────────────▼─────────────────────────────────────────┐
│              CONNECTOR AGENT (DMZ khách hàng)                    │
│                                                                  │
│  • Outbound-only WebSocket connection                            │
│  • ECC 256-bit keypair                                           │
│  • Sanitization Layer — hash/filter/whitelist                    │
│  • Action Executor — verify sign + policy check + audit          │
└────────────────────────┬─────────────────────────────────────────┘
                         │ Internal API
┌────────────────────────▼─────────────────────────────────────────┐
│              INTERNAL NETWORK (Đóng kín)                         │
│                                                                  │
│   SIEM    EDR    WAF    NAC    Firewall    Audit Log Store      │
└──────────────────────────────────────────────────────────────────┘
```

## 6.2 7 nguyên tắc thiết kế

1. **Outbound-only** — Cài Connector Agent trong DMZ, chỉ kết nối ra (port 443). Khách hàng không cần mở firewall inbound.

2. **E2E Encryption (ECIES)** — Mỗi đầu (mobile, agent) tự sinh keypair ECC. Cloud relay không có private key, không decrypt được.

3. **Sanitize nghiêm ngặt** — Trước khi đẩy ra cloud: hash PII, drop raw payload, whitelist field, filter theo severity. Không bao giờ đẩy raw log, IP nội bộ thật, credentials.

4. **"Dumb push, smart pull"** — FCM/APNs chỉ chứa "có alert mới". App pull chi tiết qua agent tunnel khi user mở.

5. **Approval workflow có chữ ký số** — Mọi action từ mobile: sign bằng device cert + biometric, validate ở cloud (signature + role + scope + TTL), agent verify lại + check policy + audit log.

6. **Whitelist action** — Chỉ cho phép một số lệnh hạn chế từ mobile. Lệnh nguy hiểm phải làm trên console nội bộ.

7. **Variant Full On-Prem** — Đóng gói thành Helm chart cho khách cực nhạy cảm (chấp nhận trade-off mất push notification, tương tự Private Spacebridge).

## 6.3 Cung cấp 2 mode triển khai (giống Splunk)

| Tiêu chí | Mode A: Cloud Relay | Mode B: Private Self-host |
|---|---|---|
| Đối tượng | Doanh nghiệp tư nhân, ngân hàng | Quân đội, chính phủ, hạ tầng trọng yếu |
| Push notification | ✅ Có (qua FCM/APNs) | ❌ Không (hoặc qua SMS/email) |
| Compliance | SOC2, ISO 27001, HIPAA, PCI-DSS | Phụ thuộc khách hàng tự audit |
| Triển khai | Khách chỉ cài Connector Agent | Khách deploy full Helm chart |
| Vận hành | Vendor lo cloud | Khách tự vận hành K8s |
| Chi phí | Subscription | License + on-prem infra |

## 6.4 Bảng so sánh các vendor cyber security

| Vendor | Pattern | Mode On-Prem | Push Notification |
|---|---|---|---|
| **Splunk Mobile** | SSG + Spacebridge cloud relay | Có Private Spacebridge | Có ở cloud, không ở private |
| **Palo Alto Cortex XSOAR Mobile** | Hybrid agent + cloud bridge + approval | Có | Có |
| **CrowdStrike Falcon Mobile** | Cloud-native EDR | Hạn chế | Có |
| **IBM QRadar Mobile** | Console connector | Có on-prem deploy | Có |
| **Microsoft Sentinel/Defender Mobile** | Azure cloud bridge | Hạn chế | Có |
| **SentinelOne Mobile** | Cloud-native XDR | Có | Có |
| **Owl/Waterfall** | Data diode hardware | Bắt buộc | Không |

## 6.5 Roadmap triển khai đề xuất (20 tuần)

### Phase 1 — Foundation (Tuần 1-4)
- Thiết kế Connector Agent (outbound only, sanitize layer)
- Setup Cloud Relay (WebSocket router, E2E encryption)
- Định nghĩa whitelist action với khách hàng
- PoC kết nối agent ↔ cloud trong môi trường lab

### Phase 2 — Mobile App Core (Tuần 5-9)
- Flutter app với MDM enrollment
- Device certificate + biometric flow
- Dashboard giám sát (read-only)
- Push notification ngược (dumb push, smart pull)

### Phase 3 — Approval Workflow (Tuần 10-13)
- JWT signing trên mobile
- Approval queue + TTL ngắn
- Action Executor trên agent với policy check
- Local audit log immutable
- Optional 4-eyes approval

### Phase 4 — Hardening & Compliance (Tuần 14-16)
- Penetration test toàn bộ flow
- Compliance audit (ISO 27001, NIST, SOC2)
- Disaster recovery test
- Tài liệu hóa cho khách hàng

### Phase 5 — Production & Variants (Tuần 17-20)
- Triển khai cho khách hàng pilot
- Đóng gói Private Self-host variant (Helm Chart)
- SLA monitoring
- Bàn giao + đào tạo

## 6.6 Phân tích rủi ro

| Rủi ro | Mức độ | Giảm thiểu |
|---|---|---|
| Cloud relay bị compromise | Cao | E2E encryption, zero-knowledge relay, vendor SOC2/ISO 27001 |
| Mobile bị mất/đánh cắp | Trung bình | MDM remote wipe, biometric, device cert revoke |
| Lệnh từ mobile bị giả mạo | Cao | Multi-layer signature, TTL ngắn, agent verify lại |
| Agent on-prem bị tấn công | Cao | Hardening, isolated network, immutable audit log |
| FCM/APNs leak metadata | Trung bình | Chỉ đẩy ID, không nội dung; E2E encrypt payload |
| Khách không đồng ý dùng cloud | Cao | Có sẵn variant Private Self-host |
| Compliance audit fail | Cao | Thiết kế theo ISO 27001/NIST/SOC2 từ đầu |

---

## TÀI LIỆU THAM KHẢO

### Splunk Documentation
- About Splunk Secure Gateway: https://docs.splunk.com/Documentation/SecureGateway/
- Spacebridge Security Process: https://docs.splunk.com/Documentation/SecureGateway/3.9.4/Admin/Security
- Private Spacebridge: https://docs.splunk.com/Documentation/PrivateSpacebridge/
- Compliance Standards: https://docs.splunk.com/Documentation/SecureGateway/3.9.4/Admin/Compliance

### Tiêu chuẩn liên quan
- ISO/IEC 27001:2022
- NIST SP 800-53, NIST CSF
- PCI-DSS v4.0
- SOC 2 Type II
- HIPAA
- FIPS 140-2 (cho thị trường Mỹ chính phủ)
- FedRAMP

### Sản phẩm tham khảo
- Splunk Mobile + Secure Gateway
- Palo Alto Cortex XSOAR Mobile
- CrowdStrike Falcon Mobile
- IBM QRadar Mobile
- Microsoft Sentinel/Defender Mobile
- SentinelOne Mobile
- Owl Cyber Defense, Waterfall Security (data diode)
- Cloudflare Tunnel, MuleSoft, Boomi (hybrid agent)

---

*Tài liệu này tổng hợp từ cuộc hội thoại tư vấn kiến trúc, kết hợp tham khảo tài liệu chính thức của Splunk. Mọi thiết kế chi tiết cho từng phase cần có HLD/LLD riêng kèm sequence diagram, threat model và technical specification.*
