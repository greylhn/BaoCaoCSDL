USE COMPANY;
GO

SET NOCOUNT ON;
GO

-- I. TRUY VAN CO BAN
-- Cau 1. Hien thi danh sach tat ca nhan vien.
SELECT
    Ssn, Fname, Minit, Lname, Bdate, Address,
    Sex, Salary, Super_ssn, Dno
FROM EMPLOYEE
ORDER BY Ssn;
GO

-- Cau 2. Tim nhan vien co muc luong tu 30.000 den 45.000.
SELECT Ssn, Fname, Lname, Salary
FROM EMPLOYEE
WHERE Salary BETWEEN 30000 AND 45000
ORDER BY Salary;
GO

-- Cau 3. Tim nhan vien co muc luong duoi 30.000.
SELECT Ssn, Fname, Lname, Salary
FROM EMPLOYEE
WHERE Salary < 30000
ORDER BY Salary ASC;
GO

-- Cau 4. Tim nhan vien theo ten (vi du: ten co chua chu 'John').
SELECT Ssn, Fname, Minit, Lname, Salary
FROM EMPLOYEE
WHERE Fname LIKE '%John%'
   OR Lname LIKE '%John%'
ORDER BY Lname, Fname;
GO

-- Cau 5. Tim nhan vien co ngay sinh trong khoang tu 01/01/1960 den het 31/12/1969.
SELECT Ssn, Fname, Lname, Bdate, Salary
FROM EMPLOYEE
WHERE Bdate >= '1960-01-01'
  AND Bdate <  '1970-01-01'
ORDER BY Bdate;
GO

-- II. TRUY VAN KET NOI NHIEU BANG (JOIN)
-- Cau 6. Hien thi nhan vien kem ten phong ban.
SELECT
    NV.Ssn,
    NV.Fname,
    NV.Minit,
    NV.Lname,
    PB.Dnumber,
    PB.Dname AS TenPhongBan
FROM EMPLOYEE AS NV
INNER JOIN DEPARTMENT AS PB
    ON NV.Dno = PB.Dnumber
ORDER BY PB.Dnumber, NV.Ssn;
GO

-- Cau 7. Hien thi phong ban kem ten nguoi quan ly.
SELECT
    PB.Dnumber,
    PB.Dname,
    CONCAT(NV.Fname, ' ', NV.Minit, ' ', NV.Lname) AS HoTenQuanLy,
    PB.Mgr_start_date
FROM DEPARTMENT AS PB
INNER JOIN EMPLOYEE AS NV
    ON PB.Mgr_ssn = NV.Ssn
ORDER BY PB.Dnumber;
GO

-- Cau 8. Hien thi chi tiet nhan vien tham gia du an:
-- ho ten, ten du an, dia diem va so gio lam.
SELECT
    NV.Ssn,
    CONCAT(NV.Fname, ' ', NV.Minit, ' ', NV.Lname) AS HoTenNhanVien,
    DA.Pnumber,
    DA.Pname AS TenDuAn,
    DA.Plocation,
    PC.Hours
FROM EMPLOYEE AS NV
INNER JOIN WORKS_ON AS PC
    ON NV.Ssn = PC.Essn
INNER JOIN PROJECT AS DA
    ON PC.Pno = DA.Pnumber
ORDER BY NV.Ssn, DA.Pnumber;
GO

-- Cau 9. Xem danh sach nguoi phu thuoc cua mot nhan vien cu the
-- (vi du nhan vien co SSN = '333445555').
SELECT
    NV.Ssn,
    CONCAT(NV.Fname, ' ', NV.Lname) AS HoTenNhanVien,
    PT.Dependent_name,
    PT.Sex,
    PT.Bdate,
    PT.Relationship
FROM EMPLOYEE AS NV
INNER JOIN DEPENDENT AS PT
    ON NV.Ssn = PT.Essn
WHERE NV.Ssn = '333445555'
ORDER BY PT.Dependent_name;
GO

-- III. THONG KE VA TONG HOP (GROUP BY, HAVING)
-- Cau 10. Dem so luong nhan vien trong moi phong ban.
SELECT
    PB.Dnumber,
    PB.Dname,
    COUNT(NV.Ssn) AS SoLuongNhanVien
FROM DEPARTMENT AS PB
LEFT JOIN EMPLOYEE AS NV
    ON PB.Dnumber = NV.Dno
GROUP BY PB.Dnumber, PB.Dname
ORDER BY PB.Dnumber;
GO

-- Cau 11. Thong ke so luong nhan vien tham gia va tong gio lam theo tung du an.
SELECT
    DA.Pnumber,
    DA.Pname,
    COUNT(PC.Essn) AS SoLuotPhanCong,
    COUNT(DISTINCT PC.Essn) AS SoNhanVienThamGia,
    SUM(PC.Hours) AS TongGioLam
FROM PROJECT AS DA
LEFT JOIN WORKS_ON AS PC
    ON DA.Pnumber = PC.Pno
GROUP BY DA.Pnumber, DA.Pname
ORDER BY DA.Pnumber;
GO

-- Cau 12. Thong ke tong gio lam theo phong ban quan ly du an.
SELECT
    PB.Dnumber,
    PB.Dname,
    COUNT(DISTINCT DA.Pnumber) AS SoDuAn,
    SUM(PC.Hours) AS TongGioLam
FROM DEPARTMENT AS PB
LEFT JOIN PROJECT AS DA
    ON PB.Dnumber = DA.Dnum
LEFT JOIN WORKS_ON AS PC
    ON DA.Pnumber = PC.Pno
