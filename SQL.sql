
-- TỔNG QUAN HỆ THỐNG CƠ SỞ DỮ LIỆU: GỒM 13 BẢNG
-- 1. Quản lý nhân sự & phân quyền : 3 bảng (VaiTro, NhanVien, TaiKhoan)
-- 2. Quản lý bảo hành            : 3 bảng (ChinhSachBaoHanh, ThietBiBaoHanh, LichSuBaoHanh)
-- 3. Quản lý linh kiện           : 2 bảng (LinhKien, GiaoDichKho)
-- 4. Quản lý tiếp nhận kiểm tra  : 3 bảng (PhieuBaoTri, DeXuatLinhKien, NhatKyTrangThaiPhieu)
-- 5. Quản lý hóa đơn bảo hành    : 2 bảng (HoaDonBaoHanh, ChiTietHoaDon)

USE QuanLy_BaoHang_ThietBi;
-- 1. NHÓM QUẢN LÝ NHÂN SỰ & PHÂN QUYỀN 
CREATE TABLE VaiTro (
    MaVaiTro INT PRIMARY KEY,
    KyHieuVaiTro VARCHAR(30) NOT NULL UNIQUE,      
    TenVaiTro NVARCHAR(100) NOT NULL
);

CREATE TABLE NhanVien (
    MaNhanVien INT PRIMARY KEY,
    KyHieuNhanVien VARCHAR(20) NOT NULL UNIQUE,   
    HoTen NVARCHAR(100) NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    BoPhan NVARCHAR(100),                           
    TrangThaiLamViec NVARCHAR(50) DEFAULT N'DANG_LAM_VIEC'
        CHECK (TrangThaiLamViec IN ('DANG_LAM_VIEC', 'DUNG_LAM_VIEC'))
);

CREATE TABLE TaiKhoan (
    MaTaiKhoan INT PRIMARY KEY,
    MaNhanVien INT NOT NULL UNIQUE,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhauMaHoa VARCHAR(255) NOT NULL,
    MaVaiTro INT NOT NULL,
    BiKhoa BIT DEFAULT 0,
    FOREIGN KEY (MaNhanVien) REFERENCES NhanVien(MaNhanVien),
    FOREIGN KEY (MaVaiTro) REFERENCES VaiTro(MaVaiTro)
);

-- 2. NHÓM QUẢN LÝ BẢO HÀNH
CREATE TABLE ChinhSachBaoHanh (
    MaChinhSach INT PRIMARY KEY,
    KyHieuChinhSach VARCHAR(30) NOT NULL UNIQUE,   
    TenChinhSach NVARCHAR(150) NOT NULL,
    ThoiHanThang INT NOT NULL                     
);

CREATE TABLE ThietBiBaoHanh (
    MaThietBi INT PRIMARY KEY,
    SoSerial VARCHAR(50) NOT NULL UNIQUE,          
    TenModel NVARCHAR(150) NOT NULL,
    TenKhachHang NVARCHAR(100) NOT NULL,
    SoDienThoaiKhach VARCHAR(15) NOT NULL,
    MaChinhSach INT NOT NULL,
    NgayMua DATE NOT NULL,
    NgayHetHanBaoHanh DATE NOT NULL,
    TrangThaiBaoHanh VARCHAR(30) DEFAULT 'CON_BAO_HANH'
        CHECK (TrangThaiBaoHanh IN ('CON_BAO_HANH', 'HET_HAN', 'DUNG_BAO_HANH')),
    LyDoDungBaoHanh NVARCHAR(255) NULL,             
    FOREIGN KEY (MaChinhSach) REFERENCES ChinhSachBaoHanh(MaChinhSach)
);

CREATE TABLE LichSuBaoHanh (
    MaLichSu INT PRIMARY KEY,
    MaThietBi INT NOT NULL,
    KyHieuPhieu VARCHAR(30) NOT NULL,              
    NgaySuaChua DATE NOT NULL,
    TomTatLoi NVARCHAR(255) NOT NULL,
    DuocMienPhiBaoHanh BIT DEFAULT 1,
    FOREIGN KEY (MaThietBi) REFERENCES ThietBiBaoHanh(MaThietBi) ON DELETE CASCADE
);

