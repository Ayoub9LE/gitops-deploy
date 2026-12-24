-- Une instance, deux bases, un utilisateur par service.
CREATE USER catalog PASSWORD 'catalog';
CREATE USER orders PASSWORD 'orders';
CREATE DATABASE catalog OWNER catalog;
CREATE DATABASE orders OWNER orders;
REVOKE CONNECT ON DATABASE catalog FROM PUBLIC;
REVOKE CONNECT ON DATABASE orders FROM PUBLIC;