GROUP BY PB.Dnumber, PB.Dname
ORDER BY PB.Dnumber;
GO

-- Cau 13. Thong ke so du an va tong gio lam cua tung nhan vien.
SELECT
    NV.Ssn,
    NV.Fname,
    NV.Lname,
    COUNT(PC.Pno) AS SoDuAnThamGia,
    COALESCE(SUM(PC.Hours), 0) AS TongGioLam
FROM EMPLOYEE AS NV
LEFT JOIN WORKS_ON AS PC
    ON NV.Ssn = PC.Essn
GROUP BY NV.Ssn, NV.Fname, NV.Lname
ORDER BY TongGioLam DESC;
GO

-- Cau 14. Tim cac phong ban co tu 2 nhan vien tro len.
SELECT
    PB.Dnumber,
    PB.Dname,
    COUNT(NV.Ssn) AS SoLuongNhanVien
FROM DEPARTMENT AS PB
LEFT JOIN EMPLOYEE AS NV
    ON PB.Dnumber = NV.Dno
GROUP BY PB.Dnumber, PB.Dname
HAVING COUNT(NV.Ssn) >= 2
ORDER BY SoLuongNhanVien DESC;
GO

-- Cau 15. Thong ke so nguoi phu thuoc cua tung nhan vien.
SELECT
    NV.Ssn,
    NV.Fname,
    NV.Lname,
    COUNT(PT.Dependent_name) AS SoNguoiPhuThuoc
FROM EMPLOYEE AS NV
LEFT JOIN DEPENDENT AS PT
    ON NV.Ssn = PT.Essn
GROUP BY NV.Ssn, NV.Fname, NV.Lname
ORDER BY SoNguoiPhuThuoc DESC, NV.Ssn;
GO

-- IV. DU AN, NHAN VIEN VA CAC THONG KE BO SUNG
-- Cau 16. Top 5 du an co nhieu luot phan cong nhat.
SELECT TOP 5
    DA.Pnumber,
    DA.Pname,
    COUNT(PC.Essn) AS SoLuotPhanCong
FROM PROJECT AS DA
LEFT JOIN WORKS_ON AS PC
    ON DA.Pnumber = PC.Pno
GROUP BY DA.Pnumber, DA.Pname
ORDER BY SoLuotPhanCong DESC, DA.Pnumber ASC;
GO

-- Cau 17. Thong ke tong gio lam cua tung nhan vien tren tung du an.
SELECT
    NV.Ssn,
    CONCAT(NV.Fname, ' ', NV.Lname) AS HoTenNhanVien,
    DA.Pnumber,
    DA.Pname AS TenDuAn,
    PC.Hours
FROM WORKS_ON AS PC
INNER JOIN EMPLOYEE AS NV
    ON PC.Essn = NV.Ssn
INNER JOIN PROJECT AS DA
    ON PC.Pno = DA.Pnumber
ORDER BY NV.Ssn, DA.Pnumber;
GO

-- Cau 18. Liet ke cac du an chua co nhan vien tham gia.
SELECT
    DA.Pnumber,
    DA.Pname,
    DA.Plocation,
    DA.Dnum
FROM PROJECT AS DA
LEFT JOIN WORKS_ON AS PC
    ON DA.Pnumber = PC.Pno
WHERE PC.Essn IS NULL
ORDER BY DA.Pnumber;
GO

-- Cau 19. Thong ke so du an va dia diem cua tung phong ban.
SELECT
    PB.Dnumber,
    PB.Dname,
    COUNT(DISTINCT DA.Pnumber) AS SoDuAn,
    COUNT(DISTINCT DL.Dlocation) AS SoDiaDiemPhongBan
FROM DEPARTMENT AS PB
LEFT JOIN PROJECT AS DA
    ON PB.Dnumber = DA.Dnum
LEFT JOIN DEPT_LOCATIONS AS DL
    ON PB.Dnumber = DL.Dnumber
GROUP BY PB.Dnumber, PB.Dname
ORDER BY PB.Dnumber;
GO

-- Cau 20. Thong ke tong quan: tong so nhan vien, phong ban,
-- dia diem phong ban, du an, luot phan cong va nguoi phu thuoc.
SELECT
    (SELECT COUNT(*) FROM EMPLOYEE) AS TongSoNhanVien,
    (SELECT COUNT(*) FROM DEPARTMENT) AS TongSoPhongBan,
    (SELECT COUNT(*) FROM DEPT_LOCATIONS) AS TongSoDiaDiemPhongBan,
    (SELECT COUNT(*) FROM PROJECT) AS TongSoDuAn,
    (SELECT COUNT(*) FROM WORKS_ON) AS TongSoLuotPhanCong,
    (SELECT COUNT(*) FROM DEPENDENT) AS TongSoNguoiPhuThuoc;
GO

-- V. KIEM TRA DU LIEU PHAN CONG
-- Cau 21. Tim cac dong phan cong chua co so gio lam (Hours IS NULL).
-- Day la truy van kiem tra du lieu can bo sung, khong tu dong sua du lieu.
SELECT
    NV.Ssn,
    CONCAT(NV.Fname, ' ', NV.Lname) AS HoTenNhanVien,
    DA.Pnumber,
    DA.Pname AS TenDuAn,
    PC.Hours
FROM WORKS_ON AS PC
INNER JOIN EMPLOYEE AS NV
    ON PC.Essn = NV.Ssn
INNER JOIN PROJECT AS DA
    ON PC.Pno = DA.Pnumber
WHERE PC.Hours IS NULL
ORDER BY NV.Ssn, DA.Pnumber;
GO
