--viet trigger de khi them 1 lop moi vao thi trigger se dc kich hoat de print ra ' Ban da them thanh cong lop...'
--insert, sua lai trigger de khi them nhieu lop se hien thi ra dc tat ca cac lop
alter trigger TRIG1
on LOP for insert --(dung after/for)
as
begin
declare @x table (Malop char(5));
insert into @x (Malop)
select Malop from inserted;
declare @Malop char (5);
while ((select count(*) from @x) > 0)
	begin 
		select @Malop = Malop from @x;
		print N'Ban da them lop thanh cong lop '+ @Malop;
		delete from @x where Malop = @Malop;
	end
end

select * from LOP
insert into LOP values ('KT3','KT'),('KT4');


--delete
create trigger TRIG2
on LOP for delete --(dung after/for)
as
print N'Ban da xoa lop thanh cong'

select * from LOP
delete from LOP where Malop = 'KT2';

create trigger TRIG3
on LOP for update --(dung after/for)
as
print N'Ban da cap nhat lop thanh cong'

drop trigger trig1, trig2, trig3



insert into SINHVIEN (Masv, Hosv, Tensv, Nssv, Dcsv, Loptr,Malop)
values ('SV10','Nguyen', 'Mai', 2004,'HN',0,'TH1');

 --INSTEAD OF insert
 --INSTEAD OF delete
 --INSTEAD OF update
 thêm cột ghi chú vào bảng sinhvien
 viết 1 instead of trigger để khi xóa 1 sv thì thay vì xóa sv trigger đó sẽ update cột ghi chú bằng 'ko học'
 --CÁCH 1
 alter trigger trig2
 on SINHVIEN instead of delete
 as
 update SINHVIEN set ghichu='ko hoc'
 where Masv = (select Masv from deleted)

 select * from SINHVIEN 
 delete from SINHVIEN where Masv = 'SV01'
 --CÁCH 2
 ALTER trigger trig2
 on SINHVIEN for delete
 as
 begin
 rollback tran;
 update SINHVIEN set ghichu = 'ko hoc'
 where Masv = (select Masv from deleted)
 end

 delete from SINHVIEN where Masv = 'SV03'
 select * from SINHVIEN


--BÀI TẬP 
 CSDL QuanLyKhachHang
Bài 1: Viết Trigger thực hiện cập nhật lại ThanhTien của bảng SP_DonHang và TongTien của bảng DonHang mỗi khi trường
DonGia trong bảng SanPham được cập nhật
drop trigger trg_Update_DonGia
CREATE TRIGGER trig_CNDG
ON SanPham FOR UPDATE
AS
BEGIN
    IF UPDATE(DonGia)
    BEGIN
        -- Cập nhật ThanhTien của SP_DonHang
        UPDATE SP_DonHang
		SET ThanhTien = SoLuong * (SELECT DonGia FROM inserted)
		WHERE IDSanPham = (SELECT IdSanPham FROM inserted);

        -- Cập nhật TongTien của DonHang
        UPDATE DH
        SET DH.TongTien = (
            SELECT SUM(ThanhTien)
            FROM SP_DonHang
            WHERE IDDonHang = DH.IDDonHang
        )
        FROM DonHang DH;
    END
END

select * from SanPham
update 



Bài 2: Viết Trigger thực hiện đảm bảo khi chèn một bản ghi vào bảng SP_DonHang thì IDKhachHang phải tồn tại trong bảng
KhachHang và IDSanPham phải tồn tại trong bảng SanPham
CREATE TRIGGER trg_Check_SP_DonHang
ON SP_DonHang
FOR INSERT
AS
BEGIN
    -- Kiểm tra Khách hàng tồn tại
    IF NOT EXISTS (
        SELECT 1 
        FROM KhachHang KH
        JOIN DonHang DH ON KH.IDKhachHang = DH.IDKhachHang
        JOIN inserted I ON I.IDDonHang = DH.IDDonHang
    )
    BEGIN
        RAISERROR('KhachHang khong ton tai!', 16, 1);
        ROLLBACK TRAN;
        RETURN;
    END

    -- Kiểm tra Sản phẩm tồn tại
    IF NOT EXISTS (
        SELECT 1
        FROM SanPham SP
        JOIN inserted I ON I.IDSanPham = SP.IdSanPham
    )
    BEGIN
        RAISERROR('SanPham khong ton tai!', 16, 1);
        ROLLBACK TRAN;
        RETURN;
    END
END


Bài 3: Viết Trigger thực hiện xóa các bản ghi tương ứng trong  bảng DonHang và SP_DonHang khi xóa một khách hàng khỏi
bảng KhachHang
CREATE TRIGGER trg_Delete_KhachHang
ON KhachHang
FOR DELETE
AS
BEGIN
    -- Xóa SP_DonHang trước
    DELETE SP
    FROM SP_DonHang SP
    JOIN DonHang DH ON SP.IDDonHang = DH.IDDonHang
    JOIN deleted D ON DH.IDKhachHang = D.IDKhachHang;

    -- Xóa DonHang
    DELETE DH
    FROM DonHang DH
    JOIN deleted D ON DH.IDKhachHang = D.IDKhachHang;
END
