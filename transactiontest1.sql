--tran 1
begin tran
update test set name = 'x' where ID=3
waitfor delay '00:00:10'
rollback tran

--REPEATABLE READ
begin tran
set tran isolation level repeatable read 
select * from test
waitfor delay '00:00:10'
select * from test
commit tran

--BTVN : lam lai toan bo vi du code o cac muc isolation( giai thich)