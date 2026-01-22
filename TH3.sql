CREATE FUNCTION f_ThanhTien (
    @IDDonHang INT,
    @IDSanPham INT
)
RETURNS MONEY
AS
BEGIN
    DECLARE @ThanhTien MONEY;

    SELECT @ThanhTien = SoLuong * DonGiaBan * (1 - TyLeGiamGia)
    FROM SP_DonHang
    WHERE IDDonHang = @IDDonHang AND IDSanPham = @IDSanPham;

    RETURN @ThanhTien;
END;

CREATE FUNCTION f_TongTien (
    @IDDonHang INT
)
RETURNS MONEY
AS
BEGIN
    DECLARE @TongTien MONEY;

    SELECT @TongTien = SUM(SoLuong * DonGiaBan * (1 - TyLeGiamGia))
    FROM SP_DonHang
    WHERE IDDonHang = @IDDonHang;

    RETURN @TongTien;
END;

create view  v_ChiTietDonHang
as
select 
    DH.IDDonHang, SP.IDSanPham,
    SP.TenSP, LH.TenLoaiHang, NCC.TenCongTy,
	SPDH.SoLuong, SP.DonGiaNhap,
    SPDH.DonGiaBan, SPDH.TyLeGiamGia,

    SPDH.SoLuong * SPDH.DonGiaBan * (1 - SPDH.TyLeGiamGia) AS ThanhTienBan,

    (SPDH.SoLuong * SPDH.DonGiaBan * (1 - SPDH.TyLeGiamGia)) - (SPDH.SoLuong * SP.DonGiaNhap) as  TienLai

FROM SP_DonHang SPDH, SanPham SP, LoaiHang LH, NhaCungCap NCC
where SPDH.IDSanPham = SP.IDSanPham 
	  and SP.IDLoaiHang = LH.IDLoaiHang 
	  and SP.IDNhaCungCap = NCC.IDNhaCungCap 
	  and DH.IDDonHang = SPDH.IDDonHang ;

--VIEW, TRIGGER
alter trigger trig_ThemLH
on LoaiHang for insert
as 
begin
if exists ( select TenLoaiHang from inserted )
	print N'Da co trong bang'
	rollback tran;
end

select * from LoaiHang
insert into LoaiHang(IDLoaiHang,TenLoaiHang,MoTa) values ('LH7','Máy tính','');
--chữa bài
create trigger trig_ThemTLH 
on LoaiHang for insert  as
if (select count(TenLoaiHang) from LoaiHang 
where TenLoaiHang in(select TenLoaiHang from inserted ))>1  
--(Câu lệnh này chắc chắn đúng khi thêm 1 bản ghi vậy khi thêm nhiều bản ghi thì khi nào chạy k đúng)
--sửa code để chạy đúng trong nhiều bản ghi 
	rollback tran; 


alter trigger trig_updateTenLH 
on LoaiHang for update as
begin
if update(TenLoaiHang)
	begin
		if  ( select TenLoaiHang from inserted) = ( select TenLoaiHang from deleted)
			rollback tran;
		if (select count (*) from LoaiHang
		where TenLoaiHang = (select TenLoaiHang from inserted ))>1
			rollback tran
	end
end

update LoaiHang set TenLoaiHang 
where TenLoaiHang = 'Máy tính'


update LoaiHang set TenLoaiHang ='Máy tính'
