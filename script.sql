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

Biểu tượng JAVA
QuanLySach-v2

package Main;

import javax.swing.*;
import javax.swing.border.TitledBorder;
import javax.swing.table.DefaultTableModel;
import java.awt.*;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.sql.*;

public class QuanLySach extends JFrame {
    private static final long serialVersionUID = 1L;
    private JTextField txtMaSach, txtTenSach, txtTacGia, txtNXB, txtNamXB, txtSoLuong;
    private JComboBox<TheLoaiItem> cboTheLoai;
    private JTable table;
    private DefaultTableModel model;

    // Kết nối CSDL
    // Thay đổi 'DESKTOP-ASI6E70\SQLEXPRESS:1433' thành tên Server/Instance trên máy thầy cô để có thể kết nối
    String url = "jdbc:sqlserver://DESKTOP-ASI6E70\\SQLEXPRESS:1433;databaseName=QuanLyThuvien;encrypt=true;trustServerCertificate=true;";
    String user = "admin";
    String pass = "123456";

    private static class TheLoaiItem {
        private final int maTheLoai;
        private final String tenTheLoai;

        public TheLoaiItem(int maTheLoai, String tenTheLoai) {
            this.maTheLoai = maTheLoai;
            this.tenTheLoai = tenTheLoai;
        }

        public int getMaTheLoai() {
            return maTheLoai;
        }

        @Override
        public String toString() {
            return tenTheLoai;
        }
    }

    public QuanLySach() {
        setTitle("Phần Mềm Quản Lý Thư Viện - Quản Lý Sách");
        setSize(1020, 660);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);
        setLayout(new BorderLayout(10, 10));

        // Tiêu đề
        JPanel panelTop = new JPanel(new FlowLayout(FlowLayout.LEFT));
        panelTop.setBackground(new Color(230, 235, 245));
        JLabel lblTitle = new JLabel("📚 Danh Sách Sách Trong Thư Viện");
        lblTitle.setFont(new Font("Arial", Font.BOLD, 20));
        lblTitle.setForeground(new Color(0, 100, 0));
        panelTop.add(lblTitle);
        add(panelTop, BorderLayout.NORTH);

        // Bảng ở giữa
        model = new DefaultTableModel() {
            @Override
            public boolean isCellEditable(int row, int column) {
                return false;
            }
        };
        model.addColumn("Mã Sách");
        model.addColumn("Tên Sách");
        model.addColumn("Tác Giả");
        model.addColumn("Nhà Xuất Bản");
        model.addColumn("Năm Xuất Bản");
        model.addColumn("Số Lượng");
        model.addColumn("Thể Loại");
        model.addColumn("MaTheLoai"); // Cột ẩn để đồng bộ JComboBox

        table = new JTable(model);
        JScrollPane scrollPane = new JScrollPane(table);

        // Ẩn cột MaTheLoai trên giao diện nhưng vẫn giữ dữ liệu trong model
        table.getColumnModel().getColumn(7).setMinWidth(0);
        table.getColumnModel().getColumn(7).setMaxWidth(0);
        table.getColumnModel().getColumn(7).setPreferredWidth(0);

        // Nhập và nút
        JPanel panelBottom = new JPanel(new BorderLayout(10, 10));

        // Các ô nhập liệu (Bên trái)
        JPanel panelFields = new JPanel(new GridLayout(7, 2, 10, 10));
        panelFields.setBorder(BorderFactory.createTitledBorder(
            BorderFactory.createEtchedBorder(), "Thông tin chi tiết",
            TitledBorder.LEFT, TitledBorder.TOP, new Font("Arial", Font.BOLD, 12), Color.BLUE
        ));

        panelFields.add(new JLabel("  Mã Sách:"));
        txtMaSach = new JTextField();
        txtMaSach.setEditable(false);
        txtMaSach.setBackground(new Color(240, 240, 240));
        panelFields.add(txtMaSach);

