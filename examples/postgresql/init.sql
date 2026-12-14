CREATE TABLE public.sample_items (
    id integer PRIMARY KEY,
    name text NOT NULL
);

INSERT INTO public.sample_items (id, name) VALUES (1, 'Example record');

CREATE ROLE demo_reader LOGIN PASSWORD 'demo-reader-only';
GRANT CONNECT ON DATABASE demo TO demo_reader;
GRANT USAGE ON SCHEMA public TO demo_reader;
GRANT SELECT ON public.sample_items TO demo_reader;
