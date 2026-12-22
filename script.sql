USE master;
GO

-- Tao login admin neu chua co; neu da co thi cap nhat mat khau
IF NOT EXISTS (
    SELECT 1
    FROM sys.server_principals
    WHERE name = N'admin'
)
BEGIN
    CREATE LOGIN [admin]
    WITH PASSWORD = '123456',
         CHECK_POLICY = OFF,
         CHECK_EXPIRATION = OFF;
END
ELSE
BEGIN
    ALTER LOGIN [admin] WITH PASSWORD = '123456',
                     CHECK_POLICY = OFF,
                     CHECK_EXPIRATION = OFF;
    ALTER LOGIN [admin] ENABLE;
END;
GO

-- Cap quyen quan tri may chu tuong duong sa
IF NOT EXISTS (
    SELECT 1
    FROM sys.server_role_members rm
    JOIN sys.server_principals r
        ON rm.role_principal_id = r.principal_id
    JOIN sys.server_principals m
        ON rm.member_principal_id = m.principal_id
    WHERE r.name = N'sysadmin'
      AND m.name = N'admin'
)
BEGIN
    ALTER SERVER ROLE [sysadmin] ADD MEMBER [admin];
END;
GO

-- Tao database neu chua ton tai
IF DB_ID(N'QuanLyThuvien') IS NULL
BEGIN
    CREATE DATABASE [QuanLyThuvien];
END;
GO

USE [QuanLyThuvien];
GO

-- Tao user trong database va anh xa voi login admin
IF NOT EXISTS (
    SELECT 1
    FROM sys.database_principals
    WHERE name = N'admin'
)
BEGIN
    CREATE USER [admin] FOR LOGIN [admin]
    WITH DEFAULT_SCHEMA = dbo;
END;
GO

-- Gan quyen chu so huu database
IF NOT EXISTS (
    SELECT 1
    FROM sys.database_role_members rm
    JOIN sys.database_principals r
        ON rm.role_principal_id = r.principal_id
    JOIN sys.database_principals u
        ON rm.member_principal_id = u.principal_id
    WHERE r.name = N'db_owner'
      AND u.name = N'admin'
)
BEGIN
    ALTER ROLE [db_owner] ADD MEMBER [admin];
END;
GO

-- Tao 5 bang dung theo so do
IF OBJECT_ID(N'dbo.TheLoai', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[TheLoai] (
        [MaTheLoai] INT IDENTITY(1,1) NOT NULL,
        [TenTheLoai] NVARCHAR(100) NOT NULL,
        CONSTRAINT [PK_TheLoai] PRIMARY KEY ([MaTheLoai])
    );
END;
GO

IF OBJECT_ID(N'dbo.DocGia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[DocGia] (
        [MaDocGia] INT IDENTITY(1,1) NOT NULL,
        [HoTen] NVARCHAR(100) NOT NULL,
        [NgaySinh] DATE NULL,
        [SoDienThoai] VARCHAR(15) NULL,
        [Email] VARCHAR(100) NULL,
        CONSTRAINT [PK_DocGia] PRIMARY KEY ([MaDocGia])
    );
END;
GO

IF OBJECT_ID(N'dbo.Sach', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[Sach] (
        [MaSach] INT IDENTITY(1,1) NOT NULL,
        [TenSach] NVARCHAR(200) NOT NULL,
        [TacGia] NVARCHAR(100) NULL,
        [NhaXuatBản] NVARCHAR(100) NULL,
        [NamXuatBản] INT NULL,
        [SoLuong] INT NULL,
        [MaTheLoai] INT NULL,
        CONSTRAINT [PK_Sach] PRIMARY KEY ([MaSach])
    );
END;
GO

IF OBJECT_ID(N'dbo.PhieuMuon', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[PhieuMuon] (
        [MaPhieuMuon] INT IDENTITY(1,1) NOT NULL,
        [MaDocGia] INT NULL,
        [NgayMuon] DATE NULL,
        [NgayHenTra] DATE NULL,
        [TrangThai] NVARCHAR(50) NULL,
        CONSTRAINT [PK_PhieuMuon] PRIMARY KEY ([MaPhieuMuon])
    );
END;
GO

IF OBJECT_ID(N'dbo.ChiTietPhieuMuon', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[ChiTietPhieuMuon] (
        [MaPhieuMuon] INT NOT NULL,
        [MaSach] INT NOT NULL,
        [SoLuongMuon] INT NULL,
        [TinhTrangSachKhiTra] NVARCHAR(100) NULL,
        CONSTRAINT [PK_ChiTietPhieuMuon] PRIMARY KEY ([MaPhieuMuon], [MaSach])
    );
END;
GO

-- Tao khoa ngoai (FK) neu chua co
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Sach_TheLoai')
BEGIN
    ALTER TABLE dbo.[Sach] WITH CHECK
    ADD CONSTRAINT [FK_Sach_TheLoai] FOREIGN KEY ([MaTheLoai])
    REFERENCES dbo.[TheLoai] ([MaTheLoai]);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_PhieuMuon_DocGia')
BEGIN
    ALTER TABLE dbo.[PhieuMuon] WITH CHECK
    ADD CONSTRAINT [FK_PhieuMuon_DocGia] FOREIGN KEY ([MaDocGia])
    REFERENCES dbo.[DocGia] ([MaDocGia]);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ChiTietPhieuMuon_PhieuMuon')
BEGIN
    ALTER TABLE dbo.[ChiTietPhieuMuon] WITH CHECK
    ADD CONSTRAINT [FK_ChiTietPhieuMuon_PhieuMuon] FOREIGN KEY ([MaPhieuMuon])
    REFERENCES dbo.[PhieuMuon] ([MaPhieuMuon]);
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ChiTietPhieuMuon_Sach')
BEGIN
    ALTER TABLE dbo.[ChiTietPhieuMuon] WITH CHECK
    ADD CONSTRAINT [FK_ChiTietPhieuMuon_Sach] FOREIGN KEY ([MaSach])
    REFERENCES dbo.[Sach] ([MaSach]);
END;
GO

-- Du lieu mau cho bang TheLoai (khong trung lap khi chay lai)
DECLARE @TheLoaiMau TABLE (TenTheLoai NVARCHAR(100));
INSERT INTO @TheLoaiMau (TenTheLoai) VALUES
    (N'Công nghệ thông tin'),
    (N'Văn học'),
    (N'Kinh tế - Quản lý'),
    (N'Khoa học tự nhiên'),
    (N'Lịch sử - Địa lý'),
    (N'Ngoại ngữ'),
    (N'Kỹ năng sống'),
    (N'Thiếu nhi');

INSERT INTO dbo.[TheLoai] ([TenTheLoai])
SELECT m.TenTheLoai
FROM @TheLoaiMau m
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.[TheLoai] t
    WHERE t.[TenTheLoai] = m.TenTheLoai
);
GO
