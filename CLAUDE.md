Tôi đang làm app SOC bằng Flutter (navy dark-first + glassmorphism).
Đính kèm file glassmorphism.md , tong_hop_kien_truc_mobile_app_enterprise.md , v2platform_design.md là spec chính thức — coi đây là nguồn
chân lý duy nhất. Nếu code hiện tại mâu thuẫn với spec, hãy theo spec
và nói cho tôi biết chỗ mâu thuẫn.

Phạm vi: Được phép sửa đổi tất cả các file -> khi sửa hỏi lại tôi 

Việc cần làm:
1. Áp đúng hệ màu trong AppColors — KHÔNG tự chế mã hex mới.
2. Sửa các nút theo đúng phân cấp trong spec:
   - primary & danger phải ĐẶC, tương phản cao (không phải glass mờ);
   - phụ trợ/toolbar/icon mới dùng glass.
3. Màu severity (Critical/High/Medium/Low) phải nổi rõ trên nền,
   glass không được làm nhạt chúng.
4. Vùng chạm nút tối thiểu 44px; đủ các trạng thái default/pressed/disabled/loading.

Sau khi sửa: liệt kê ngắn gọn những gì đã đổi và đối chiếu với checklist
cuối file spec. Chỗ nào bạn phải tự quyết (spec không nói rõ) thì nêu ra.