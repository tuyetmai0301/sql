-- INDEX 
create index i1 on
SINHVIEN(Tensv);
create index i2 on
SINHVIEN(Nssv);
--neu k vt gi thi non clustered laf mac dinh
--create index non clusterd index i1 on SINHVIEN(Tensv)

-- cấp tk cho sql server

grant select,delete, update on SINHVIEN to nhanvien;

--- tạo 1 login có tên là giangvien cho phép login này đc phép select, insert 
grant select,insert on SINHVIEN to giangvien;
0392712610 