-- 3. NHÓM QUẢN LÝ LINH KIỆN (NAV 3 & 2c) - [2 BẢNG]
CREATE TABLE LinhKien (
    MaLinhKien INT PRIMARY KEY,
    KyHieuLinhKien VARCHAR(30) NOT NULL UNIQUE,   
    TenLinhKien NVARCHAR(150) NOT NULL,
    DonViTinh NVARCHAR(30) DEFAULT N'Cái',
    GiaNhap DECIMAL(15, 2) NOT NULL DEFAULT 0,
    GiaBan DECIMAL(15, 2) NOT NULL DEFAULT 0,
    SoLuongTon INT NOT NULL DEFAULT 0,
    TonToiThieu INT NOT NULL DEFAULT 5
);

CREATE TABLE GiaoDichKho (
    MaGiaoDich INT PRIMARY KEY,
    MaLinhKien INT NOT NULL,
    LoaiGiaoDich VARCHAR(30) NOT NULL
        CHECK (LoaiGiaoDich IN ('NHAP_KHO', 'XUAT_SUA_CHUA', 'HOAN_TRA_KHO')),
    SoLuong INT NOT NULL,
    MaChungTuThamChieu VARCHAR(50),                
    KyHieuThuKho VARCHAR(20) NOT NULL,             
    FOREIGN KEY (MaLinhKien) REFERENCES LinhKien(MaLinhKien)
);

-- 4. NHÓM QUẢN LÝ TIẾP NHẬN KIỂM TRA 
CREATE TABLE PhieuBaoTri (
    MaPhieu INT PRIMARY KEY,
    KyHieuPhieu VARCHAR(30) NOT NULL UNIQUE,       
    SoSerial VARCHAR(50) NOT NULL,                 
    TenKhachHang NVARCHAR(100) NOT NULL,
    SoDienThoaiKhach VARCHAR(15) NOT NULL,
    KyHieuNhanVienTiepNhan VARCHAR(20) NOT NULL,   
    KyHieuKyThuatVien VARCHAR(20) NULL,            
    TinhTrangNgoaiQuan NVARCHAR(255),
    MoTaLoiBanDau NVARCHAR(MAX) NOT NULL,
    NhomLoi NVARCHAR(100) NULL,                     
    KetQuaKiemTra NVARCHAR(MAX) NULL,
    DuocBaoHanh BIT NOT NULL DEFAULT 0,    
    PhiCongSuaChua DECIMAL(15, 2) DEFAULT 0,
    TongTienLinhKien DECIMAL(15, 2) DEFAULT 0,
    TongChiPhi DECIMAL(15, 2) DEFAULT 0,
    TrangThaiPhieu VARCHAR(30) DEFAULT 'TIEP_NHAN'
        CHECK (TrangThaiPhieu IN (
            'TIEP_NHAN', 'DANG_KIEM_TRA', 'CHO_LINH_KIEN', 
            'DA_NHAN_LINH_KIEN', 'DANG_SUA_CHUA', 'HOAN_TAT_KY_THUAT', 
            'DA_BAN_GIAO', 'DA_HUY'
        )),
    NgayTiepNhan DATETIME,
    NgayBanGiao DATETIME NULL
);

CREATE TABLE DeXuatLinhKien (
    MaDeXuat INT PRIMARY KEY,
    MaPhieu INT NOT NULL,
    KyHieuLinhKien VARCHAR(30) NOT NULL,           
    TenLinhKien NVARCHAR(150) NOT NULL,
    SoLuong INT NOT NULL DEFAULT 1,
    DonGia DECIMAL(15, 2) NOT NULL DEFAULT 0,
    TrangThaiDeXuat VARCHAR(30) DEFAULT 'CHO_DUYET'
        CHECK (TrangThaiDeXuat IN ('CHO_DUYET', 'DA_CHUYEN_GIAO', 'TU_CHOI')),
    KyHieuKyThuatVien VARCHAR(20) NOT NULL,
    KyHieuThuKho VARCHAR(20) NULL,
    FOREIGN KEY (MaPhieu) REFERENCES PhieuBaoTri(MaPhieu) ON DELETE CASCADE
);

