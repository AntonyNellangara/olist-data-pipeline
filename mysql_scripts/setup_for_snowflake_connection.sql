-- Check MySQL version
SELECT VERSION();


-- Check the active database
SELECT DATABASE();

-- Check binary logging status
SHOW VARIABLES LIKE 'log_bin';

-- Check the server ID
SHOW VARIABLES LIKE 'server_id';

-- Check the binlog format
SHOW VARIABLES LIKE 'binlog_format';

SHOW VARIABLES LIKE 'binlog_row_image';

-- Check the binlog row image
SHOW VARIABLES LIKE 'binlog_row_image';


-- Setting up a new user for airbyte --
CREATE USER 'airbyte_user'@'%'
IDENTIFIED BY 'SANDRAgaes@33';

GRANT SELECT, RELOAD, SHOW DATABASES,
REPLICATION SLAVE, REPLICATION CLIENT
ON *.* TO 'airbyte_user'@'%';

SHOW GRANTS FOR 'airbyte_user'@'%';

-- Understanding configurations for the MYSQL --
SELECT
    @@global.time_zone AS global_time_zone,
    @@session.time_zone AS session_time_zone,
    @@global.log_bin AS log_bin,
    @@global.binlog_format AS binlog_format,
    @@global.binlog_row_image AS binlog_row_image;

SHOW VARIABLES LIKE 'log_bin';