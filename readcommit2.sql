begin tran t2
--chuyen 30 tu tk2 sang tk1
set tran isolation level read committed
select * from TK with (updlock)
where id = 1 or id = 2;
if not exists (select 1 from TK where id = 1) 
	or not exists (select 1 from TK where id = 2)
	or (select sodu from TK where id = 2 ) <= 0
	or ( select sodu from TK where id =2) < 30 
begin 
	rollback;
	RAISERROR(N'Không đủ số dư', 16, 1);
	return;
end 
begin 
	update TK set sodu = sodu - 30 where id = 2
	waitfor delay '00:00:05'
	update TK set sodu = sodu + 30 where id = 1
	waitfor delay '00:00:05'
	commit tran;
end 
select * from TK