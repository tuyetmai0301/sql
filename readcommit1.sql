begin tran t1
--chuyen 20  tu tk1 sang tk2
set tran isolation level read committed
select * from TK with (updlock)
where id = 1 or id = 2;
if not exists (select 1 from TK where id = 1) 
	or not exists (select 1 from TK where id = 2)
	or (select sodu from TK where id = 1 ) <= 0
	or ( select sodu from TK where id =1) < 20 
begin 
	rollback;
	RAISERROR(N'Không đủ số dư', 16, 1);
	return;
end 
else 
begin
	update TK set sodu = sodu - 20 where id = 1
	waitfor delay '00:00:05'
	update TK set sodu = sodu + 20 where id = 2
	waitfor delay '00:00:05'
	commit tran;
end 
select * from TK