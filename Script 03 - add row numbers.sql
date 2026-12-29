ALTER TABLE stg_state   ADD row_id INT IDENTITY(1,1);
ALTER TABLE stg_cause   ADD row_id INT IDENTITY(1,1);
ALTER TABLE stg_vehicle ADD row_id INT IDENTITY(1,1);
ALTER TABLE stg_time    ADD row_id INT IDENTITY(1,1);
ALTER TABLE stg_road    ADD row_id INT IDENTITY(1,1);


select * from stg_state