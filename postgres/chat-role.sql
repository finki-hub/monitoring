-- Lets Grafana count people and questions in the database of the chat, without
-- names, e-mail addresses or messages. Safe to run again.
SELECT 'CREATE ROLE grafana LOGIN'
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'grafana') \gexec

ALTER ROLE grafana CONNECTION LIMIT 5 PASSWORD :'password';
ALTER ROLE grafana SET default_transaction_read_only = on;
ALTER ROLE grafana SET statement_timeout = '10s';

GRANT USAGE ON SCHEMA public TO grafana;
GRANT SELECT (id, user_id, created_at) ON chat_conversation TO grafana;
GRANT SELECT (id, conversation_id, role, metadata, created_at) ON chat_message TO grafana;
GRANT SELECT ON retrieval_gap TO grafana;
