--tran 2
-- READ UNCOMMITTED
begin tran
set tran isolation level read uncommitted 
select * from test; --dirty read
commit tran

select * from test

--READ COMMITED
begin tran
set tran isolation level read committed 
select * from test; 
commit tran
-- xu ly dc hien tuong lost update


--REPEATABLE READ
begin tran
Update test set name='c' where id=3
commit tran