CREATE TABLE NhatKyTrangThaiPhieu (
    MaNhatKy INT PRIMARY KEY,
    MaPhieu INT NOT NULL,
    TrangThaiCu VARCHAR(30),
    TrangThaiMoi VARCHAR(30) NOT NULL,
    GhiChu NVARCHAR(MAX),
    KyHieuNhanVienCapNhat VARCHAR(20) NOT NULL,
    ThoiGianCapNhat DATETIME,
    FOREIGN KEY (MaPhieu) REFERENCES PhieuBaoTri(MaPhieu) ON DELETE CASCADE
);

-- 5. NHÓM QUẢN LÝ HÓA ĐƠN BẢO HÀNH 
CREATE TABLE HoaDonBaoHanh (
    MaHoaDon INT PRIMARY KEY,
    KyHieuHoaDon VARCHAR(30) NOT NULL UNIQUE,      
    KyHieuPhieu VARCHAR(30) NOT NULL UNIQUE,       
    SoSerial VARCHAR(50) NOT NULL,
    TenKhachHang NVARCHAR(100) NOT NULL,
    SoDienThoaiKhach VARCHAR(15) NOT NULL,
    DuocMienPhiBaoHanh BIT NOT NULL,
    TienLinhKien DECIMAL(15, 2) NOT NULL DEFAULT 0,
    TienCongSuaChua DECIMAL(15, 2) NOT NULL DEFAULT 0,
    TienGiamTru DECIMAL(15, 2) NOT NULL DEFAULT 0, 
    ThanhTien DECIMAL(15, 2) NOT NULL DEFAULT 0,
    HinhThucThanhToan VARCHAR(30) DEFAULT 'MIEN_PHI_BAO_HANH'
        CHECK (HinhThucThanhToan IN ('MIEN_PHI_BAO_HANH', 'TIEN_MAT', 'CHUYEN_KHOAN')),
    TrangThaiHoaDon VARCHAR(30) DEFAULT 'DA_CHOT'
        CHECK (TrangThaiHoaDon IN ('BAN_NHAP', 'DA_CHOT')),
    GhiChu NVARCHAR(MAX),                                   
    KyHieuNhanVienLap VARCHAR(20) NOT NULL,
    NgayLapHoaDon DATETIME
);

CREATE TABLE ChiTietHoaDon (
    MaChiTiet INT PRIMARY KEY,
    MaHoaDon INT NOT NULL,
    TenHangMuc NVARCHAR(150) NOT NULL,              
    SoLuong INT NOT NULL DEFAULT 1,
    DonGia DECIMAL(15, 2) NOT NULL DEFAULT 0,
    TongTien DECIMAL(15, 2) NOT NULL DEFAULT 0,
    FOREIGN KEY (MaHoaDon) REFERENCES HoaDonBaoHanh(MaHoaDon) ON DELETE CASCADE
);






-- DỮ LIỆU THỬ NGHIỆM 

-- 1. Bảng VaiTro 
INSERT INTO VaiTro (MaVaiTro, KyHieuVaiTro, TenVaiTro) VALUES
(1, 'ADMIN', N'Quản lý trung tâm'),
(2, 'TIEP_NHAN', N'Nhân viên tiếp nhận'),
(3, 'KY_THUAT', N'Kỹ thuật viên'),
(4, 'THU_KHO', N'Thủ kho linh kiện'),
(5, 'KE_TOAN', N'Kế toán bảo hành');

