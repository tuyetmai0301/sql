begin tran t2
--chuyen 30 tu tk2 sang tk1
set tran isolation level read uncommitted
select *from TK with (updlock)
where id = 1 or id = 2;
update TK set
sodu = sodu - 30 where id = 2
waitfor delay '00:00:10'
update TK set 
sodu = sodu + 30 where id = 1
waitfor delay '00:00:10'
commit tran