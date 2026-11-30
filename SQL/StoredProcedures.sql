USE COMPANY;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

/* 1. TIM NHAN VIEN THEO MA SSN HOAC HO TEN
   - @TuKhoa = NULL hoac chuoi rong: xem tat ca nhan vien.
   - Ket hop DEPARTMENT de hien thi ten phong ban.
   - LEFT JOIN de van hien thi nhan vien chua duoc gan phong ban
     hoac chua co nguoi quan ly. */
CREATE OR ALTER PROCEDURE dbo.usp_TimNhanVien
    @TuKhoa VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SET @TuKhoa = NULLIF(LTRIM(RTRIM(@TuKhoa)), '');

    SELECT
        NV.Ssn,
        NV.Fname,
        NV.Minit,
        NV.Lname,
        CONCAT(NV.Fname, ' ',
               CASE WHEN NV.Minit IS NULL THEN '' ELSE NV.Minit + ' ' END,
               NV.Lname) AS HoTen,
        NV.Bdate,
        NV.Address,
        NV.Sex,
        NV.Salary,
        PB.Dname AS TenPhongBan,
        CONCAT(NQL.Fname, ' ', NQL.Lname) AS NguoiQuanLy
    FROM dbo.EMPLOYEE AS NV
    LEFT JOIN dbo.DEPARTMENT AS PB
        ON PB.Dnumber = NV.Dno
    LEFT JOIN dbo.EMPLOYEE AS NQL
        ON NQL.Ssn = NV.Super_ssn
    WHERE @TuKhoa IS NULL
       OR NV.Ssn LIKE '%' + @TuKhoa + '%'
       OR NV.Fname LIKE '%' + @TuKhoa + '%'
       OR NV.Lname LIKE '%' + @TuKhoa + '%'
       OR CONCAT(NV.Fname, ' ', NV.Lname) LIKE '%' + @TuKhoa + '%'
    ORDER BY NV.Ssn;
END;
GO

/* 2. THEM NHAN VIEN MOI
   - Kiem tra cac thong tin bat buoc va ma SSN trung lap.
   - Kiem tra phong ban va nguoi quan ly neu co truyen ma.
   - Salary co the NULL theo cau truc bang; neu co gia tri thi phai > 0.
   - Dno va Super_ssn duoc phep NULL theo thiet ke bang EMPLOYEE. */
CREATE OR ALTER PROCEDURE dbo.usp_ThemNhanVien
    @Fname      VARCHAR(15),
    @Lname      VARCHAR(15),
    @Ssn        CHAR(9),
    @Minit      CHAR(1) = NULL,
    @Bdate      DATE = NULL,
    @Address    VARCHAR(30) = NULL,
    @Sex        CHAR(1) = NULL,
    @Salary     DECIMAL(10,2) = NULL,
    @Super_ssn  CHAR(9) = NULL,
    @Dno        INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@Fname)), '') IS NULL
        THROW 50001, N'Ho nhan vien khong duoc de trong.', 1;

    IF NULLIF(LTRIM(RTRIM(@Lname)), '') IS NULL
        THROW 50002, N'Ten nhan vien khong duoc de trong.', 1;

    IF NULLIF(LTRIM(RTRIM(@Ssn)), '') IS NULL
        THROW 50003, N'Ma SSN khong duoc de trong.', 1;

    IF LEN(LTRIM(RTRIM(@Ssn))) <> 9
        THROW 50004, N'Ma SSN phai co 9 ky tu.', 1;

    IF @Salary IS NOT NULL AND @Salary <= 0
        THROW 50005, N'Muc luong phai lon hon 0.', 1;

    IF @Dno IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM dbo.DEPARTMENT WHERE Dnumber = @Dno
       )
        THROW 50006, N'Ma phong ban khong ton tai.', 1;

    IF @Super_ssn IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM dbo.EMPLOYEE WHERE Ssn = @Super_ssn
       )
        THROW 50007, N'Ma nguoi quan ly khong ton tai.', 1;

    IF EXISTS (
        SELECT 1 FROM dbo.EMPLOYEE WHERE Ssn = @Ssn
    )
        THROW 50008, N'Ma SSN da ton tai.', 1;

    INSERT INTO dbo.EMPLOYEE
        (Fname, Minit, Lname, Ssn, Bdate, Address,
         Sex, Salary, Super_ssn, Dno)
    VALUES
        (@Fname, @Minit, @Lname, @Ssn, @Bdate, @Address,
         @Sex, @Salary, @Super_ssn, @Dno);

    SELECT
        Ssn, Fname, Minit, Lname, Bdate, Address,
        Sex, Salary, Super_ssn, Dno
    FROM dbo.EMPLOYEE
    WHERE Ssn = @Ssn;
END;
GO

/* 3. THONG KE NHAN SU VA GIO LAM THEO DU AN
   - @Dnumber = NULL: thong ke tat ca du an.
   - @Pnumber = NULL: khong loc theo ma du an.
   - LEFT JOIN de hien thi ca du an chua co nhan vien tham gia.
   - SUM(Hours) khong tinh cac gia tri Hours = NULL. */