-- 2. Bảng NhanVien 
INSERT INTO NhanVien (MaNhanVien, KyHieuNhanVien, HoTen, SoDienThoai, Email, BoPhan, TrangThaiLamViec) VALUES
(1, 'NV001', N'Nguyễn Văn Hùng', '0901112233', 'hung.nv@trungtambaohanh.vn', N'Ban Quản Lý', N'DANG_LAM_VIEC'),
(2, 'NV002', N'Trần Thị Mai', '0902223344', 'mai.tt@trungtambaohanh.vn', N'Tiếp Nhận & CSKH', N'DANG_LAM_VIEC'),
(3, 'NV003', N'Lê Hoàng Nam', '0903334455', 'nam.lh@trungtambaohanh.vn', N'Kỹ Thuật Sửa Chữa', N'DANG_LAM_VIEC'),
(4, 'NV004', N'Phạm Minh Tuấn', '0904445566', 'tuan.pm@trungtambaohanh.vn', N'Kho Linh Kiện', N'DANG_LAM_VIEC'),
(5, 'NV005', N'Đỗ Thanh Hải', '0905556677', 'hai.dt@trungtambaohanh.vn', N'Kỹ Thuật Sửa Chữa', N'DUNG_LAM_VIEC');

-- 3. Bảng TaiKhoan 
INSERT INTO TaiKhoan (MaTaiKhoan, MaNhanVien, TenDangNhap, MatKhauMaHoa, MaVaiTro, BiKhoa) VALUES
(1, 1, 'admin_hung', '$2a$10$HashPasswordAdmin001', 1, 0),
(2, 2, 'tiepnhan_mai', '$2a$10$HashPasswordTiepNhan002', 2, 0),
(3, 3, 'kythuat_nam', '$2a$10$HashPasswordKyThuat003', 3, 0),
(4, 4, 'thukho_tuan', '$2a$10$HashPasswordThuKho004', 4, 0),
(5, 5, 'kythuat_hai', '$2a$10$HashPasswordKyThuat005', 3, 1);

-- 4. Bảng ChinhSachBaoHanh 
INSERT INTO ChinhSachBaoHanh (MaChinhSach, KyHieuChinhSach, TenChinhSach, ThoiHanThang) VALUES
(1, 'BH-06T', N'Bảo hành linh kiện thay thế 6 tháng', 6),
(2, 'BH-12T', N'Bảo hành tiêu chuẩn 12 tháng', 12),
(3, 'BH-24T', N'Bảo hành mở rộng 24 tháng', 24),
(4, 'BH-36T', N'Bảo hành thiết bị công nghiệp 36 tháng', 36),
(5, 'BH-VIP', N'Bảo hành vàng 1 đổi 1 trong 12 tháng', 12);

-- 5. Bảng ThietBiBaoHanh 
INSERT INTO ThietBiBaoHanh (MaThietBi, SoSerial, TenModel, TenKhachHang, SoDienThoaiKhach, MaChinhSach, NgayMua, NgayHetHanBaoHanh, TrangThaiBaoHanh, LyDoDungBaoHanh) VALUES
(1, 'SN-LAP-2026001', N'Laptop ProBook X15', N'Vũ Minh Quân', '0911111111', 2, '2026-03-10', '2027-03-10', 'CON_BAO_HANH', NULL),
(2, 'SN-PC-2024002', N'Máy trạm Workstation Z4', N'Hoàng Lan Anh', '0922222222', 2, '2024-05-15', '2025-05-15', 'HET_HAN', NULL),
(3, 'SN-MON-2026003', N'Màn hình UltraView 27 inch', N'Bùi Đức Thắng', '0933333333', 3, '2026-01-20', '2028-01-20', 'CON_BAO_HANH', NULL),
(4, 'SN-SRV-2025004', N'Máy chủ Rack Server R2', N'Công ty TNHH Sao Mai', '0944444444', 4, '2025-08-01', '2028-08-01', 'DUNG_BAO_HANH', N'Thiết bị bị vào nước và rách tem niêm phong bo mạch'),
(5, 'SN-PRN-2026005', N'Máy in LaserJet Pro M404', N'Ngô Thị Hương', '0955555555', 5, '2026-06-12', '2027-06-12', 'CON_BAO_HANH', NULL);

