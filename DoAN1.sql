-- 1. Bảng Nhóm sản phẩm (Phân loại: Vợt, Giày, Áo, Phụ kiện...) 
CREATE TABLE NhomSanPham (
    MaNhomSP VARCHAR(20) PRIMARY KEY,
    TenNhomSP NVARCHAR(100) NOT NULL
);

-- 2. Bảng Nhà cung cấp 
CREATE TABLE NhaCungCap (
    MaNCC VARCHAR(20) PRIMARY KEY,
    TenNCC NVARCHAR(200) NOT NULL,
    SDT VARCHAR(15),
    DiaChi NVARCHAR(200),
    
);

-- 3. Bảng Sản phẩm 
CREATE TABLE SanPham (
    MaSP VARCHAR(20) PRIMARY KEY,
    TenSP NVARCHAR(200) NOT NULL,
    MaNhomSP VARCHAR(20) FOREIGN KEY REFERENCES NhomSanPham(MaNhomSP),
    MaNCC VARCHAR(20) FOREIGN KEY REFERENCES NhaCungCap(MaNCC),
    GiaBan DECIMAL(18, 2),
    SoLuong INT DEFAULT 0,
    TrangThai NVARCHAR(50) 
        DEFAULT N'Còn hàng'
        CHECK (TrangThai IN (N'Còn hàng', N'Hết hàng')) 
);

-- 4. Bảng Nhân viên (Dùng để đăng nhập và quản lý hóa đơn)
CREATE TABLE NhanVien (
    MaNV VARCHAR(20) PRIMARY KEY,
    TenNV NVARCHAR(100) NOT NULL,
    GioiTinh NVARCHAR(10),
    SDT VARCHAR(15),
    Email VARCHAR(100),
    TenTK VARCHAR(50) UNIQUE NOT NULL,
    MK VARCHAR(50) NOT NULL,
    ChucVu NVARCHAR(50) -- Admin hoặc Nhân viên 
);

-- 5. Bảng Khách hàng 
CREATE TABLE KhachHang (
    MaKH VARCHAR(20) PRIMARY KEY,
    TenKH NVARCHAR(100) NOT NULL,
    SDT VARCHAR(15) UNIQUE,
    DiaChi NVARCHAR(200)
);

-- 6. Bảng Hóa đơn bán hàng
CREATE TABLE HoaDonBan (
    MaHDB INT IDENTITY(1,1) PRIMARY KEY,
    NgayBan DATETIME DEFAULT GETDATE(),
    MaNV VARCHAR(20) FOREIGN KEY REFERENCES NhanVien(MaNV),
    MaKH VARCHAR(20) FOREIGN KEY REFERENCES KhachHang(MaKH),
    TongTien DECIMAL(18, 2) DEFAULT 0
);
ALTER TABLE HoaDonBan
ADD MaSP VARCHAR(20);

ALTER TABLE HoaDonBan
ADD SoLuong INT DEFAULT 1;
ALTER TABLE HoaDonBan
ADD DonGia DECIMAL(18,2);
ALTER TABLE HoaDonBan
ADD TongTien AS (SoLuong * DonGia);

-- 7. Chi tiết hóa đơn bán 
CREATE TABLE ChiTietHDB (
    MaHDB INT FOREIGN KEY REFERENCES HoaDonBan(MaHDB),
    MaSP VARCHAR(20) FOREIGN KEY REFERENCES SanPham(MaSP),
    SoLuong INT NOT NULL,
    DonGia DECIMAL(18, 2),
    ThanhTien AS (SoLuong * DonGia), -- Trường tự động tính
    PRIMARY KEY (MaHDB, MaSP)
);

-- 8. Bảng Hóa đơn nhập hàng
CREATE TABLE HoaDonNhap (
    MaHDN INT IDENTITY(1,1) PRIMARY KEY,
    NgayNhap DATETIME DEFAULT GETDATE(),
    MaNV VARCHAR(20) FOREIGN KEY REFERENCES NhanVien(MaNV),
    MaNCC VARCHAR(20) FOREIGN KEY REFERENCES NhaCungCap(MaNCC),
    TongTienNhap DECIMAL(18, 2) DEFAULT 0
);

-- 9. Chi tiết hóa đơn nhập 
CREATE TABLE ChiTietHDN (
    MaHDN INT FOREIGN KEY REFERENCES HoaDonNhap(MaHDN),
    MaSP VARCHAR(20) FOREIGN KEY REFERENCES SanPham(MaSP),
    SoLuong INT NOT NULL,
    DonGiaNhap DECIMAL(18, 2),
    ThanhTien AS (SoLuong * DonGiaNhap),
    PRIMARY KEY (MaHDN, MaSP)
);
EXEC sp_rename 'SanPham.SoLuong', 'SoLuongTon', 'COLUMN';

select * from NhanVien
SELECT * FROM ChiTietHDB