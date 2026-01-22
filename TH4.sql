CREATE TABLE Kho (
    IDSP INT PRIMARY KEY,
    TenSP NVARCHAR(100),
    Stock INT
);

INSERT INTO Kho VALUES (1, N'iPhone 15', 10);
INSERT INTO Kho VALUES (2, N'Samsung S23', 20);

--BAI 1
--session 1
begin tran
set tran isolation level read committed
update Kho set Stock = 0 where IDSP = 1;
waitfor delay'00:00:10';
rollback tran;

--session 2
begin tran 
set tran isolation level read uncommitted
select * from Kho where IDSP = 1;   --dirty read

begin tran 
set tran isolation level read committed
select * from Kho where IDSP = 1;

--read uncommitted cho phép đọc dữ liệu dù giao dịch khác chưa commit -> đọc dữ liệu tạm thời -> dirty read 
--read committed chỉ cho phép đọc dữ liệu đã commit ->nếu có dữ liệu đang bị giao dịch khác cập nhật thì phải chờ ->k dirty read 

--BÀI 2
 --session 1 