CREATE OR ALTER PROCEDURE dbo.usp_ThongKeDuAn
    @Dnumber INT = NULL,
    @Pnumber INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Dnumber IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM dbo.DEPARTMENT WHERE Dnumber = @Dnumber
       )
        THROW 50009, N'Ma phong ban khong ton tai.', 1;

    IF @Pnumber IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM dbo.PROJECT WHERE Pnumber = @Pnumber
       )
        THROW 50010, N'Ma du an khong ton tai.', 1;

    SELECT
        DA.Pnumber,
        DA.Pname,
        DA.Plocation,
        PB.Dnumber,
        PB.Dname AS TenPhongBan,
        COUNT(DISTINCT PC.Essn) AS SoNhanVienThamGia,
        COUNT(PC.Essn) AS SoLuotPhanCong,
        SUM(PC.Hours) AS TongGioLam
    FROM dbo.PROJECT AS DA
    INNER JOIN dbo.DEPARTMENT AS PB
        ON PB.Dnumber = DA.Dnum
    LEFT JOIN dbo.WORKS_ON AS PC
        ON PC.Pno = DA.Pnumber
    WHERE (@Dnumber IS NULL OR DA.Dnum = @Dnumber)
      AND (@Pnumber IS NULL OR DA.Pnumber = @Pnumber)
    GROUP BY
        DA.Pnumber, DA.Pname, DA.Plocation,
        PB.Dnumber, PB.Dname
    ORDER BY DA.Pnumber;
END;
GO

/* 4. PHAN CONG NHAN VIEN VAO DU AN - GIAO DICH NGUYEN TU
   Cong viec trong CUNG 1 TRANSACTION:
      (1) Kiem tra nhan vien va du an.
      (2) Khoa ban ghi phan cong de tranh cap nhat dong thoi.
      (3) Neu da co phan cong: cap nhat lai so gio.
      (4) Neu chua co: them moi phan cong.
      (5) COMMIT neu thanh cong; neu loi thi ROLLBACK.

   @MoPhongLoi = 1 chi dung cho DEMO hoc tap:
      Chu dong gay loi sau khi da INSERT/UPDATE de kiem tra ROLLBACK.
   @SoGioLam nam trong khoang > 0 va <= 99.9 theo DECIMAL(3,1). */
CREATE OR ALTER PROCEDURE dbo.usp_PhanCongDuAn
    @Essn        CHAR(9),
    @Pno         INT,
    @SoGioLam    DECIMAL(3,1),
    @MoPhongLoi  BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@Essn)), '') IS NULL
        THROW 50011, N'Ma nhan vien khong duoc de trong.', 1;

    IF @Pno IS NULL
        THROW 50012, N'Ma du an khong duoc de trong.', 1;

    IF @SoGioLam IS NULL OR @SoGioLam <= 0 OR @SoGioLam > 99.9
        THROW 50013, N'So gio lam phai lon hon 0 va khong vuot qua 99.9.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.EMPLOYEE WHERE Ssn = @Essn
        )
            THROW 50014, N'Nhan vien khong ton tai.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.PROJECT WHERE Pnumber = @Pno
        )
            THROW 50015, N'Du an khong ton tai.', 1;

        -- HOLDLOCK ket hop UPDLOCK giu khoa den cuoi transaction.
        IF EXISTS (
            SELECT 1
            FROM dbo.WORKS_ON WITH (UPDLOCK, HOLDLOCK)
            WHERE Essn = @Essn AND Pno = @Pno
        )
        BEGIN
            UPDATE dbo.WORKS_ON
            SET Hours = @SoGioLam
            WHERE Essn = @Essn AND Pno = @Pno;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.WORKS_ON (Essn, Pno, Hours)
            VALUES (@Essn, @Pno, @SoGioLam);
        END;

        -- Chi dung de kiem tra tinh atomicity trong demo.
        IF @MoPhongLoi = 1
            THROW 50016, N'Loi demo sau khi thay doi du lieu - can ROLLBACK.', 1;

        COMMIT TRANSACTION;

        SELECT
            PC.Essn,
            CONCAT(NV.Fname, ' ', NV.Lname) AS HoTenNhanVien,
            PC.Pno,
            DA.Pname AS TenDuAn,
            PC.Hours AS SoGioLam
        FROM dbo.WORKS_ON AS PC
        INNER JOIN dbo.EMPLOYEE AS NV
            ON NV.Ssn = PC.Essn
        INNER JOIN dbo.PROJECT AS DA
            ON DA.Pnumber = PC.Pno
        WHERE PC.Essn = @Essn
          AND PC.Pno = @Pno;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- KIEM TRA: sau khi chay file, SSMS can hien thi 4 dong.
SELECT name AS TenStoredProcedure
FROM sys.procedures
WHERE name IN (
    'usp_TimNhanVien',
    'usp_ThemNhanVien',
    'usp_ThongKeDuAn',
    'usp_PhanCongDuAn'
)
ORDER BY name;
GO
