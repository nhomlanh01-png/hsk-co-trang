# HSK Cổ Trang — bản khởi tạo

## Đã có trong bản khởi tạo
- Giao diện cổ trang đỏ son / vàng kim, responsive cho điện thoại.
- Đăng ký / đăng nhập thí sinh qua Supabase Auth.
- Khu vực đăng nhập Admin (phân quyền bằng `profiles.role` trong database).
- Bài thi mẫu 15 câu đọc hiểu + điền từ, đồng hồ 30 phút.
- Chấm điểm và giải thích từng câu sau khi nộp.
- Lưu bài nộp và từng đáp án lên database dùng chung.
- Trang Admin xem danh sách lượt thi đã nộp.
- Kho 400 mục từ vựng khởi tạo (300 mục nhóm HSK 1 và 100 mục mở rộng), có ô tìm kiếm. Danh sách vẫn cần đối chiếu cuối cùng với bảng từ vựng chính thức trước khi dùng làm tài liệu thi chính thức.

## Cần hoàn thiện trước khi mở thi thật
Đây là source code khởi tạo, chưa phải website đã được deploy công khai. Cần kết nối Supabase và Vercel bằng tài khoản của chủ website.

### 1. Tạo Supabase
1. Tạo project tại https://supabase.com.
2. Vào SQL Editor, chạy toàn bộ `supabase/schema.sql`.
3. Vào Project Settings → API, lấy Project URL và anon/public key.
4. Sao chép `.env.example` thành `.env.local`, điền:
   - `VITE_SUPABASE_URL`
   - `VITE_SUPABASE_ANON_KEY`

### 2. Tạo tài khoản Admin
1. Trong Supabase → Authentication → Users, tạo user Admin bằng email riêng của bạn.
2. Đặt mật khẩu ban đầu theo yêu cầu `110404` nếu bạn vẫn muốn giữ mật khẩu này.
3. Sao chép UUID của user vừa tạo.
4. Chạy SQL sau, thay email:
   `UPDATE public.profiles SET role='admin' WHERE id=(SELECT id FROM auth.users WHERE email='admin@hskcotrang.vn');`
5. Nên bật xác thực email, giới hạn quyền truy cập tài khoản Admin và đổi mật khẩu nếu mật khẩu này đã được chia sẻ công khai. Không dùng mật khẩu Admin chung với tài khoản cá nhân.

### 3. Chạy thử
```bash
npm install
npm run dev
```

### 4. Deploy Vercel
1. Đưa thư mục này lên GitHub.
2. Import repository vào https://vercel.com.
3. Chọn framework Vite.
4. Thêm hai biến môi trường Supabase như trên.
5. Deploy.

## Ghi chú quan trọng về nội dung HSK
- HSK 3.0 cấp 1 trong đề cương tháng 11/2025 có 300 mục từ vựng chính thức. Website cần phân nhãn 300 từ chính thức và 100 từ mở rộng; không gọi cả 400 là danh sách chính thức.
- Bộ câu hỏi trong bản khởi tạo là câu hỏi minh họa do dự án biên soạn, chưa phải đề thi chính thức hoặc đề đã được chuyên gia thẩm định.
- Phần điền từ/viết trong bản khởi tạo là bài luyện bổ trợ. Cần đối chiếu cấu trúc đề thi chính thức mới nhất trước khi quảng bá là mô phỏng kỳ thi thật.
- Kho từ vựng có 400 mục trong dữ liệu khởi tạo. Một số mục cần rà soát cách phân nhóm/đối chiếu với danh mục HSK 3.0 gốc trước khi công bố là danh sách chính thức.

## Bảo mật
- Không đặt `service_role` key trong frontend.
- RLS được bật trên các bảng hồ sơ, lượt thi và câu trả lời.
- Admin được phân quyền qua cột `role` do chủ project cập nhật trong database, không thể tự nâng quyền từ giao diện thí sinh.
- Mật khẩu `110404` không được hard-code vào JavaScript. Tạo Admin qua Supabase Auth.