-- 6. Bảng LichSuBaoHanh 
INSERT INTO LichSuBaoHanh (MaLichSu, MaThietBi, KyHieuPhieu, NgaySuaChua, TomTatLoi, DuocMienPhiBaoHanh) VALUES
(1, 1, 'PBH-20261101-001', '2026-11-01', N'Lỗi pin không sạc được, thay pin mới chính hãng', 1),
(2, 2, 'PBH-20261110-002', '2026-11-10', N'Hỏng nguồn PSU hết hạn bảo hành, thay bộ nguồn mới', 0),
(3, 3, 'PBH-20261115-003', '2026-11-15', N'Sọc dọc màn hình do lỗi tấm nền nhà sản xuất', 1),
(4, 4, 'PBH-20261120-004', '2026-11-20', N'Chập cháy mainboard do chất lỏng đổ vào', 0),
(5, 5, 'PBH-20261128-005', '2026-11-28', N'Kẹt giấy cụm sấy, vệ sinh và cân chỉnh trục cuốn', 1);

-- 7. Bảng LinhKien 
INSERT INTO LinhKien (MaLinhKien, KyHieuLinhKien, TenLinhKien, DonViTinh, GiaNhap, GiaBan, SoLuongTon, TonToiThieu) VALUES
(1, 'LK-PIN-01', N'Pin Laptop 6-Cell 65Wh', N'Viên', 800000, 1200000, 15, 5),
(2, 'LK-PSU-02', N'Bộ nguồn Workstation 750W', N'Cái', 1500000, 2200000, 8, 3),
(3, 'LK-LCD-03', N'Tấm nền màn hình IPS 27 inch 2K', N'Tấm', 2800000, 3900000, 4, 5),
(4, 'LK-MAIN-04', N'Bo mạch chủ Server Dual Socket', N'Cái', 6500000, 8500000, 3, 2),
(5, 'LK-FUS-05', N'Cụm sấy máy in LaserJet M404', N'Cụm', 950000, 1450000, 10, 4);

-- 8. Bảng GiaoDichKho 
INSERT INTO GiaoDichKho (MaGiaoDich, MaLinhKien, LoaiGiaoDich, SoLuong, MaChungTuThamChieu, KyHieuThuKho) VALUES
(1, 1, 'NHAP_KHO', 20, 'PNK-20261001', 'NV004'),
(2, 1, 'XUAT_SUA_CHUA', 1, 'PBH-20261101-001', 'NV004'),
(3, 2, 'XUAT_SUA_CHUA', 1, 'PBH-20261110-002', 'NV004'),
(4, 3, 'XUAT_SUA_CHUA', 1, 'PBH-20261115-003', 'NV004'),
(5, 4, 'XUAT_SUA_CHUA', 1, 'PBH-20261120-004', 'NV004');

