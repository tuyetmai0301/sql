SELECT 
    L.request_session_id AS [Session ID (SPID)], 
    O.name AS [Tên Bảng], 
    L.request_mode AS [Loại Khóa (Mode)], 
    L.request_status AS [Trạng Thái],
    SES.login_name AS [Tài Khoản Login],
    SES.program_name AS [Ứng Dụng Chạy]
FROM sys.dm_tran_locks L
JOIN sys.objects O ON L.resource_associated_entity_id = O.object_id
JOIN sys.dm_exec_sessions SES ON L.request_session_id = SES.session_id
WHERE L.resource_database_id = DB_ID()
  AND L.resource_type = 'OBJECT' -- Chỉ tìm khóa mức Bảng
  AND O.name = 'TK';       -- <-- Thay tên bảng của bạn ở đây

kill 55; kill 66