        panelFields.add(new JLabel("  Tên Sách:"));
        txtTenSach = new JTextField();
        panelFields.add(txtTenSach);

        panelFields.add(new JLabel("  Tác Giả:"));
        txtTacGia = new JTextField();
        panelFields.add(txtTacGia);

        panelFields.add(new JLabel("  Nhà Xuất Bản:"));
        txtNXB = new JTextField();
        panelFields.add(txtNXB);

        panelFields.add(new JLabel("  Năm Xuất Bản:"));
        txtNamXB = new JTextField();
        panelFields.add(txtNamXB);

        panelFields.add(new JLabel("  Số Lượng:"));
        txtSoLuong = new JTextField();
        panelFields.add(txtSoLuong);

        panelFields.add(new JLabel("  Thể Loại:"));
        cboTheLoai = new JComboBox<>();
        panelFields.add(cboTheLoai);

        // Các nút thao tác ADD, UPDATE, DELETE (Bên phải)
        JPanel panelButtons = new JPanel(new GridLayout(3, 1, 10, 15));
        panelButtons.setBorder(BorderFactory.createEmptyBorder(10, 10, 10, 10));

        JButton btnAdd = new JButton("➕ ADD");
        JButton btnUpdate = new JButton("🔄 Update");
        JButton btnDelete = new JButton("❌ Delete");

        btnAdd.setBackground(new Color(220, 245, 220));
        btnUpdate.setBackground(new Color(220, 235, 255));
        btnDelete.setBackground(new Color(255, 220, 220));

        panelButtons.add(btnAdd);
        panelButtons.add(btnUpdate);
        panelButtons.add(btnDelete);

        panelBottom.add(panelFields, BorderLayout.CENTER);
        panelBottom.add(panelButtons, BorderLayout.EAST);

        // Gộp bảng và phần nhập liệu lại
        JPanel panelCenterMain = new JPanel(new BorderLayout(5, 5));
        panelCenterMain.add(scrollPane, BorderLayout.CENTER);
        panelCenterMain.add(panelBottom, BorderLayout.SOUTH);

        add(panelCenterMain, BorderLayout.CENTER);

        // Nạp dữ liệu ban đầu
        loadTheLoaiToComboBox();
        loadDataToTable();

        // Chọn dòng trên bảng
        table.getSelectionModel().addListSelectionListener(_ -> {
            int row = table.getSelectedRow();
            if (row >= 0) {
                txtMaSach.setText(valueOrEmpty(table.getValueAt(row, 0)));
                txtTenSach.setText(valueOrEmpty(table.getValueAt(row, 1)));
                txtTacGia.setText(valueOrEmpty(table.getValueAt(row, 2)));
                txtNXB.setText(valueOrEmpty(table.getValueAt(row, 3)));
                txtNamXB.setText(valueOrEmpty(table.getValueAt(row, 4)));
                txtSoLuong.setText(valueOrEmpty(table.getValueAt(row, 5)));

                Object maTLObj = table.getValueAt(row, 7);
                Integer maTL = (maTLObj instanceof Integer) ? (Integer) maTLObj : null;
                selectTheLoaiById(maTL);
            }
        });

        // Nút ADD
        btnAdd.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                if (txtTenSach.getText().trim().isEmpty() || txtTacGia.getText().trim().isEmpty()) {
                    JOptionPane.showMessageDialog(null, "Vui lòng nhập tên sách và tác giả!");
                    return;
                }

                Integer namXB = parseNullableInt(txtNamXB.getText(), "Năm xuất bản");
                if (namXB == null && !txtNamXB.getText().trim().isEmpty()) return;

                Integer soLuong = parseNullableInt(txtSoLuong.getText(), "Số lượng");
                if (soLuong == null && !txtSoLuong.getText().trim().isEmpty()) return;

                Integer maTheLoai = getSelectedMaTheLoai();