-- 9. Bảng PhieuBaoTri 
INSERT INTO PhieuBaoTri (MaPhieu, KyHieuPhieu, SoSerial, TenKhachHang, SoDienThoaiKhach, KyHieuNhanVienTiepNhan, KyHieuKyThuatVien, TinhTrangNgoaiQuan, MoTaLoiBanDau, NhomLoi, KetQuaKiemTra, DuocBaoHanh, PhiCongSuaChua, TongTienLinhKien, TongChiPhi, TrangThaiPhieu, NgayTiepNhan, NgayBanGiao) VALUES
(1, 'PBH-20261101-001', 'SN-LAP-2026001', N'Vũ Minh Quân', '0911111111', 'NV002', 'NV003', N'Vỏ đẹp, kèm sạc zin', N'Máy cắm sạc không vào pin', N'Lỗi Pin / Nguồn', N'Chết cell pin, đủ điều kiện bảo hành miễn phí', 1, 0, 0, 0, 'DA_BAN_GIAO', '2026-11-01 08:30:00', '2026-11-01 16:00:00'),
(2, 'PBH-20261110-002', 'SN-PC-2024002', N'Hoàng Lan Anh', '0922222222', 'NV002', 'NV003', N'Thùng máy hơi bụi, không móp méo', N'Bật nguồn không lên đèn tín hiệu', N'Lỗi Pin / Nguồn', N'Cháy tụ nguồn PSU, máy hết hạn bảo hành', 0, 300000, 2200000, 2500000, 'DA_BAN_GIAO', '2026-11-10 09:15:00', '2026-11-11 14:30:00'),
(3, 'PBH-20261115-003', 'SN-MON-2026003', N'Bùi Đức Thắng', '0933333333', 'NV002', 'NV003', N'Nguyên vẹn, còn tem bảo hành', N'Màn hình xuất hiện sọc xanh bên phải', N'Lỗi Màn Hình', N'Lỗi cáp panel bên trong tấm nền, bảo hành miễn phí', 1, 0, 0, 0, 'DA_BAN_GIAO', '2026-11-15 10:00:00', '2026-11-16 11:20:00'),
(4, 'PBH-20261120-004', 'SN-SRV-2025004', N'Công ty TNHH Sao Mai', '0944444444', 'NV002', 'NV003', N'Có vết nước khô trên nắp, rách tem', N'Server tự tắt đột ngột và có mùi khét', N'Lỗi Bo Mạch', N'Chập mạch mainboard do vào nước, từ chối bảo hành', 0, 500000, 8500000, 9000000, 'DA_BAN_GIAO', '2026-11-20 13:45:00', '2026-11-22 17:00:00'),
(5, 'PBH-20261203-005', 'SN-PRN-2026005', N'Ngô Thị Hương', '0955555555', 'NV002', 'NV003', N'Ngoại hình mới 98%', N'In bị kẹt giấy liên tục ở khay ra', N'Lỗi Cơ Khí / Sấy', N'Đang kiểm tra cụm sấy và rơ-le tách giấy', 1, 0, 0, 0, 'DANG_SUA_CHUA', '2026-12-03 08:15:00', NULL);

-- 10. Bảng DeXuatLinhKien 
INSERT INTO DeXuatLinhKien (MaDeXuat, MaPhieu, KyHieuLinhKien, TenLinhKien, SoLuong, DonGia, TrangThaiDeXuat, KyHieuKyThuatVien, KyHieuThuKho) VALUES
(1, 1, 'LK-PIN-01', N'Pin Laptop 6-Cell 65Wh', 1, 0, 'DA_CHUYEN_GIAO', 'NV003', 'NV004'),
(2, 2, 'LK-PSU-02', N'Bộ nguồn Workstation 750W', 1, 2200000, 'DA_CHUYEN_GIAO', 'NV003', 'NV004'),
(3, 3, 'LK-LCD-03', N'Tấm nền màn hình IPS 27 inch 2K', 1, 0, 'DA_CHUYEN_GIAO', 'NV003', 'NV004'),
(4, 4, 'LK-MAIN-04', N'Bo mạch chủ Server Dual Socket', 1, 8500000, 'DA_CHUYEN_GIAO', 'NV003', 'NV004'),
(5, 5, 'LK-FUS-05', N'Cụm sấy máy in LaserJet M404', 1, 0, 'CHO_DUYET', 'NV003', NULL);

-- 11. Bảng NhatKyTrangThaiPhieu 
INSERT INTO NhatKyTrangThaiPhieu (MaNhatKy, MaPhieu, TrangThaiCu, TrangThaiMoi, GhiChu, KyHieuNhanVienCapNhat, ThoiGianCapNhat) VALUES
(1, 1, 'TIEP_NHAN', 'DA_BAN_GIAO', N'Đã thay pin mới và bàn giao khách hàng', 'NV002', '2026-11-01 16:00:00'),
(2, 2, 'DANG_KIEM_TRA', 'CHO_LINH_KIEN', N'Khách đồng ý báo giá thay nguồn 2.500.000đ', 'NV003', '2026-11-10 10:30:00'),
(3, 2, 'HOAN_TAT_KY_THUAT', 'DA_BAN_GIAO', N'Đã thu tiền mặt và bàn giao máy trạm', 'NV002', '2026-11-11 14:30:00'),
(4, 4, 'CHO_LINH_KIEN', 'DA_NHAN_LINH_KIEN', N'Thủ kho đã xuất mainboard server cho KTV', 'NV004', '2026-11-21 09:00:00'),
(5, 5, 'TIEP_NHAN', 'DANG_SUA_CHUA', N'KTV đang tháo kiểm tra cụm sấy máy in', 'NV003', '2026-12-03 08:45:00');

