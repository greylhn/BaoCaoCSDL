USE COMPANY;
GO


/* =========================================================
   A. DEMO 1: TIM KIEM NHAN VIEN
   ========================================================= */

PRINT N'========== A. TIM KIEM NHAN VIEN ==========';

-- Tim nhan vien theo ten
EXEC dbo.usp_TimNhanVien
    @TuKhoa = 'John';
GO


/* =========================================================
   B. DEMO 2: THEM NHAN VIEN MOI
   ========================================================= */

PRINT N'========== B. THEM NHAN VIEN ==========';

-- Kiem tra nhan vien da ton tai chua de tranh them trung
IF NOT EXISTS (
    SELECT 1
    FROM dbo.EMPLOYEE
    WHERE Ssn = '111222333'
)
BEGIN
    EXEC dbo.usp_ThemNhanVien
        @Ssn = '111222333',
        @Fname = 'Demo',
        @Minit = 'D',
        @Lname = 'Employee',
        @Bdate = '2000-01-01',
        @Address = 'Houston, TX',
        @Sex = 'M',
        @Salary = 30000,
        @Super_ssn = '888665555',
        @Dno = 5;

    PRINT N'Them nhan vien thanh cong.';
END
ELSE
BEGIN
    PRINT N'Nhan vien Demo da ton tai, bo qua thao tac them.';
END;

-- Kiem tra ket qua
SELECT *
FROM dbo.EMPLOYEE
WHERE Ssn = '111222333';
GO


/* =========================================================
   C. DEMO 3: THONG KE DU AN
   ========================================================= */

PRINT N'========== C. THONG KE DU AN ==========';

-- Thong ke tat ca du an
EXEC dbo.usp_ThongKeDuAn;
GO

-- Thong ke cac du an thuoc phong ban so 5
EXEC dbo.usp_ThongKeDuAn
    @Dnumber = 5;
GO


/* =========================================================
   D. DEMO 4: PHAN CONG NHAN VIEN VAO DU AN
   ========================================================= */

PRINT N'========== D. PHAN CONG NHAN VIEN ==========';

-- Kiem tra phan cong truoc khi thuc hien
SELECT *
FROM dbo.WORKS_ON
WHERE Essn = '123456789'
  AND Pno = 10;

-- Phan cong nhan vien John Smith vao du an 10
-- Neu chua co phan cong thi INSERT
-- Neu da co phan cong thi UPDATE
EXEC dbo.usp_PhanCongDuAn
    @Essn = '123456789',
    @Pno = 10,
    @SoGioLam = 12.5,
    @MoPhongLoi = 0;

-- Kiem tra ket qua sau khi phan cong
SELECT *
FROM dbo.WORKS_ON
WHERE Essn = '123456789'
  AND Pno = 10;
GO



/* =========================================================
   E. KIEM TRA TRUONG HOP NHAN VIEN KHONG TON TAI
   ========================================================= */

PRINT N'========== E. KIEM TRA DU LIEU KHONG HOP LE ==========';

DECLARE @SoLuongTruoc INT;
DECLARE @SoLuongSau INT;

-- Dem so phan cong truoc khi thuc hien
SELECT @SoLuongTruoc = COUNT(*)
FROM dbo.WORKS_ON;

BEGIN TRY

    -- Su dung ma nhan vien khong ton tai
    EXEC dbo.usp_PhanCongDuAn
        @Essn = '000000000',
        @Pno = 10,
        @SoGioLam = 8.0,
        @MoPhongLoi = 0;

END TRY
BEGIN CATCH

    PRINT N'Khong the phan cong:';
    PRINT ERROR_MESSAGE();

END CATCH;

-- Dem so phan cong sau khi thuc hien
SELECT @SoLuongSau = COUNT(*)
FROM dbo.WORKS_ON;

SELECT
    @SoLuongTruoc AS SoLuongTruoc,
    @SoLuongSau AS SoLuongSau;

IF @SoLuongTruoc = @SoLuongSau
    PRINT N'Du lieu khong bi thay doi.';
ELSE
    PRINT N'Can kiem tra lai du lieu.';
GO


/* =========================================================
   F. KIEM TRA CAP NHAT PHAN CONG DA TON TAI
   ========================================================= */

PRINT N'========== F. KIEM TRA UPDATE PHAN CONG ==========';

DECLARE @SoGioCu DECIMAL(3,1);

-- Luu lai so gio lam ban dau
SELECT @SoGioCu = Hours
FROM dbo.WORKS_ON
WHERE Essn = '123456789'
  AND Pno = 1;

-- Xem du lieu ban dau
SELECT *
FROM dbo.WORKS_ON
WHERE Essn = '123456789'
  AND Pno = 1;

-- Cap nhat so gio lam
EXEC dbo.usp_PhanCongDuAn
    @Essn = '123456789',
    @Pno = 1,
    @SoGioLam = 33.0,
    @MoPhongLoi = 0;

-- Kiem tra sau khi cap nhat
SELECT *
FROM dbo.WORKS_ON
WHERE Essn = '123456789'
  AND Pno = 1;

-- Khoi phuc so gio lam ban dau de khong lam thay doi du lieu mau
UPDATE dbo.WORKS_ON
SET Hours = @SoGioCu
WHERE Essn = '123456789'
  AND Pno = 1;

PRINT N'Da khoi phuc so gio lam ban dau.';
GO


/* =========================================================
   G. TONG HOP DU LIEU SAU KHI DEMO
   ========================================================= */

PRINT N'========== G. TONG HOP DU LIEU ==========';

-- Thong ke so nhan vien tham gia tung du an
SELECT
    P.Pnumber AS MaDuAn,
    P.Pname AS TenDuAn,
    COUNT(DISTINCT W.Essn) AS SoNhanVien,
    COUNT(W.Essn) AS SoLuotPhanCong,
    SUM(W.Hours) AS TongSoGioLam
FROM dbo.PROJECT P
LEFT JOIN dbo.WORKS_ON W
    ON P.Pnumber = W.Pno
GROUP BY
    P.Pnumber,
    P.Pname
ORDER BY P.Pnumber;
GO

PRINT N'========== HOAN THANH DEMO ==========';