                try (Connection conn = DriverManager.getConnection(url, user, pass)) {
                    String sql = "INSERT INTO dbo.Sach (TenSach, TacGia, NhaXuatBản, NamXuatBản, SoLuong, MaTheLoai) VALUES (?, ?, ?, ?, ?, ?)";
                    PreparedStatement pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, txtTenSach.getText().trim());
                    pstmt.setString(2, txtTacGia.getText().trim());
                    pstmt.setString(3, txtNXB.getText().trim());

                    if (namXB != null) pstmt.setInt(4, namXB);
                    else pstmt.setNull(4, Types.INTEGER);

                    if (soLuong != null) pstmt.setInt(5, soLuong);
                    else pstmt.setNull(5, Types.INTEGER);

                    if (maTheLoai != null) pstmt.setInt(6, maTheLoai);
                    else pstmt.setNull(6, Types.INTEGER);

                    pstmt.executeUpdate();

                    JOptionPane.showMessageDialog(null, "Thêm sách thành công!");
                    loadDataToTable();
                    clearForm();
                } catch (Exception ex) {
                    ex.printStackTrace();
                    JOptionPane.showMessageDialog(null, "Lỗi thêm: " + ex.getMessage());
                }
            }
        });

        // Nút UPDATE
        btnUpdate.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                int row = table.getSelectedRow();
                if (row == -1 || txtMaSach.getText().trim().isEmpty()) {
                    JOptionPane.showMessageDialog(null, "Vui lòng chọn dòng cần sửa trên bảng!");
                    return;
                }

                Integer namXB = parseNullableInt(txtNamXB.getText(), "Năm xuất bản");
                if (namXB == null && !txtNamXB.getText().trim().isEmpty()) return;

                Integer soLuong = parseNullableInt(txtSoLuong.getText(), "Số lượng");
                if (soLuong == null && !txtSoLuong.getText().trim().isEmpty()) return;

                Integer maTheLoai = getSelectedMaTheLoai();

                try (Connection conn = DriverManager.getConnection(url, user, pass)) {
                    String sql = "UPDATE dbo.Sach SET TenSach = ?, TacGia = ?, NhaXuatBản = ?, NamXuatBản = ?, SoLuong = ?, MaTheLoai = ? WHERE MaSach = ?";
                    PreparedStatement pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, txtTenSach.getText().trim());
                    pstmt.setString(2, txtTacGia.getText().trim());
                    pstmt.setString(3, txtNXB.getText().trim());

                    if (namXB != null) pstmt.setInt(4, namXB);
                    else pstmt.setNull(4, Types.INTEGER);

                    if (soLuong != null) pstmt.setInt(5, soLuong);
                    else pstmt.setNull(5, Types.INTEGER);

                    if (maTheLoai != null) pstmt.setInt(6, maTheLoai);
                    else pstmt.setNull(6, Types.INTEGER);

                    pstmt.setInt(7, Integer.parseInt(txtMaSach.getText().trim()));
                    pstmt.executeUpdate();

                    JOptionPane.showMessageDialog(null, "Cập nhật thành công!");
                    loadDataToTable();
                    clearForm();
                } catch (Exception ex) {
                    ex.printStackTrace();
                    JOptionPane.showMessageDialog(null, "Lỗi cập nhật: " + ex.getMessage());
                }
            }
        });

        // Nút DELETE
        btnDelete.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                int row = table.getSelectedRow();
                if (row == -1 || txtMaSach.getText().trim().isEmpty()) {
                    JOptionPane.showMessageDialog(null, "Vui lòng chọn dòng cần xóa trên bảng!");
                    return;
                }
                int confirm = JOptionPane.showConfirmDialog(
                    null,
                    "Bạn có chắc chắn muốn xóa cuốn sách này?",
                    "Xác nhận",
                    JOptionPane.YES_NO_OPTION
                );
                if (confirm == JOptionPane.YES_OPTION) {
                    try (Connection conn = DriverManager.getConnection(url, user, pass)) {
                        String sql = "DELETE FROM dbo.Sach WHERE MaSach = ?";
                        PreparedStatement pstmt = conn.prepareStatement(sql);
                        pstmt.setInt(1, Integer.parseInt(txtMaSach.getText().trim()));
                        pstmt.executeUpdate();

                        JOptionPane.showMessageDialog(null, "Xóa thành công!");
                        loadDataToTable();
                        clearForm();
                    } catch (Exception ex) {
                        ex.printStackTrace();
                        JOptionPane.showMessageDialog(null, "Lỗi xóa: " + ex.getMessage());
                    }
                }
            }
        });
    }

    private void loadTheLoaiToComboBox() {
        cboTheLoai.removeAllItems();
        cboTheLoai.addItem(new TheLoaiItem(0, "-- Chưa chọn thể loại --"));

        String sql = "SELECT MaTheLoai, TenTheLoai FROM dbo.TheLoai ORDER BY TenTheLoai";
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                cboTheLoai.addItem(new TheLoaiItem(
                    rs.getInt("MaTheLoai"),
                    rs.getString("TenTheLoai")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Integer getSelectedMaTheLoai() {
        TheLoaiItem selected = (TheLoaiItem) cboTheLoai.getSelectedItem();
        if (selected == null || selected.getMaTheLoai() == 0) {
            return null;
        }
        return selected.getMaTheLoai();
    }

    private void selectTheLoaiById(Integer maTheLoai) {
        if (maTheLoai == null) {
            cboTheLoai.setSelectedIndex(0);
            return;
        }
        for (int i = 0; i < cboTheLoai.getItemCount(); i++) {
            TheLoaiItem item = cboTheLoai.getItemAt(i);
            if (item.getMaTheLoai() == maTheLoai) {
                cboTheLoai.setSelectedIndex(i);
                return;
            }
        }
        cboTheLoai.setSelectedIndex(0);
    }

    public void loadDataToTable() {
        model.setRowCount(0);
        String sql = "SELECT s.MaSach, s.TenSach, s.TacGia, s.NhaXuatBản, s.NamXuatBản, s.SoLuong, s.MaTheLoai, tl.TenTheLoai " +
                     "FROM dbo.Sach s " +
                     "LEFT JOIN dbo.TheLoai tl ON s.MaTheLoai = tl.MaTheLoai " +
                     "ORDER BY s.MaSach";
        try (Connection conn = DriverManager.getConnection(url, user, pass);
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                int namXB = rs.getInt("NamXuatBản");
                Object namXBObj = rs.wasNull() ? null : namXB;

                int soLuong = rs.getInt("SoLuong");
                Object soLuongObj = rs.wasNull() ? null : soLuong;

                int maTL = rs.getInt("MaTheLoai");
                Object maTLObj = rs.wasNull() ? null : maTL;

                String tenTL = rs.getString("TenTheLoai");

                model.addRow(new Object[]{
                    rs.getInt("MaSach"),
                    rs.getString("TenSach"),
                    rs.getString("TacGia"),
                    rs.getString("NhaXuatBản"),
                    namXBObj,
                    soLuongObj,
                    tenTL == null ? "" : tenTL,
                    maTLObj
                });
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Integer parseNullableInt(String raw, String fieldName) {
        String s = raw == null ? "" : raw.trim();
        if (s.isEmpty()) return null;
        try {
            return Integer.parseInt(s);
        } catch (NumberFormatException ex) {
            JOptionPane.showMessageDialog(null, fieldName + " phải là số nguyên hợp lệ!");
            return null;
        }
    }

    private String valueOrEmpty(Object val) {
        return val == null ? "" : val.toString();
    }

    public void clearForm() {
        txtMaSach.setText("");
        txtTenSach.setText("");
        txtTacGia.setText("");
        txtNXB.setText("");
        txtNamXB.setText("");
        txtSoLuong.setText("");
        if (cboTheLoai.getItemCount() > 0) {
            cboTheLoai.setSelectedIndex(0);
        }
        table.clearSelection();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            new QuanLySach().setVisible(true);
        });
    }
}