-- 12. Bảng HoaDonBaoHanh 
INSERT INTO HoaDonBaoHanh (MaHoaDon, KyHieuHoaDon, KyHieuPhieu, SoSerial, TenKhachHang, SoDienThoaiKhach, DuocMienPhiBaoHanh, TienLinhKien, TienCongSuaChua, TienGiamTru, ThanhTien, HinhThucThanhToan, TrangThaiHoaDon, GhiChu, KyHieuNhanVienLap, NgayLapHoaDon) VALUES
(1, 'HD-20261101-001', 'PBH-20261101-001', 'SN-LAP-2026001', N'Vũ Minh Quân', '0911111111', 1, 0, 0, 0, 0, 'MIEN_PHI_BAO_HANH', 'DA_CHOT', N'Bảo hành chính hãng miễn phí 100%', 'NV002', '2026-11-01 15:55:00'),
(2, 'HD-20261111-002', 'PBH-20261110-002', 'SN-PC-2024002', N'Hoàng Lan Anh', '0922222222', 0, 2200000, 300000, 100000, 2400000, 'TIEN_MAT', 'DA_CHOT', N'Giảm trừ 100.000đ khách hàng thân thiết', 'NV002', '2026-11-11 14:25:00'),
(3, 'HD-20261116-003', 'PBH-20261115-003', 'SN-MON-2026003', N'Bùi Đức Thắng', '0933333333', 1, 0, 0, 0, 0, 'MIEN_PHI_BAO_HANH', 'DA_CHOT', N'Thay tấm nền màn hình diện bảo hành', 'NV002', '2026-11-16 11:15:00'),
(4, 'HD-20261122-004', 'PBH-20261120-004', 'SN-SRV-2025004', N'Công ty TNHH Sao Mai', '0944444444', 0, 8500000, 500000, 0, 9000000, 'CHUYEN_KHOAN', 'DA_CHOT', N'Xuất hóa đơn VAT công ty Sao Mai', 'NV002', '2026-11-22 16:50:00'),
(5, 'HD-20261203-005', 'PBH-20261203-005', 'SN-PRN-2026005', N'Ngô Thị Hương', '0955555555', 1, 0, 0, 0, 0, 'MIEN_PHI_BAO_HANH', 'BAN_NHAP', N'Bản nháp chờ KTV hoàn tất sửa chữa', 'NV002', '2026-12-03 09:00:00');

-- 13. Bảng ChiTietHoaDon
INSERT INTO ChiTietHoaDon (MaChiTiet, MaHoaDon, TenHangMuc, SoLuong, DonGia, TongTien) VALUES
(1, 1, N'Thay Pin Laptop 6-Cell 65Wh (Bảo hành)', 1, 0, 0),
(2, 2, N'Bộ nguồn Workstation 750W', 1, 2200000, 2200000),
(3, 2, N'Công kiểm tra và thay thế nguồn Workstation', 1, 300000, 300000),
(4, 4, N'Bo mạch chủ Server Dual Socket', 1, 8500000, 8500000),
(5, 4, N'Công lắp đặt và cấu hình lại hệ thống Server', 1, 500000, 500000);



SELECT * FROM VaiTro;
SELECT * FROM NhanVien;
SELECT * FROM TaiKhoan;
SELECT * FROM ChinhSachBaoHanh;
SELECT * FROM ThietBiBaoHanh;
SELECT * FROM LichSuBaoHanh;
SELECT * FROM LinhKien;
SELECT * FROM GiaoDichKho;
SELECT * FROM PhieuBaoTri;
SELECT * FROM DeXuatLinhKien;
SELECT * FROM NhatKyTrangThaiPhieu;
SELECT * FROM HoaDonBaoHanh;
SELECT * FROM ChiTietHoaDon;