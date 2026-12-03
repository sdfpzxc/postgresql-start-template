-- DROP SCHEMA IF EXISTS p11_service CASCADE;
-- CREATE SCHEMA p11_service;
-- SET search_path TO p11_service;

-- CREATE TABLE tickets (
--     ticket_id       bigint      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     ticket_code     varchar(20) NOT NULL UNIQUE,
--     description     text        NOT NULL,
--     estimated_cost  numeric(10,2) NOT NULL
--                     CHECK (estimated_cost >= 0),
--     priority        smallint    NOT NULL
--                     CHECK (priority BETWEEN 1 AND 3),
--     is_closed       boolean     NOT NULL DEFAULT false,
--     opened_on       date        NOT NULL DEFAULT CURRENT_DATE,
--     appointment_at  timestamp   NULL,
--     metadata        jsonb       NOT NULL DEFAULT '{}'::jsonb
-- );

-- INSERT INTO tickets (ticket_code, description, estimated_cost,
--                      priority, opened_on, appointment_at, metadata)
-- VALUES
--   ('T-01', 'Диагностика',  1500.50, 2, DATE '2026-12-01',
--    TIMESTAMP '2026-12-05 15:00', '{"channel":"web"}'::jsonb),

--   ('T-02', 'Замена кабеля', 600.00, 1, DATE '2026-12-02',
--    NULL,                         '{"channel":"desk"}'::jsonb),

--   ('T-03', 'Настройка ПО', 2200.00, 3, DATE '2026-12-03',
--    TIMESTAMP '2026-12-06 11:00', '{"channel":"web"}'::jsonb);

-- SELECT ticket_code,
--        estimated_cost,
--        is_closed,
--        metadata ->> 'channel' AS channel
-- FROM   tickets
-- ORDER  BY ticket_code;

-- SELECT column_name,
--        data_type,
--        numeric_precision,
--        numeric_scale,
--        is_nullable,
--        column_default
-- FROM   information_schema.columns
-- WHERE  table_schema = 'p11_service'
--   AND  table_name   = 'tickets'
-- ORDER  BY ordinal_position;

-- BEGIN;
-- SET LOCAL search_path TO p11_service, p11_catalog;

-- SELECT * FROM tickets;
-- SELECT * FROM products;

-- ROLLBACK;

-- SHOW search_path;

-- 1) priority = 4 нарушение CHECK (priority BETWEEN 1 AND 3)
-- INSERT INTO tickets (ticket_code, description, estimated_cost, priority)
-- VALUES ('T-04', 'Проверка', 100.00, 4);

-- 2) estimated_cost = 100000000.00 превышает numeric(10,2)
--    (8 цифр целой части = максимум 99999999.99)
-- INSERT INTO tickets (ticket_code, description, estimated_cost, priority)
-- VALUES ('T-05', 'Дорого', 100000000.00, 2);