--
-- PostgreSQL database dump
--

\restrict DKliXH4uTKLUT95paeB6DKfsBzFCc2sAYK4ogH8NXDMKhBA3ul2wb5hnTzba4dM

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: alias_names; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alias_names (
    alias_id bigint NOT NULL,
    ingredient_id bigint NOT NULL,
    alias_name text NOT NULL
);


--
-- Name: alias_names_alias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.alias_names ALTER COLUMN alias_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.alias_names_alias_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ingredients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ingredients (
    ingredient_id bigint NOT NULL,
    canonical_name text NOT NULL
);


--
-- Name: recipe_ingredient; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.recipe_ingredient (
    recipe_id bigint NOT NULL,
    ingredient_id bigint NOT NULL,
    raw_ingredient_name text NOT NULL,
    ingredient_attribute text
);


--
-- Name: recipes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.recipes (
    recipe_id bigint NOT NULL,
    recipe_title text NOT NULL,
    cuisine text,
    instructions text,
    total_time_minutes integer,
    ingredient_count integer,
    url text,
    image_url text
);


--
-- Name: ingredient_statistics; Type: MATERIALIZED VIEW; Schema: public; Owner: -
--

CREATE MATERIALIZED VIEW public.ingredient_statistics AS
 WITH total_recipes AS (
         SELECT count(*) AS total
           FROM public.recipes
        ), ingredient_frequency AS (
         SELECT recipe_ingredient.ingredient_id,
            count(DISTINCT recipe_ingredient.recipe_id) AS df
           FROM public.recipe_ingredient
          GROUP BY recipe_ingredient.ingredient_id
        )
 SELECT i.ingredient_id,
    i.canonical_name,
    COALESCE(f.df, (0)::bigint) AS document_frequency,
    (ln((((tr.total)::numeric + 1.0) / ((COALESCE(f.df, (0)::bigint))::numeric + 1.0))) + (1)::numeric) AS idf_weight
   FROM ((public.ingredients i
     LEFT JOIN ingredient_frequency f ON ((i.ingredient_id = f.ingredient_id)))
     CROSS JOIN total_recipes tr)
  WITH NO DATA;


--
-- Name: ingredients_ingredient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.ingredients ALTER COLUMN ingredient_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.ingredients_ingredient_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: recipes_recipe_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.recipes_recipe_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: recipes_recipe_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.recipes_recipe_id_seq OWNED BY public.recipes.recipe_id;


--
-- Name: recipes recipe_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recipes ALTER COLUMN recipe_id SET DEFAULT nextval('public.recipes_recipe_id_seq'::regclass);


--
-- Data for Name: alias_names; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alias_names (alias_id, ingredient_id, alias_name) FROM stdin;
1	1	indian cottage cheese
2	2	pyaaz
3	2	pyaz
4	3	tamatar
5	12	aloo
6	13	jeera
7	6	namak
8	7	cooking oil
9	5	haldi
10	20	poha
11	36	besan
12	32	brinjal
13	32	baingan
14	30	bhindi
15	30	lady finger
16	22	chana
17	22	garbanzo beans
18	34	rajma
19	26	matar
20	25	palak
21	48	methi
22	8	dhania leaves
23	8	cilantro
24	23	adrak
25	19	lahsun
26	45	curd
27	45	dahi
28	37	suji
29	37	rava
30	15	chawal
31	35	masoor dal
32	60	arhar dal
33	41	nariyal
34	16	rai
35	17	kadi patta
36	10	nimbu
37	4	hari mirch
38	4	green chili
39	33	gobi
40	29	patta gobi
41	27	gajar
42	43	chukandar
43	42	kaddu
44	44	kheera
45	21	groundnuts
46	50	doodh
47	57	chini
48	58	elaichi
49	11	kali mirch
50	47	atta
51	9	pudina
52	61	imli
53	62	moringa pod
54	31	dhania powder
55	46	ground cumin
\.


--
-- Data for Name: ingredients; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ingredients (ingredient_id, canonical_name) FROM stdin;
1	paneer
2	onion
3	tomato
4	green chilli
5	turmeric powder
6	salt
7	oil
8	coriander leaves
9	mint leaves
10	lemon
11	black pepper
12	potato
13	cumin seeds
14	roasted cumin powder
15	rice
16	mustard seeds
17	curry leaves
18	moong dal
19	garlic
20	flattened rice
21	peanuts
22	chickpeas
23	ginger
24	garam masala
25	spinach
26	green peas
27	carrot
28	green beans
29	cabbage
30	okra
31	coriander powder
32	eggplant
33	cauliflower
34	kidney beans
35	red lentils
36	gram flour
37	semolina
38	egg
39	chicken
40	mushroom
41	coconut
42	pumpkin
43	beetroot
44	cucumber
45	yogurt
46	cumin powder
47	whole wheat flour
48	fenugreek leaves
49	oats
50	milk
51	banana
52	cinnamon
53	raisins
54	almonds
55	cashews
56	pistachios
57	sugar
58	cardamom
59	ghee
60	toor dal
61	tamarind
62	drumstick
63	sambar powder
64	sesame seeds
\.


--
-- Data for Name: recipe_ingredient; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.recipe_ingredient (recipe_id, ingredient_id, raw_ingredient_name, ingredient_attribute) FROM stdin;
1	1	paneer	\N
1	2	chopped onion	chopped
1	3	tomato	\N
1	4	chopped green chilli	chopped
1	5	turmeric powder	\N
1	6	salt	\N
1	7	oil	\N
2	1	paneer	\N
2	2	chopped onion	chopped
2	3	tomato	\N
2	4	chopped green chilli	chopped
2	5	turmeric powder	\N
2	6	salt	\N
2	7	oil	\N
2	8	chopped coriander leaves	chopped
3	1	paneer	\N
3	2	chopped onion	chopped
3	3	tomato	\N
3	4	chopped green chilli	chopped
3	5	turmeric powder	\N
3	6	salt	\N
3	7	oil	\N
3	9	chopped mint leaves	chopped
4	1	paneer	\N
4	2	chopped onion	chopped
4	3	tomato	\N
4	4	chopped green chilli	chopped
4	5	turmeric powder	\N
4	6	salt	\N
4	7	oil	\N
4	10	lemon	\N
5	1	paneer	\N
5	2	chopped onion	chopped
5	3	tomato	\N
5	4	chopped green chilli	chopped
5	5	turmeric powder	\N
5	6	salt	\N
5	7	oil	\N
5	11	black pepper	\N
6	12	potato	\N
6	13	cumin seeds	\N
6	5	turmeric powder	\N
6	8	chopped coriander leaves	chopped
6	6	salt	\N
6	7	oil	\N
7	12	potato	\N
7	13	cumin seeds	\N
7	5	turmeric powder	\N
7	8	chopped coriander leaves	chopped
7	6	salt	\N
7	7	oil	\N
7	9	chopped mint leaves	chopped
8	12	potato	\N
8	13	cumin seeds	\N
8	5	turmeric powder	\N
8	8	chopped coriander leaves	chopped
8	6	salt	\N
8	7	oil	\N
8	10	lemon	\N
9	12	potato	\N
9	13	cumin seeds	\N
9	5	turmeric powder	\N
9	8	chopped coriander leaves	chopped
9	6	salt	\N
9	7	oil	\N
9	11	black pepper	\N
10	12	potato	\N
10	13	cumin seeds	\N
10	5	turmeric powder	\N
10	8	chopped coriander leaves	chopped
10	6	salt	\N
10	7	oil	\N
10	14	roasted cumin powder	\N
11	15	rice	\N
11	3	tomato	\N
11	2	chopped onion	chopped
11	16	mustard seeds	\N
11	17	curry leaves	\N
11	6	salt	\N
11	7	oil	\N
12	15	rice	\N
12	3	tomato	\N
12	2	chopped onion	chopped
12	16	mustard seeds	\N
12	17	curry leaves	\N
12	6	salt	\N
12	7	oil	\N
12	8	chopped coriander leaves	chopped
13	15	rice	\N
13	3	tomato	\N
13	2	chopped onion	chopped
13	16	mustard seeds	\N
13	17	curry leaves	\N
13	6	salt	\N
13	7	oil	\N
13	9	chopped mint leaves	chopped
14	15	rice	\N
14	3	tomato	\N
14	2	chopped onion	chopped
14	16	mustard seeds	\N
14	17	curry leaves	\N
14	6	salt	\N
14	7	oil	\N
14	10	lemon	\N
15	15	rice	\N
15	3	tomato	\N
15	2	chopped onion	chopped
15	16	mustard seeds	\N
15	17	curry leaves	\N
15	6	salt	\N
15	7	oil	\N
15	11	black pepper	\N
16	18	moong dal	\N
16	13	cumin seeds	\N
16	5	turmeric powder	\N
16	19	garlic	\N
16	6	salt	\N
16	7	oil	\N
17	18	moong dal	\N
17	13	cumin seeds	\N
17	5	turmeric powder	\N
17	19	garlic	\N
17	6	salt	\N
17	7	oil	\N
17	8	chopped coriander leaves	chopped
18	18	moong dal	\N
18	13	cumin seeds	\N
18	5	turmeric powder	\N
18	19	garlic	\N
18	6	salt	\N
18	7	oil	\N
18	9	chopped mint leaves	chopped
19	18	moong dal	\N
19	13	cumin seeds	\N
19	5	turmeric powder	\N
19	19	garlic	\N
19	6	salt	\N
19	7	oil	\N
19	10	lemon	\N
20	18	moong dal	\N
20	13	cumin seeds	\N
20	5	turmeric powder	\N
20	19	garlic	\N
20	6	salt	\N
20	7	oil	\N
20	11	black pepper	\N
21	20	flattened rice	\N
21	2	chopped onion	chopped
21	16	mustard seeds	\N
21	17	curry leaves	\N
21	21	peanuts	\N
21	10	lemon	\N
21	6	salt	\N
21	7	oil	\N
22	20	flattened rice	\N
22	2	chopped onion	chopped
22	16	mustard seeds	\N
22	17	curry leaves	\N
22	21	peanuts	\N
22	10	lemon	\N
22	6	salt	\N
22	7	oil	\N
22	8	chopped coriander leaves	chopped
23	20	flattened rice	\N
23	2	chopped onion	chopped
23	16	mustard seeds	\N
23	17	curry leaves	\N
23	21	peanuts	\N
23	10	lemon	\N
23	6	salt	\N
23	7	oil	\N
23	9	chopped mint leaves	chopped
24	20	flattened rice	\N
24	2	chopped onion	chopped
24	16	mustard seeds	\N
24	17	curry leaves	\N
24	21	peanuts	\N
24	10	lemon	\N
24	6	salt	\N
24	7	oil	\N
24	11	black pepper	\N
25	20	flattened rice	\N
25	2	chopped onion	chopped
25	16	mustard seeds	\N
25	17	curry leaves	\N
25	21	peanuts	\N
25	10	lemon	\N
25	6	salt	\N
25	7	oil	\N
25	14	roasted cumin powder	\N
26	22	chickpeas	\N
26	2	chopped onion	chopped
26	3	tomato	\N
26	23	ginger	\N
26	24	garam masala	\N
26	6	salt	\N
26	7	oil	\N
27	22	chickpeas	\N
27	2	chopped onion	chopped
27	3	tomato	\N
27	23	ginger	\N
27	24	garam masala	\N
27	6	salt	\N
27	7	oil	\N
27	8	chopped coriander leaves	chopped
28	22	chickpeas	\N
28	2	chopped onion	chopped
28	3	tomato	\N
28	23	ginger	\N
28	24	garam masala	\N
28	6	salt	\N
28	7	oil	\N
28	9	chopped mint leaves	chopped
29	22	chickpeas	\N
29	2	chopped onion	chopped
29	3	tomato	\N
29	23	ginger	\N
29	24	garam masala	\N
29	6	salt	\N
29	7	oil	\N
29	10	lemon	\N
30	22	chickpeas	\N
30	2	chopped onion	chopped
30	3	tomato	\N
30	23	ginger	\N
30	24	garam masala	\N
30	6	salt	\N
30	7	oil	\N
30	11	black pepper	\N
31	25	spinach	\N
31	1	paneer	\N
31	19	garlic	\N
31	2	chopped onion	chopped
31	13	cumin seeds	\N
31	6	salt	\N
31	7	oil	\N
32	25	spinach	\N
32	1	paneer	\N
32	19	garlic	\N
32	2	chopped onion	chopped
32	13	cumin seeds	\N
32	6	salt	\N
32	7	oil	\N
32	8	chopped coriander leaves	chopped
33	25	spinach	\N
33	1	paneer	\N
33	19	garlic	\N
33	2	chopped onion	chopped
33	13	cumin seeds	\N
33	6	salt	\N
33	7	oil	\N
33	9	chopped mint leaves	chopped
34	25	spinach	\N
34	1	paneer	\N
34	19	garlic	\N
34	2	chopped onion	chopped
34	13	cumin seeds	\N
34	6	salt	\N
34	7	oil	\N
34	10	lemon	\N
35	25	spinach	\N
35	1	paneer	\N
35	19	garlic	\N
35	2	chopped onion	chopped
35	13	cumin seeds	\N
35	6	salt	\N
35	7	oil	\N
35	11	black pepper	\N
36	1	paneer	\N
36	26	green peas	\N
36	3	tomato	\N
36	2	chopped onion	chopped
36	24	garam masala	\N
36	6	salt	\N
36	7	oil	\N
37	1	paneer	\N
37	26	green peas	\N
37	3	tomato	\N
37	2	chopped onion	chopped
37	24	garam masala	\N
37	6	salt	\N
37	7	oil	\N
37	8	chopped coriander leaves	chopped
38	1	paneer	\N
38	26	green peas	\N
38	3	tomato	\N
38	2	chopped onion	chopped
38	24	garam masala	\N
38	6	salt	\N
38	7	oil	\N
38	9	chopped mint leaves	chopped
39	1	paneer	\N
39	26	green peas	\N
39	3	tomato	\N
39	2	chopped onion	chopped
39	24	garam masala	\N
39	6	salt	\N
39	7	oil	\N
39	10	lemon	\N
40	1	paneer	\N
40	26	green peas	\N
40	3	tomato	\N
40	2	chopped onion	chopped
40	24	garam masala	\N
40	6	salt	\N
40	7	oil	\N
40	11	black pepper	\N
41	15	rice	\N
41	27	carrot	\N
41	26	green peas	\N
41	28	green beans	\N
41	13	cumin seeds	\N
41	6	salt	\N
41	7	oil	\N
42	15	rice	\N
42	27	carrot	\N
42	26	green peas	\N
42	28	green beans	\N
42	13	cumin seeds	\N
42	6	salt	\N
42	7	oil	\N
42	8	chopped coriander leaves	chopped
43	15	rice	\N
43	27	carrot	\N
43	26	green peas	\N
43	28	green beans	\N
43	13	cumin seeds	\N
43	6	salt	\N
43	7	oil	\N
43	9	chopped mint leaves	chopped
44	15	rice	\N
44	27	carrot	\N
44	26	green peas	\N
44	28	green beans	\N
44	13	cumin seeds	\N
44	6	salt	\N
44	7	oil	\N
44	10	lemon	\N
45	15	rice	\N
45	27	carrot	\N
45	26	green peas	\N
45	28	green beans	\N
45	13	cumin seeds	\N
45	6	salt	\N
45	7	oil	\N
45	11	black pepper	\N
46	15	rice	\N
46	10	lemon	\N
46	16	mustard seeds	\N
46	17	curry leaves	\N
46	21	peanuts	\N
46	6	salt	\N
46	7	oil	\N
47	15	rice	\N
47	10	lemon	\N
47	16	mustard seeds	\N
47	17	curry leaves	\N
47	21	peanuts	\N
47	6	salt	\N
47	7	oil	\N
47	8	chopped coriander leaves	chopped
48	15	rice	\N
48	10	lemon	\N
48	16	mustard seeds	\N
48	17	curry leaves	\N
48	21	peanuts	\N
48	6	salt	\N
48	7	oil	\N
48	9	chopped mint leaves	chopped
49	15	rice	\N
49	10	lemon	\N
49	16	mustard seeds	\N
49	17	curry leaves	\N
49	21	peanuts	\N
49	6	salt	\N
49	7	oil	\N
49	11	black pepper	\N
50	15	rice	\N
50	10	lemon	\N
50	16	mustard seeds	\N
50	17	curry leaves	\N
50	21	peanuts	\N
50	6	salt	\N
50	7	oil	\N
50	14	roasted cumin powder	\N
51	29	cabbage	\N
51	16	mustard seeds	\N
51	17	curry leaves	\N
51	5	turmeric powder	\N
51	6	salt	\N
51	7	oil	\N
52	29	cabbage	\N
52	16	mustard seeds	\N
52	17	curry leaves	\N
52	5	turmeric powder	\N
52	6	salt	\N
52	7	oil	\N
52	8	chopped coriander leaves	chopped
53	29	cabbage	\N
53	16	mustard seeds	\N
53	17	curry leaves	\N
53	5	turmeric powder	\N
53	6	salt	\N
53	7	oil	\N
53	9	chopped mint leaves	chopped
54	29	cabbage	\N
54	16	mustard seeds	\N
54	17	curry leaves	\N
54	5	turmeric powder	\N
54	6	salt	\N
54	7	oil	\N
54	10	lemon	\N
55	29	cabbage	\N
55	16	mustard seeds	\N
55	17	curry leaves	\N
55	5	turmeric powder	\N
55	6	salt	\N
55	7	oil	\N
55	11	black pepper	\N
56	30	okra	\N
56	2	chopped onion	chopped
56	3	tomato	\N
56	13	cumin seeds	\N
56	31	coriander powder	\N
56	6	salt	\N
56	7	oil	\N
57	30	okra	\N
57	2	chopped onion	chopped
57	3	tomato	\N
57	13	cumin seeds	\N
57	31	coriander powder	\N
57	6	salt	\N
57	7	oil	\N
57	8	chopped coriander leaves	chopped
58	30	okra	\N
58	2	chopped onion	chopped
58	3	tomato	\N
58	13	cumin seeds	\N
58	31	coriander powder	\N
58	6	salt	\N
58	7	oil	\N
58	9	chopped mint leaves	chopped
59	30	okra	\N
59	2	chopped onion	chopped
59	3	tomato	\N
59	13	cumin seeds	\N
59	31	coriander powder	\N
59	6	salt	\N
59	7	oil	\N
59	10	lemon	\N
60	30	okra	\N
60	2	chopped onion	chopped
60	3	tomato	\N
60	13	cumin seeds	\N
60	31	coriander powder	\N
60	6	salt	\N
60	7	oil	\N
60	11	black pepper	\N
61	32	eggplant	\N
61	2	chopped onion	chopped
61	3	tomato	\N
61	19	garlic	\N
61	4	chopped green chilli	chopped
61	6	salt	\N
61	7	oil	\N
62	32	eggplant	\N
62	2	chopped onion	chopped
62	3	tomato	\N
62	19	garlic	\N
62	4	chopped green chilli	chopped
62	6	salt	\N
62	7	oil	\N
62	8	chopped coriander leaves	chopped
63	32	eggplant	\N
63	2	chopped onion	chopped
63	3	tomato	\N
63	19	garlic	\N
63	4	chopped green chilli	chopped
63	6	salt	\N
63	7	oil	\N
63	9	chopped mint leaves	chopped
64	32	eggplant	\N
64	2	chopped onion	chopped
64	3	tomato	\N
64	19	garlic	\N
64	4	chopped green chilli	chopped
64	6	salt	\N
64	7	oil	\N
64	10	lemon	\N
65	32	eggplant	\N
65	2	chopped onion	chopped
65	3	tomato	\N
65	19	garlic	\N
65	4	chopped green chilli	chopped
65	6	salt	\N
65	7	oil	\N
65	11	black pepper	\N
66	33	cauliflower	\N
66	2	chopped onion	chopped
66	3	tomato	\N
66	5	turmeric powder	\N
66	31	coriander powder	\N
66	6	salt	\N
66	7	oil	\N
67	33	cauliflower	\N
67	2	chopped onion	chopped
67	3	tomato	\N
67	5	turmeric powder	\N
67	31	coriander powder	\N
67	6	salt	\N
67	7	oil	\N
67	8	chopped coriander leaves	chopped
68	33	cauliflower	\N
68	2	chopped onion	chopped
68	3	tomato	\N
68	5	turmeric powder	\N
68	31	coriander powder	\N
68	6	salt	\N
68	7	oil	\N
68	9	chopped mint leaves	chopped
69	33	cauliflower	\N
69	2	chopped onion	chopped
69	3	tomato	\N
69	5	turmeric powder	\N
69	31	coriander powder	\N
69	6	salt	\N
69	7	oil	\N
69	10	lemon	\N
70	33	cauliflower	\N
70	2	chopped onion	chopped
70	3	tomato	\N
70	5	turmeric powder	\N
70	31	coriander powder	\N
70	6	salt	\N
70	7	oil	\N
70	11	black pepper	\N
71	34	kidney beans	\N
71	2	chopped onion	chopped
71	3	tomato	\N
71	23	ginger	\N
71	24	garam masala	\N
71	6	salt	\N
71	7	oil	\N
72	34	kidney beans	\N
72	2	chopped onion	chopped
72	3	tomato	\N
72	23	ginger	\N
72	24	garam masala	\N
72	6	salt	\N
72	7	oil	\N
72	8	chopped coriander leaves	chopped
73	34	kidney beans	\N
73	2	chopped onion	chopped
73	3	tomato	\N
73	23	ginger	\N
73	24	garam masala	\N
73	6	salt	\N
73	7	oil	\N
73	9	chopped mint leaves	chopped
74	34	kidney beans	\N
74	2	chopped onion	chopped
74	3	tomato	\N
74	23	ginger	\N
74	24	garam masala	\N
74	6	salt	\N
74	7	oil	\N
74	10	lemon	\N
75	34	kidney beans	\N
75	2	chopped onion	chopped
75	3	tomato	\N
75	23	ginger	\N
75	24	garam masala	\N
75	6	salt	\N
75	7	oil	\N
75	11	black pepper	\N
76	35	red lentils	\N
76	3	tomato	\N
76	19	garlic	\N
76	13	cumin seeds	\N
76	5	turmeric powder	\N
76	6	salt	\N
76	7	oil	\N
77	35	red lentils	\N
77	3	tomato	\N
77	19	garlic	\N
77	13	cumin seeds	\N
77	5	turmeric powder	\N
77	6	salt	\N
77	7	oil	\N
77	8	chopped coriander leaves	chopped
78	35	red lentils	\N
78	3	tomato	\N
78	19	garlic	\N
78	13	cumin seeds	\N
78	5	turmeric powder	\N
78	6	salt	\N
78	7	oil	\N
78	9	chopped mint leaves	chopped
79	35	red lentils	\N
79	3	tomato	\N
79	19	garlic	\N
79	13	cumin seeds	\N
79	5	turmeric powder	\N
79	6	salt	\N
79	7	oil	\N
79	10	lemon	\N
80	35	red lentils	\N
80	3	tomato	\N
80	19	garlic	\N
80	13	cumin seeds	\N
80	5	turmeric powder	\N
80	6	salt	\N
80	7	oil	\N
80	11	black pepper	\N
81	36	gram flour	\N
81	2	chopped onion	chopped
81	4	chopped green chilli	chopped
81	8	chopped coriander leaves	chopped
81	6	salt	\N
81	7	oil	\N
82	36	gram flour	\N
82	2	chopped onion	chopped
82	4	chopped green chilli	chopped
82	8	chopped coriander leaves	chopped
82	6	salt	\N
82	7	oil	\N
82	9	chopped mint leaves	chopped
83	36	gram flour	\N
83	2	chopped onion	chopped
83	4	chopped green chilli	chopped
83	8	chopped coriander leaves	chopped
83	6	salt	\N
83	7	oil	\N
83	10	lemon	\N
84	36	gram flour	\N
84	2	chopped onion	chopped
84	4	chopped green chilli	chopped
84	8	chopped coriander leaves	chopped
84	6	salt	\N
84	7	oil	\N
84	11	black pepper	\N
85	36	gram flour	\N
85	2	chopped onion	chopped
85	4	chopped green chilli	chopped
85	8	chopped coriander leaves	chopped
85	6	salt	\N
85	7	oil	\N
85	14	roasted cumin powder	\N
86	37	semolina	\N
86	2	chopped onion	chopped
86	16	mustard seeds	\N
86	17	curry leaves	\N
86	23	ginger	\N
86	6	salt	\N
86	7	oil	\N
87	37	semolina	\N
87	2	chopped onion	chopped
87	16	mustard seeds	\N
87	17	curry leaves	\N
87	23	ginger	\N
87	6	salt	\N
87	7	oil	\N
87	8	chopped coriander leaves	chopped
88	37	semolina	\N
88	2	chopped onion	chopped
88	16	mustard seeds	\N
88	17	curry leaves	\N
88	23	ginger	\N
88	6	salt	\N
88	7	oil	\N
88	9	chopped mint leaves	chopped
89	37	semolina	\N
89	2	chopped onion	chopped
89	16	mustard seeds	\N
89	17	curry leaves	\N
89	23	ginger	\N
89	6	salt	\N
89	7	oil	\N
89	10	lemon	\N
90	37	semolina	\N
90	2	chopped onion	chopped
90	16	mustard seeds	\N
90	17	curry leaves	\N
90	23	ginger	\N
90	6	salt	\N
90	7	oil	\N
90	11	black pepper	\N
91	38	egg	\N
91	2	chopped onion	chopped
91	3	tomato	\N
91	4	chopped green chilli	chopped
91	5	turmeric powder	\N
91	6	salt	\N
91	7	oil	\N
92	38	egg	\N
92	2	chopped onion	chopped
92	3	tomato	\N
92	4	chopped green chilli	chopped
92	5	turmeric powder	\N
92	6	salt	\N
92	7	oil	\N
92	8	chopped coriander leaves	chopped
93	38	egg	\N
93	2	chopped onion	chopped
93	3	tomato	\N
93	4	chopped green chilli	chopped
93	5	turmeric powder	\N
93	6	salt	\N
93	7	oil	\N
93	9	chopped mint leaves	chopped
94	38	egg	\N
94	2	chopped onion	chopped
94	3	tomato	\N
94	4	chopped green chilli	chopped
94	5	turmeric powder	\N
94	6	salt	\N
94	7	oil	\N
94	10	lemon	\N
95	38	egg	\N
95	2	chopped onion	chopped
95	3	tomato	\N
95	4	chopped green chilli	chopped
95	5	turmeric powder	\N
95	6	salt	\N
95	7	oil	\N
95	11	black pepper	\N
96	39	chicken	\N
96	2	chopped onion	chopped
96	3	tomato	\N
96	23	ginger	\N
96	19	garlic	\N
96	24	garam masala	\N
96	6	salt	\N
96	7	oil	\N
97	39	chicken	\N
97	2	chopped onion	chopped
97	3	tomato	\N
97	23	ginger	\N
97	19	garlic	\N
97	24	garam masala	\N
97	6	salt	\N
97	7	oil	\N
97	8	chopped coriander leaves	chopped
98	39	chicken	\N
98	2	chopped onion	chopped
98	3	tomato	\N
98	23	ginger	\N
98	19	garlic	\N
98	24	garam masala	\N
98	6	salt	\N
98	7	oil	\N
98	9	chopped mint leaves	chopped
99	39	chicken	\N
99	2	chopped onion	chopped
99	3	tomato	\N
99	23	ginger	\N
99	19	garlic	\N
99	24	garam masala	\N
99	6	salt	\N
99	7	oil	\N
99	10	lemon	\N
100	39	chicken	\N
100	2	chopped onion	chopped
100	3	tomato	\N
100	23	ginger	\N
100	19	garlic	\N
100	24	garam masala	\N
100	6	salt	\N
100	7	oil	\N
100	11	black pepper	\N
101	40	mushroom	\N
101	2	chopped onion	chopped
101	3	tomato	\N
101	19	garlic	\N
101	31	coriander powder	\N
101	6	salt	\N
101	7	oil	\N
102	40	mushroom	\N
102	2	chopped onion	chopped
102	3	tomato	\N
102	19	garlic	\N
102	31	coriander powder	\N
102	6	salt	\N
102	7	oil	\N
102	8	chopped coriander leaves	chopped
103	40	mushroom	\N
103	2	chopped onion	chopped
103	3	tomato	\N
103	19	garlic	\N
103	31	coriander powder	\N
103	6	salt	\N
103	7	oil	\N
103	9	chopped mint leaves	chopped
104	40	mushroom	\N
104	2	chopped onion	chopped
104	3	tomato	\N
104	19	garlic	\N
104	31	coriander powder	\N
104	6	salt	\N
104	7	oil	\N
104	10	lemon	\N
105	40	mushroom	\N
105	2	chopped onion	chopped
105	3	tomato	\N
105	19	garlic	\N
105	31	coriander powder	\N
105	6	salt	\N
105	7	oil	\N
105	11	black pepper	\N
106	27	carrot	\N
106	41	grated coconut	grated
106	16	mustard seeds	\N
106	17	curry leaves	\N
106	6	salt	\N
106	7	oil	\N
107	27	carrot	\N
107	41	grated coconut	grated
107	16	mustard seeds	\N
107	17	curry leaves	\N
107	6	salt	\N
107	7	oil	\N
107	8	chopped coriander leaves	chopped
108	27	carrot	\N
108	41	grated coconut	grated
108	16	mustard seeds	\N
108	17	curry leaves	\N
108	6	salt	\N
108	7	oil	\N
108	9	chopped mint leaves	chopped
109	27	carrot	\N
109	41	grated coconut	grated
109	16	mustard seeds	\N
109	17	curry leaves	\N
109	6	salt	\N
109	7	oil	\N
109	10	lemon	\N
110	27	carrot	\N
110	41	grated coconut	grated
110	16	mustard seeds	\N
110	17	curry leaves	\N
110	6	salt	\N
110	7	oil	\N
110	11	black pepper	\N
111	28	green beans	\N
111	41	grated coconut	grated
111	16	mustard seeds	\N
111	17	curry leaves	\N
111	6	salt	\N
111	7	oil	\N
112	28	green beans	\N
112	41	grated coconut	grated
112	16	mustard seeds	\N
112	17	curry leaves	\N
112	6	salt	\N
112	7	oil	\N
112	8	chopped coriander leaves	chopped
113	28	green beans	\N
113	41	grated coconut	grated
113	16	mustard seeds	\N
113	17	curry leaves	\N
113	6	salt	\N
113	7	oil	\N
113	9	chopped mint leaves	chopped
114	28	green beans	\N
114	41	grated coconut	grated
114	16	mustard seeds	\N
114	17	curry leaves	\N
114	6	salt	\N
114	7	oil	\N
114	10	lemon	\N
115	28	green beans	\N
115	41	grated coconut	grated
115	16	mustard seeds	\N
115	17	curry leaves	\N
115	6	salt	\N
115	7	oil	\N
115	11	black pepper	\N
116	42	pumpkin	\N
116	13	cumin seeds	\N
116	5	turmeric powder	\N
116	23	ginger	\N
116	6	salt	\N
116	7	oil	\N
117	42	pumpkin	\N
117	13	cumin seeds	\N
117	5	turmeric powder	\N
117	23	ginger	\N
117	6	salt	\N
117	7	oil	\N
117	8	chopped coriander leaves	chopped
118	42	pumpkin	\N
118	13	cumin seeds	\N
118	5	turmeric powder	\N
118	23	ginger	\N
118	6	salt	\N
118	7	oil	\N
118	9	chopped mint leaves	chopped
119	42	pumpkin	\N
119	13	cumin seeds	\N
119	5	turmeric powder	\N
119	23	ginger	\N
119	6	salt	\N
119	7	oil	\N
119	10	lemon	\N
120	42	pumpkin	\N
120	13	cumin seeds	\N
120	5	turmeric powder	\N
120	23	ginger	\N
120	6	salt	\N
120	7	oil	\N
120	11	black pepper	\N
121	43	beetroot	\N
121	16	mustard seeds	\N
121	17	curry leaves	\N
121	41	grated coconut	grated
121	6	salt	\N
121	7	oil	\N
122	43	beetroot	\N
122	16	mustard seeds	\N
122	17	curry leaves	\N
122	41	grated coconut	grated
122	6	salt	\N
122	7	oil	\N
122	8	chopped coriander leaves	chopped
123	43	beetroot	\N
123	16	mustard seeds	\N
123	17	curry leaves	\N
123	41	grated coconut	grated
123	6	salt	\N
123	7	oil	\N
123	9	chopped mint leaves	chopped
124	43	beetroot	\N
124	16	mustard seeds	\N
124	17	curry leaves	\N
124	41	grated coconut	grated
124	6	salt	\N
124	7	oil	\N
124	10	lemon	\N
125	43	beetroot	\N
125	16	mustard seeds	\N
125	17	curry leaves	\N
125	41	grated coconut	grated
125	6	salt	\N
125	7	oil	\N
125	11	black pepper	\N
126	44	cucumber	\N
126	45	yogurt	\N
126	46	cumin powder	\N
126	8	chopped coriander leaves	chopped
126	6	salt	\N
127	44	cucumber	\N
127	45	yogurt	\N
127	46	cumin powder	\N
127	8	chopped coriander leaves	chopped
127	6	salt	\N
127	9	chopped mint leaves	chopped
128	44	cucumber	\N
128	45	yogurt	\N
128	46	cumin powder	\N
128	8	chopped coriander leaves	chopped
128	6	salt	\N
128	10	lemon	\N
129	44	cucumber	\N
129	45	yogurt	\N
129	46	cumin powder	\N
129	8	chopped coriander leaves	chopped
129	6	salt	\N
129	11	black pepper	\N
130	44	cucumber	\N
130	45	yogurt	\N
130	46	cumin powder	\N
130	8	chopped coriander leaves	chopped
130	6	salt	\N
130	14	roasted cumin powder	\N
131	22	chickpeas	\N
131	44	cucumber	\N
131	3	tomato	\N
131	2	chopped onion	chopped
131	10	lemon	\N
131	6	salt	\N
132	22	chickpeas	\N
132	44	cucumber	\N
132	3	tomato	\N
132	2	chopped onion	chopped
132	10	lemon	\N
132	6	salt	\N
132	8	chopped coriander leaves	chopped
133	22	chickpeas	\N
133	44	cucumber	\N
133	3	tomato	\N
133	2	chopped onion	chopped
133	10	lemon	\N
133	6	salt	\N
133	9	chopped mint leaves	chopped
134	22	chickpeas	\N
134	44	cucumber	\N
134	3	tomato	\N
134	2	chopped onion	chopped
134	10	lemon	\N
134	6	salt	\N
134	11	black pepper	\N
135	22	chickpeas	\N
135	44	cucumber	\N
135	3	tomato	\N
135	2	chopped onion	chopped
135	10	lemon	\N
135	6	salt	\N
135	14	roasted cumin powder	\N
136	3	tomato	\N
136	27	carrot	\N
136	19	garlic	\N
136	11	black pepper	\N
136	6	salt	\N
137	3	tomato	\N
137	27	carrot	\N
137	19	garlic	\N
137	11	black pepper	\N
137	6	salt	\N
137	8	chopped coriander leaves	chopped
138	3	tomato	\N
138	27	carrot	\N
138	19	garlic	\N
138	11	black pepper	\N
138	6	salt	\N
138	9	chopped mint leaves	chopped
139	3	tomato	\N
139	27	carrot	\N
139	19	garlic	\N
139	11	black pepper	\N
139	6	salt	\N
139	10	lemon	\N
140	3	tomato	\N
140	27	carrot	\N
140	19	garlic	\N
140	11	black pepper	\N
140	6	salt	\N
140	14	roasted cumin powder	\N
141	25	spinach	\N
141	12	potato	\N
141	19	garlic	\N
141	11	black pepper	\N
141	6	salt	\N
142	25	spinach	\N
142	12	potato	\N
142	19	garlic	\N
142	11	black pepper	\N
142	6	salt	\N
142	8	chopped coriander leaves	chopped
143	25	spinach	\N
143	12	potato	\N
143	19	garlic	\N
143	11	black pepper	\N
143	6	salt	\N
143	9	chopped mint leaves	chopped
144	25	spinach	\N
144	12	potato	\N
144	19	garlic	\N
144	11	black pepper	\N
144	6	salt	\N
144	10	lemon	\N
145	25	spinach	\N
145	12	potato	\N
145	19	garlic	\N
145	11	black pepper	\N
145	6	salt	\N
145	14	roasted cumin powder	\N
146	47	whole wheat flour	\N
146	12	potato	\N
146	46	cumin powder	\N
146	8	chopped coriander leaves	chopped
146	6	salt	\N
146	7	oil	\N
147	47	whole wheat flour	\N
147	12	potato	\N
147	46	cumin powder	\N
147	8	chopped coriander leaves	chopped
147	6	salt	\N
147	7	oil	\N
147	9	chopped mint leaves	chopped
148	47	whole wheat flour	\N
148	12	potato	\N
148	46	cumin powder	\N
148	8	chopped coriander leaves	chopped
148	6	salt	\N
148	7	oil	\N
148	10	lemon	\N
149	47	whole wheat flour	\N
149	12	potato	\N
149	46	cumin powder	\N
149	8	chopped coriander leaves	chopped
149	6	salt	\N
149	7	oil	\N
149	11	black pepper	\N
150	47	whole wheat flour	\N
150	12	potato	\N
150	46	cumin powder	\N
150	8	chopped coriander leaves	chopped
150	6	salt	\N
150	7	oil	\N
150	14	roasted cumin powder	\N
151	47	whole wheat flour	\N
151	48	fenugreek leaves	\N
151	13	cumin seeds	\N
151	4	chopped green chilli	chopped
151	6	salt	\N
151	7	oil	\N
152	47	whole wheat flour	\N
152	48	fenugreek leaves	\N
152	13	cumin seeds	\N
152	4	chopped green chilli	chopped
152	6	salt	\N
152	7	oil	\N
180	58	cardamom	\N
152	8	chopped coriander leaves	chopped
153	47	whole wheat flour	\N
153	48	fenugreek leaves	\N
153	13	cumin seeds	\N
153	4	chopped green chilli	chopped
153	6	salt	\N
153	7	oil	\N
153	9	chopped mint leaves	chopped
154	47	whole wheat flour	\N
154	48	fenugreek leaves	\N
154	13	cumin seeds	\N
154	4	chopped green chilli	chopped
154	6	salt	\N
154	7	oil	\N
154	10	lemon	\N
155	47	whole wheat flour	\N
155	48	fenugreek leaves	\N
155	13	cumin seeds	\N
155	4	chopped green chilli	chopped
155	6	salt	\N
155	7	oil	\N
155	11	black pepper	\N
156	49	oats	\N
156	50	milk	\N
156	51	banana	\N
156	52	cinnamon	\N
157	49	oats	\N
157	50	milk	\N
157	51	banana	\N
157	52	cinnamon	\N
157	53	raisins	\N
158	49	oats	\N
158	50	milk	\N
158	51	banana	\N
158	52	cinnamon	\N
158	54	almonds	\N
159	49	oats	\N
159	50	milk	\N
159	51	banana	\N
159	52	cinnamon	\N
159	55	cashews	\N
160	49	oats	\N
160	50	milk	\N
160	51	banana	\N
160	52	cinnamon	\N
160	56	pistachios	\N
161	15	rice	\N
161	50	milk	\N
161	57	sugar	\N
161	58	cardamom	\N
162	15	rice	\N
162	50	milk	\N
162	57	sugar	\N
162	58	cardamom	\N
162	53	raisins	\N
163	15	rice	\N
163	50	milk	\N
163	57	sugar	\N
163	58	cardamom	\N
163	54	almonds	\N
164	15	rice	\N
164	50	milk	\N
164	57	sugar	\N
164	58	cardamom	\N
164	55	cashews	\N
165	15	rice	\N
165	50	milk	\N
165	57	sugar	\N
165	58	cardamom	\N
165	56	pistachios	\N
166	37	semolina	\N
166	59	ghee	\N
166	57	sugar	\N
166	58	cardamom	\N
167	37	semolina	\N
167	59	ghee	\N
167	57	sugar	\N
167	58	cardamom	\N
167	53	raisins	\N
168	37	semolina	\N
168	59	ghee	\N
168	57	sugar	\N
168	58	cardamom	\N
168	54	almonds	\N
169	37	semolina	\N
169	59	ghee	\N
169	57	sugar	\N
169	58	cardamom	\N
169	55	cashews	\N
170	37	semolina	\N
170	59	ghee	\N
170	57	sugar	\N
170	58	cardamom	\N
170	56	pistachios	\N
171	27	carrot	\N
171	50	milk	\N
171	59	ghee	\N
171	57	sugar	\N
171	58	cardamom	\N
172	27	carrot	\N
172	50	milk	\N
172	59	ghee	\N
172	57	sugar	\N
172	58	cardamom	\N
172	53	raisins	\N
173	27	carrot	\N
173	50	milk	\N
173	59	ghee	\N
173	57	sugar	\N
173	58	cardamom	\N
173	54	almonds	\N
174	27	carrot	\N
174	50	milk	\N
174	59	ghee	\N
174	57	sugar	\N
174	58	cardamom	\N
174	55	cashews	\N
175	27	carrot	\N
175	50	milk	\N
175	59	ghee	\N
175	57	sugar	\N
175	58	cardamom	\N
175	56	pistachios	\N
176	41	grated coconut	grated
176	50	milk	\N
176	57	sugar	\N
176	58	cardamom	\N
177	41	grated coconut	grated
177	50	milk	\N
177	57	sugar	\N
177	58	cardamom	\N
177	53	raisins	\N
178	41	grated coconut	grated
178	50	milk	\N
178	57	sugar	\N
178	58	cardamom	\N
178	54	almonds	\N
179	41	grated coconut	grated
179	50	milk	\N
179	57	sugar	\N
179	58	cardamom	\N
179	55	cashews	\N
180	41	grated coconut	grated
180	50	milk	\N
180	57	sugar	\N
180	56	pistachios	\N
181	60	toor dal	\N
181	61	tamarind	\N
181	27	carrot	\N
181	62	drumstick	\N
181	16	mustard seeds	\N
181	63	sambar powder	\N
181	6	salt	\N
181	7	oil	\N
182	60	toor dal	\N
182	61	tamarind	\N
182	27	carrot	\N
182	62	drumstick	\N
182	16	mustard seeds	\N
182	63	sambar powder	\N
182	6	salt	\N
182	7	oil	\N
182	8	chopped coriander leaves	chopped
183	60	toor dal	\N
183	61	tamarind	\N
183	27	carrot	\N
183	62	drumstick	\N
183	16	mustard seeds	\N
183	63	sambar powder	\N
183	6	salt	\N
183	7	oil	\N
183	9	chopped mint leaves	chopped
184	60	toor dal	\N
184	61	tamarind	\N
184	27	carrot	\N
184	62	drumstick	\N
184	16	mustard seeds	\N
184	63	sambar powder	\N
184	6	salt	\N
184	7	oil	\N
184	10	lemon	\N
185	60	toor dal	\N
185	61	tamarind	\N
185	27	carrot	\N
185	62	drumstick	\N
185	16	mustard seeds	\N
185	63	sambar powder	\N
185	6	salt	\N
185	7	oil	\N
185	11	black pepper	\N
186	15	rice	\N
186	45	yogurt	\N
186	16	mustard seeds	\N
186	17	curry leaves	\N
186	23	ginger	\N
186	6	salt	\N
186	7	oil	\N
187	15	rice	\N
187	45	yogurt	\N
187	16	mustard seeds	\N
187	17	curry leaves	\N
187	23	ginger	\N
187	6	salt	\N
187	7	oil	\N
187	8	chopped coriander leaves	chopped
188	15	rice	\N
188	45	yogurt	\N
188	16	mustard seeds	\N
188	17	curry leaves	\N
188	23	ginger	\N
188	6	salt	\N
188	7	oil	\N
188	9	chopped mint leaves	chopped
189	15	rice	\N
189	45	yogurt	\N
189	16	mustard seeds	\N
189	17	curry leaves	\N
189	23	ginger	\N
189	6	salt	\N
189	7	oil	\N
189	10	lemon	\N
190	15	rice	\N
190	45	yogurt	\N
190	16	mustard seeds	\N
190	17	curry leaves	\N
190	23	ginger	\N
190	6	salt	\N
190	7	oil	\N
190	11	black pepper	\N
191	21	peanuts	\N
191	19	garlic	\N
191	4	chopped green chilli	chopped
191	61	tamarind	\N
191	6	salt	\N
192	21	peanuts	\N
192	19	garlic	\N
192	4	chopped green chilli	chopped
192	61	tamarind	\N
192	6	salt	\N
192	8	chopped coriander leaves	chopped
193	21	peanuts	\N
193	19	garlic	\N
193	4	chopped green chilli	chopped
193	61	tamarind	\N
193	6	salt	\N
193	9	chopped mint leaves	chopped
194	21	peanuts	\N
194	19	garlic	\N
194	4	chopped green chilli	chopped
194	61	tamarind	\N
194	6	salt	\N
194	10	lemon	\N
195	21	peanuts	\N
195	19	garlic	\N
195	4	chopped green chilli	chopped
195	61	tamarind	\N
195	6	salt	\N
195	11	black pepper	\N
196	9	chopped mint leaves	chopped
196	8	chopped coriander leaves	chopped
196	4	chopped green chilli	chopped
196	10	lemon	\N
196	6	salt	\N
197	9	chopped mint leaves	chopped
197	8	chopped coriander leaves	chopped
197	4	chopped green chilli	chopped
197	10	lemon	\N
197	6	salt	\N
197	11	black pepper	\N
198	9	chopped mint leaves	chopped
198	8	chopped coriander leaves	chopped
198	4	chopped green chilli	chopped
198	10	lemon	\N
198	6	salt	\N
198	14	roasted cumin powder	\N
199	9	chopped mint leaves	chopped
199	8	chopped coriander leaves	chopped
199	4	chopped green chilli	chopped
199	10	lemon	\N
199	6	salt	\N
199	64	sesame seeds	\N
\.


--
-- Data for Name: recipes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.recipes (recipe_id, recipe_title, cuisine, instructions, total_time_minutes, ingredient_count, url, image_url) FROM stdin;
1	Paneer bhurji	Indian	Crumble paneer. Soften chopped onion and chilli in oil, add tomato and turmeric, then stir in paneer and cook until hot. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
2	Paneer bhurji with coriander leaves	Indian	Crumble paneer. Soften chopped onion and chilli in oil, add tomato and turmeric, then stir in paneer and cook until hot. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
3	Paneer bhurji with mint leaves	Indian	Crumble paneer. Soften chopped onion and chilli in oil, add tomato and turmeric, then stir in paneer and cook until hot. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
4	Paneer bhurji with lemon	Indian	Crumble paneer. Soften chopped onion and chilli in oil, add tomato and turmeric, then stir in paneer and cook until hot. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
5	Paneer bhurji with black pepper	Indian	Crumble paneer. Soften chopped onion and chilli in oil, add tomato and turmeric, then stir in paneer and cook until hot. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
6	Aloo jeera	Indian	Boil potatoes until tender and cube them. Toast cumin in oil, add potatoes and turmeric, and finish with coriander. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
7	Aloo jeera with mint leaves	Indian	Boil potatoes until tender and cube them. Toast cumin in oil, add potatoes and turmeric, and finish with coriander. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
8	Aloo jeera with lemon	Indian	Boil potatoes until tender and cube them. Toast cumin in oil, add potatoes and turmeric, and finish with coriander. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
9	Aloo jeera with black pepper	Indian	Boil potatoes until tender and cube them. Toast cumin in oil, add potatoes and turmeric, and finish with coriander. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
10	Aloo jeera with roasted cumin powder	Indian	Boil potatoes until tender and cube them. Toast cumin in oil, add potatoes and turmeric, and finish with coriander. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	7	\N	/static/images/demo-savory.svg
11	Tomato rice	Indian	Cook rice until tender. Fry mustard seeds and curry leaves, soften onion and tomato, then fold in rice. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
12	Tomato rice with coriander leaves	Indian	Cook rice until tender. Fry mustard seeds and curry leaves, soften onion and tomato, then fold in rice. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
13	Tomato rice with mint leaves	Indian	Cook rice until tender. Fry mustard seeds and curry leaves, soften onion and tomato, then fold in rice. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
14	Tomato rice with lemon	Indian	Cook rice until tender. Fry mustard seeds and curry leaves, soften onion and tomato, then fold in rice. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
15	Tomato rice with black pepper	Indian	Cook rice until tender. Fry mustard seeds and curry leaves, soften onion and tomato, then fold in rice. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
16	Moong dal	Indian	Simmer rinsed dal with turmeric until soft. Fry cumin and garlic in oil and stir into the dal. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
17	Moong dal with coriander leaves	Indian	Simmer rinsed dal with turmeric until soft. Fry cumin and garlic in oil and stir into the dal. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
18	Moong dal with mint leaves	Indian	Simmer rinsed dal with turmeric until soft. Fry cumin and garlic in oil and stir into the dal. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
19	Moong dal with lemon	Indian	Simmer rinsed dal with turmeric until soft. Fry cumin and garlic in oil and stir into the dal. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
20	Moong dal with black pepper	Indian	Simmer rinsed dal with turmeric until soft. Fry cumin and garlic in oil and stir into the dal. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
21	Vegetable poha	Indian	Rinse poha briefly and drain. Fry peanuts, mustard seeds, curry leaves and onion, then fold in poha and finish with lemon. Season with salt to taste.	25	8	\N	/static/images/demo-savory.svg
22	Vegetable poha with coriander leaves	Indian	Rinse poha briefly and drain. Fry peanuts, mustard seeds, curry leaves and onion, then fold in poha and finish with lemon. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	9	\N	/static/images/demo-savory.svg
23	Vegetable poha with mint leaves	Indian	Rinse poha briefly and drain. Fry peanuts, mustard seeds, curry leaves and onion, then fold in poha and finish with lemon. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	9	\N	/static/images/demo-savory.svg
24	Vegetable poha with black pepper	Indian	Rinse poha briefly and drain. Fry peanuts, mustard seeds, curry leaves and onion, then fold in poha and finish with lemon. Season with salt to taste. Finish with a little black pepper to taste.	25	9	\N	/static/images/demo-savory.svg
25	Vegetable poha with roasted cumin powder	Indian	Rinse poha briefly and drain. Fry peanuts, mustard seeds, curry leaves and onion, then fold in poha and finish with lemon. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	9	\N	/static/images/demo-savory.svg
26	Chana masala	Indian	Soak dried chickpeas overnight and boil until tender. Cook onion, ginger, tomato and spices in oil, add chickpeas and simmer. Season with salt to taste.	90	7	\N	/static/images/demo-savory.svg
27	Chana masala with coriander leaves	Indian	Soak dried chickpeas overnight and boil until tender. Cook onion, ginger, tomato and spices in oil, add chickpeas and simmer. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	90	8	\N	/static/images/demo-savory.svg
28	Chana masala with mint leaves	Indian	Soak dried chickpeas overnight and boil until tender. Cook onion, ginger, tomato and spices in oil, add chickpeas and simmer. Season with salt to taste. Fold in finely chopped mint leaves before serving.	90	8	\N	/static/images/demo-savory.svg
29	Chana masala with lemon	Indian	Soak dried chickpeas overnight and boil until tender. Cook onion, ginger, tomato and spices in oil, add chickpeas and simmer. Season with salt to taste. Finish with a little lemon to taste.	90	8	\N	/static/images/demo-savory.svg
30	Chana masala with black pepper	Indian	Soak dried chickpeas overnight and boil until tender. Cook onion, ginger, tomato and spices in oil, add chickpeas and simmer. Season with salt to taste. Finish with a little black pepper to taste.	90	8	\N	/static/images/demo-savory.svg
31	Palak paneer	Indian	Blanch spinach and blend. Fry garlic, cumin and onion, add spinach and paneer cubes and simmer. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
32	Palak paneer with coriander leaves	Indian	Blanch spinach and blend. Fry garlic, cumin and onion, add spinach and paneer cubes and simmer. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
33	Palak paneer with mint leaves	Indian	Blanch spinach and blend. Fry garlic, cumin and onion, add spinach and paneer cubes and simmer. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
34	Palak paneer with lemon	Indian	Blanch spinach and blend. Fry garlic, cumin and onion, add spinach and paneer cubes and simmer. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
35	Palak paneer with black pepper	Indian	Blanch spinach and blend. Fry garlic, cumin and onion, add spinach and paneer cubes and simmer. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
36	Matar paneer	Indian	Cook onion and tomato into a thick sauce, add peas and simmer until tender, then add paneer and garam masala. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
37	Matar paneer with coriander leaves	Indian	Cook onion and tomato into a thick sauce, add peas and simmer until tender, then add paneer and garam masala. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
38	Matar paneer with mint leaves	Indian	Cook onion and tomato into a thick sauce, add peas and simmer until tender, then add paneer and garam masala. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
39	Matar paneer with lemon	Indian	Cook onion and tomato into a thick sauce, add peas and simmer until tender, then add paneer and garam masala. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
40	Matar paneer with black pepper	Indian	Cook onion and tomato into a thick sauce, add peas and simmer until tender, then add paneer and garam masala. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
41	Vegetable pulao	Indian	Toast cumin and vegetables in oil, add rinsed rice and water, cover and cook until tender. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
42	Vegetable pulao with coriander leaves	Indian	Toast cumin and vegetables in oil, add rinsed rice and water, cover and cook until tender. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
43	Vegetable pulao with mint leaves	Indian	Toast cumin and vegetables in oil, add rinsed rice and water, cover and cook until tender. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
44	Vegetable pulao with lemon	Indian	Toast cumin and vegetables in oil, add rinsed rice and water, cover and cook until tender. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
45	Vegetable pulao with black pepper	Indian	Toast cumin and vegetables in oil, add rinsed rice and water, cover and cook until tender. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
46	Lemon rice	Indian	Cook rice and cool slightly. Fry mustard seeds, curry leaves and peanuts, mix with rice and lemon juice off heat. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
47	Lemon rice with coriander leaves	Indian	Cook rice and cool slightly. Fry mustard seeds, curry leaves and peanuts, mix with rice and lemon juice off heat. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
48	Lemon rice with mint leaves	Indian	Cook rice and cool slightly. Fry mustard seeds, curry leaves and peanuts, mix with rice and lemon juice off heat. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
49	Lemon rice with black pepper	Indian	Cook rice and cool slightly. Fry mustard seeds, curry leaves and peanuts, mix with rice and lemon juice off heat. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
50	Lemon rice with roasted cumin powder	Indian	Cook rice and cool slightly. Fry mustard seeds, curry leaves and peanuts, mix with rice and lemon juice off heat. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	8	\N	/static/images/demo-savory.svg
51	Cabbage stir fry	Indian	Shred cabbage. Fry mustard seeds and curry leaves, add cabbage and turmeric and cook until tender-crisp. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
52	Cabbage stir fry with coriander leaves	Indian	Shred cabbage. Fry mustard seeds and curry leaves, add cabbage and turmeric and cook until tender-crisp. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
53	Cabbage stir fry with mint leaves	Indian	Shred cabbage. Fry mustard seeds and curry leaves, add cabbage and turmeric and cook until tender-crisp. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
54	Cabbage stir fry with lemon	Indian	Shred cabbage. Fry mustard seeds and curry leaves, add cabbage and turmeric and cook until tender-crisp. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
55	Cabbage stir fry with black pepper	Indian	Shred cabbage. Fry mustard seeds and curry leaves, add cabbage and turmeric and cook until tender-crisp. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
56	Bhindi masala	Indian	Dry and slice okra. Fry until nearly tender, add separately softened onion, tomato and spices and cook through. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
57	Bhindi masala with coriander leaves	Indian	Dry and slice okra. Fry until nearly tender, add separately softened onion, tomato and spices and cook through. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
58	Bhindi masala with mint leaves	Indian	Dry and slice okra. Fry until nearly tender, add separately softened onion, tomato and spices and cook through. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
59	Bhindi masala with lemon	Indian	Dry and slice okra. Fry until nearly tender, add separately softened onion, tomato and spices and cook through. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
60	Bhindi masala with black pepper	Indian	Dry and slice okra. Fry until nearly tender, add separately softened onion, tomato and spices and cook through. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
61	Baingan bharta	Indian	Roast eggplant until soft, peel and mash. Fry onion, garlic, chilli and tomato, then stir in eggplant. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
62	Baingan bharta with coriander leaves	Indian	Roast eggplant until soft, peel and mash. Fry onion, garlic, chilli and tomato, then stir in eggplant. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
63	Baingan bharta with mint leaves	Indian	Roast eggplant until soft, peel and mash. Fry onion, garlic, chilli and tomato, then stir in eggplant. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
64	Baingan bharta with lemon	Indian	Roast eggplant until soft, peel and mash. Fry onion, garlic, chilli and tomato, then stir in eggplant. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
65	Baingan bharta with black pepper	Indian	Roast eggplant until soft, peel and mash. Fry onion, garlic, chilli and tomato, then stir in eggplant. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
66	Gobi masala	Indian	Cut cauliflower into florets. Cook onion, tomato and spices in oil, add cauliflower and a splash of water and cover until tender. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
67	Gobi masala with coriander leaves	Indian	Cut cauliflower into florets. Cook onion, tomato and spices in oil, add cauliflower and a splash of water and cover until tender. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
68	Gobi masala with mint leaves	Indian	Cut cauliflower into florets. Cook onion, tomato and spices in oil, add cauliflower and a splash of water and cover until tender. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
69	Gobi masala with lemon	Indian	Cut cauliflower into florets. Cook onion, tomato and spices in oil, add cauliflower and a splash of water and cover until tender. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
70	Gobi masala with black pepper	Indian	Cut cauliflower into florets. Cook onion, tomato and spices in oil, add cauliflower and a splash of water and cover until tender. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
71	Rajma curry	Indian	Soak dried kidney beans overnight, drain and boil vigorously in fresh water for at least 30 minutes, then simmer until fully tender. Add to cooked onion, tomato, ginger and spice sauce. Season with salt to taste.	90	7	\N	/static/images/demo-savory.svg
72	Rajma curry with coriander leaves	Indian	Soak dried kidney beans overnight, drain and boil vigorously in fresh water for at least 30 minutes, then simmer until fully tender. Add to cooked onion, tomato, ginger and spice sauce. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	90	8	\N	/static/images/demo-savory.svg
73	Rajma curry with mint leaves	Indian	Soak dried kidney beans overnight, drain and boil vigorously in fresh water for at least 30 minutes, then simmer until fully tender. Add to cooked onion, tomato, ginger and spice sauce. Season with salt to taste. Fold in finely chopped mint leaves before serving.	90	8	\N	/static/images/demo-savory.svg
74	Rajma curry with lemon	Indian	Soak dried kidney beans overnight, drain and boil vigorously in fresh water for at least 30 minutes, then simmer until fully tender. Add to cooked onion, tomato, ginger and spice sauce. Season with salt to taste. Finish with a little lemon to taste.	90	8	\N	/static/images/demo-savory.svg
75	Rajma curry with black pepper	Indian	Soak dried kidney beans overnight, drain and boil vigorously in fresh water for at least 30 minutes, then simmer until fully tender. Add to cooked onion, tomato, ginger and spice sauce. Season with salt to taste. Finish with a little black pepper to taste.	90	8	\N	/static/images/demo-savory.svg
76	Masoor dal	Indian	Rinse lentils and simmer with tomato and turmeric until soft. Temper garlic and cumin in oil and mix in. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
77	Masoor dal with coriander leaves	Indian	Rinse lentils and simmer with tomato and turmeric until soft. Temper garlic and cumin in oil and mix in. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
78	Masoor dal with mint leaves	Indian	Rinse lentils and simmer with tomato and turmeric until soft. Temper garlic and cumin in oil and mix in. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
79	Masoor dal with lemon	Indian	Rinse lentils and simmer with tomato and turmeric until soft. Temper garlic and cumin in oil and mix in. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
80	Masoor dal with black pepper	Indian	Rinse lentils and simmer with tomato and turmeric until soft. Temper garlic and cumin in oil and mix in. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
81	Besan chilla	Indian	Mix gram flour with water, chopped onion, chilli and coriander. Spread thinly on an oiled pan and cook both sides until set. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
82	Besan chilla with mint leaves	Indian	Mix gram flour with water, chopped onion, chilli and coriander. Spread thinly on an oiled pan and cook both sides until set. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
83	Besan chilla with lemon	Indian	Mix gram flour with water, chopped onion, chilli and coriander. Spread thinly on an oiled pan and cook both sides until set. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
84	Besan chilla with black pepper	Indian	Mix gram flour with water, chopped onion, chilli and coriander. Spread thinly on an oiled pan and cook both sides until set. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
85	Besan chilla with roasted cumin powder	Indian	Mix gram flour with water, chopped onion, chilli and coriander. Spread thinly on an oiled pan and cook both sides until set. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	7	\N	/static/images/demo-savory.svg
86	Upma	Indian	Dry roast semolina. Fry onion, ginger, mustard seeds and curry leaves, add water and bring to a boil, then stir in semolina until cooked. Season with salt to taste.	40	7	\N	/static/images/demo-savory.svg
87	Upma with coriander leaves	Indian	Dry roast semolina. Fry onion, ginger, mustard seeds and curry leaves, add water and bring to a boil, then stir in semolina until cooked. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	40	8	\N	/static/images/demo-savory.svg
88	Upma with mint leaves	Indian	Dry roast semolina. Fry onion, ginger, mustard seeds and curry leaves, add water and bring to a boil, then stir in semolina until cooked. Season with salt to taste. Fold in finely chopped mint leaves before serving.	40	8	\N	/static/images/demo-savory.svg
89	Upma with lemon	Indian	Dry roast semolina. Fry onion, ginger, mustard seeds and curry leaves, add water and bring to a boil, then stir in semolina until cooked. Season with salt to taste. Finish with a little lemon to taste.	40	8	\N	/static/images/demo-savory.svg
90	Upma with black pepper	Indian	Dry roast semolina. Fry onion, ginger, mustard seeds and curry leaves, add water and bring to a boil, then stir in semolina until cooked. Season with salt to taste. Finish with a little black pepper to taste.	40	8	\N	/static/images/demo-savory.svg
91	Egg bhurji	Indian	Soften onion, tomato and chilli in oil. Add beaten eggs and turmeric and stir until eggs are fully set. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
92	Egg bhurji with coriander leaves	Indian	Soften onion, tomato and chilli in oil. Add beaten eggs and turmeric and stir until eggs are fully set. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
93	Egg bhurji with mint leaves	Indian	Soften onion, tomato and chilli in oil. Add beaten eggs and turmeric and stir until eggs are fully set. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
94	Egg bhurji with lemon	Indian	Soften onion, tomato and chilli in oil. Add beaten eggs and turmeric and stir until eggs are fully set. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
95	Egg bhurji with black pepper	Indian	Soften onion, tomato and chilli in oil. Add beaten eggs and turmeric and stir until eggs are fully set. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
96	Chicken curry	Indian	Cook onion, ginger, garlic and tomato in oil. Add chicken and spices with water and simmer until chicken reaches 74 C internally. Season with salt to taste.	40	8	\N	/static/images/demo-savory.svg
97	Chicken curry with coriander leaves	Indian	Cook onion, ginger, garlic and tomato in oil. Add chicken and spices with water and simmer until chicken reaches 74 C internally. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	40	9	\N	/static/images/demo-savory.svg
98	Chicken curry with mint leaves	Indian	Cook onion, ginger, garlic and tomato in oil. Add chicken and spices with water and simmer until chicken reaches 74 C internally. Season with salt to taste. Fold in finely chopped mint leaves before serving.	40	9	\N	/static/images/demo-savory.svg
99	Chicken curry with lemon	Indian	Cook onion, ginger, garlic and tomato in oil. Add chicken and spices with water and simmer until chicken reaches 74 C internally. Season with salt to taste. Finish with a little lemon to taste.	40	9	\N	/static/images/demo-savory.svg
100	Chicken curry with black pepper	Indian	Cook onion, ginger, garlic and tomato in oil. Add chicken and spices with water and simmer until chicken reaches 74 C internally. Season with salt to taste. Finish with a little black pepper to taste.	40	9	\N	/static/images/demo-savory.svg
101	Mushroom masala	Indian	Slice mushrooms and saute until browned. Add cooked onion, garlic, tomato and coriander powder and simmer. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
102	Mushroom masala with coriander leaves	Indian	Slice mushrooms and saute until browned. Add cooked onion, garlic, tomato and coriander powder and simmer. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
103	Mushroom masala with mint leaves	Indian	Slice mushrooms and saute until browned. Add cooked onion, garlic, tomato and coriander powder and simmer. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
104	Mushroom masala with lemon	Indian	Slice mushrooms and saute until browned. Add cooked onion, garlic, tomato and coriander powder and simmer. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
105	Mushroom masala with black pepper	Indian	Slice mushrooms and saute until browned. Add cooked onion, garlic, tomato and coriander powder and simmer. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
106	Carrot poriyal	Indian	Grate carrot. Fry mustard seeds and curry leaves, add carrot and cook until tender, then mix in grated coconut. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
107	Carrot poriyal with coriander leaves	Indian	Grate carrot. Fry mustard seeds and curry leaves, add carrot and cook until tender, then mix in grated coconut. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
165	Rice kheer with pistachios	Indian	Simmer rinsed rice in milk, stirring frequently until soft and thick. Add sugar and cardamom. Stir in pistachios before serving.	40	5	\N	/static/images/demo-sweet.svg
108	Carrot poriyal with mint leaves	Indian	Grate carrot. Fry mustard seeds and curry leaves, add carrot and cook until tender, then mix in grated coconut. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
109	Carrot poriyal with lemon	Indian	Grate carrot. Fry mustard seeds and curry leaves, add carrot and cook until tender, then mix in grated coconut. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
110	Carrot poriyal with black pepper	Indian	Grate carrot. Fry mustard seeds and curry leaves, add carrot and cook until tender, then mix in grated coconut. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
111	Beans poriyal	Indian	Chop beans and steam until tender. Temper mustard seeds and curry leaves in oil, toss with beans and coconut. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
112	Beans poriyal with coriander leaves	Indian	Chop beans and steam until tender. Temper mustard seeds and curry leaves in oil, toss with beans and coconut. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
113	Beans poriyal with mint leaves	Indian	Chop beans and steam until tender. Temper mustard seeds and curry leaves in oil, toss with beans and coconut. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
114	Beans poriyal with lemon	Indian	Chop beans and steam until tender. Temper mustard seeds and curry leaves in oil, toss with beans and coconut. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
115	Beans poriyal with black pepper	Indian	Chop beans and steam until tender. Temper mustard seeds and curry leaves in oil, toss with beans and coconut. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
116	Pumpkin sabzi	Indian	Cube pumpkin. Fry cumin and ginger, add pumpkin and turmeric with a little water and cover until soft. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
117	Pumpkin sabzi with coriander leaves	Indian	Cube pumpkin. Fry cumin and ginger, add pumpkin and turmeric with a little water and cover until soft. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
118	Pumpkin sabzi with mint leaves	Indian	Cube pumpkin. Fry cumin and ginger, add pumpkin and turmeric with a little water and cover until soft. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
119	Pumpkin sabzi with lemon	Indian	Cube pumpkin. Fry cumin and ginger, add pumpkin and turmeric with a little water and cover until soft. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
120	Pumpkin sabzi with black pepper	Indian	Cube pumpkin. Fry cumin and ginger, add pumpkin and turmeric with a little water and cover until soft. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
121	Beetroot sabzi	Indian	Dice beetroot and steam until tender. Fry mustard seeds and curry leaves, toss with beetroot and coconut. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
122	Beetroot sabzi with coriander leaves	Indian	Dice beetroot and steam until tender. Fry mustard seeds and curry leaves, toss with beetroot and coconut. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
123	Beetroot sabzi with mint leaves	Indian	Dice beetroot and steam until tender. Fry mustard seeds and curry leaves, toss with beetroot and coconut. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
124	Beetroot sabzi with lemon	Indian	Dice beetroot and steam until tender. Fry mustard seeds and curry leaves, toss with beetroot and coconut. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
125	Beetroot sabzi with black pepper	Indian	Dice beetroot and steam until tender. Fry mustard seeds and curry leaves, toss with beetroot and coconut. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
126	Cucumber raita	Indian	Grate cucumber and squeeze excess water. Whisk yogurt with cumin and salt, fold in cucumber and coriander. Serve chilled. Season with salt to taste.	25	5	\N	/static/images/demo-savory.svg
127	Cucumber raita with mint leaves	Indian	Grate cucumber and squeeze excess water. Whisk yogurt with cumin and salt, fold in cucumber and coriander. Serve chilled. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	6	\N	/static/images/demo-savory.svg
128	Cucumber raita with lemon	Indian	Grate cucumber and squeeze excess water. Whisk yogurt with cumin and salt, fold in cucumber and coriander. Serve chilled. Season with salt to taste. Finish with a little lemon to taste.	25	6	\N	/static/images/demo-savory.svg
129	Cucumber raita with black pepper	Indian	Grate cucumber and squeeze excess water. Whisk yogurt with cumin and salt, fold in cucumber and coriander. Serve chilled. Season with salt to taste. Finish with a little black pepper to taste.	25	6	\N	/static/images/demo-savory.svg
130	Cucumber raita with roasted cumin powder	Indian	Grate cucumber and squeeze excess water. Whisk yogurt with cumin and salt, fold in cucumber and coriander. Serve chilled. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	6	\N	/static/images/demo-savory.svg
131	Chickpea salad	Indian	Soak and boil chickpeas until tender, cool, then toss with chopped vegetables and lemon juice. Season with salt to taste.	90	6	\N	/static/images/demo-savory.svg
132	Chickpea salad with coriander leaves	Indian	Soak and boil chickpeas until tender, cool, then toss with chopped vegetables and lemon juice. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	90	7	\N	/static/images/demo-savory.svg
133	Chickpea salad with mint leaves	Indian	Soak and boil chickpeas until tender, cool, then toss with chopped vegetables and lemon juice. Season with salt to taste. Fold in finely chopped mint leaves before serving.	90	7	\N	/static/images/demo-savory.svg
134	Chickpea salad with black pepper	Indian	Soak and boil chickpeas until tender, cool, then toss with chopped vegetables and lemon juice. Season with salt to taste. Finish with a little black pepper to taste.	90	7	\N	/static/images/demo-savory.svg
166	Suji halwa	Indian	Roast semolina in ghee until fragrant. Carefully add hot water, stir until soft, then add sugar and cardamom.	25	4	\N	/static/images/demo-sweet.svg
135	Chickpea salad with roasted cumin powder	Indian	Soak and boil chickpeas until tender, cool, then toss with chopped vegetables and lemon juice. Season with salt to taste. Finish with a little roasted cumin powder to taste.	90	7	\N	/static/images/demo-savory.svg
136	Tomato soup	Indian	Simmer tomato, carrot and garlic in water until soft. Blend carefully and season with pepper. Season with salt to taste.	25	5	\N	/static/images/demo-savory.svg
137	Tomato soup with coriander leaves	Indian	Simmer tomato, carrot and garlic in water until soft. Blend carefully and season with pepper. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	6	\N	/static/images/demo-savory.svg
138	Tomato soup with mint leaves	Indian	Simmer tomato, carrot and garlic in water until soft. Blend carefully and season with pepper. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	6	\N	/static/images/demo-savory.svg
139	Tomato soup with lemon	Indian	Simmer tomato, carrot and garlic in water until soft. Blend carefully and season with pepper. Season with salt to taste. Finish with a little lemon to taste.	25	6	\N	/static/images/demo-savory.svg
140	Tomato soup with roasted cumin powder	Indian	Simmer tomato, carrot and garlic in water until soft. Blend carefully and season with pepper. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	6	\N	/static/images/demo-savory.svg
141	Spinach soup	Indian	Simmer potato and garlic until tender, add spinach until wilted, blend carefully and season. Season with salt to taste.	25	5	\N	/static/images/demo-savory.svg
142	Spinach soup with coriander leaves	Indian	Simmer potato and garlic until tender, add spinach until wilted, blend carefully and season. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	6	\N	/static/images/demo-savory.svg
143	Spinach soup with mint leaves	Indian	Simmer potato and garlic until tender, add spinach until wilted, blend carefully and season. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	6	\N	/static/images/demo-savory.svg
144	Spinach soup with lemon	Indian	Simmer potato and garlic until tender, add spinach until wilted, blend carefully and season. Season with salt to taste. Finish with a little lemon to taste.	25	6	\N	/static/images/demo-savory.svg
145	Spinach soup with roasted cumin powder	Indian	Simmer potato and garlic until tender, add spinach until wilted, blend carefully and season. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	6	\N	/static/images/demo-savory.svg
146	Aloo paratha	Indian	Knead flour with water. Boil and mash potato with spices and coriander, enclose in dough, roll and cook both sides on an oiled pan. Season with salt to taste.	40	6	\N	/static/images/demo-savory.svg
147	Aloo paratha with mint leaves	Indian	Knead flour with water. Boil and mash potato with spices and coriander, enclose in dough, roll and cook both sides on an oiled pan. Season with salt to taste. Fold in finely chopped mint leaves before serving.	40	7	\N	/static/images/demo-savory.svg
148	Aloo paratha with lemon	Indian	Knead flour with water. Boil and mash potato with spices and coriander, enclose in dough, roll and cook both sides on an oiled pan. Season with salt to taste. Finish with a little lemon to taste.	40	7	\N	/static/images/demo-savory.svg
149	Aloo paratha with black pepper	Indian	Knead flour with water. Boil and mash potato with spices and coriander, enclose in dough, roll and cook both sides on an oiled pan. Season with salt to taste. Finish with a little black pepper to taste.	40	7	\N	/static/images/demo-savory.svg
150	Aloo paratha with roasted cumin powder	Indian	Knead flour with water. Boil and mash potato with spices and coriander, enclose in dough, roll and cook both sides on an oiled pan. Season with salt to taste. Finish with a little roasted cumin powder to taste.	40	7	\N	/static/images/demo-savory.svg
151	Methi paratha	Indian	Knead flour with chopped fenugreek, cumin, chilli and water. Roll into flatbreads and cook both sides on an oiled pan. Season with salt to taste.	25	6	\N	/static/images/demo-savory.svg
152	Methi paratha with coriander leaves	Indian	Knead flour with chopped fenugreek, cumin, chilli and water. Roll into flatbreads and cook both sides on an oiled pan. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	7	\N	/static/images/demo-savory.svg
153	Methi paratha with mint leaves	Indian	Knead flour with chopped fenugreek, cumin, chilli and water. Roll into flatbreads and cook both sides on an oiled pan. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	7	\N	/static/images/demo-savory.svg
154	Methi paratha with lemon	Indian	Knead flour with chopped fenugreek, cumin, chilli and water. Roll into flatbreads and cook both sides on an oiled pan. Season with salt to taste. Finish with a little lemon to taste.	25	7	\N	/static/images/demo-savory.svg
155	Methi paratha with black pepper	Indian	Knead flour with chopped fenugreek, cumin, chilli and water. Roll into flatbreads and cook both sides on an oiled pan. Season with salt to taste. Finish with a little black pepper to taste.	25	7	\N	/static/images/demo-savory.svg
156	Oats porridge	Indian	Simmer oats in milk until creamy, stir in sliced banana and cinnamon.	25	4	\N	/static/images/demo-sweet.svg
157	Oats porridge with raisins	Indian	Simmer oats in milk until creamy, stir in sliced banana and cinnamon. Stir in raisins before serving.	25	5	\N	/static/images/demo-sweet.svg
158	Oats porridge with almonds	Indian	Simmer oats in milk until creamy, stir in sliced banana and cinnamon. Stir in almonds before serving.	25	5	\N	/static/images/demo-sweet.svg
159	Oats porridge with cashews	Indian	Simmer oats in milk until creamy, stir in sliced banana and cinnamon. Stir in cashews before serving.	25	5	\N	/static/images/demo-sweet.svg
160	Oats porridge with pistachios	Indian	Simmer oats in milk until creamy, stir in sliced banana and cinnamon. Stir in pistachios before serving.	25	5	\N	/static/images/demo-sweet.svg
161	Rice kheer	Indian	Simmer rinsed rice in milk, stirring frequently until soft and thick. Add sugar and cardamom.	40	4	\N	/static/images/demo-sweet.svg
162	Rice kheer with raisins	Indian	Simmer rinsed rice in milk, stirring frequently until soft and thick. Add sugar and cardamom. Stir in raisins before serving.	40	5	\N	/static/images/demo-sweet.svg
163	Rice kheer with almonds	Indian	Simmer rinsed rice in milk, stirring frequently until soft and thick. Add sugar and cardamom. Stir in almonds before serving.	40	5	\N	/static/images/demo-sweet.svg
164	Rice kheer with cashews	Indian	Simmer rinsed rice in milk, stirring frequently until soft and thick. Add sugar and cardamom. Stir in cashews before serving.	40	5	\N	/static/images/demo-sweet.svg
167	Suji halwa with raisins	Indian	Roast semolina in ghee until fragrant. Carefully add hot water, stir until soft, then add sugar and cardamom. Stir in raisins before serving.	25	5	\N	/static/images/demo-sweet.svg
168	Suji halwa with almonds	Indian	Roast semolina in ghee until fragrant. Carefully add hot water, stir until soft, then add sugar and cardamom. Stir in almonds before serving.	25	5	\N	/static/images/demo-sweet.svg
169	Suji halwa with cashews	Indian	Roast semolina in ghee until fragrant. Carefully add hot water, stir until soft, then add sugar and cardamom. Stir in cashews before serving.	25	5	\N	/static/images/demo-sweet.svg
170	Suji halwa with pistachios	Indian	Roast semolina in ghee until fragrant. Carefully add hot water, stir until soft, then add sugar and cardamom. Stir in pistachios before serving.	25	5	\N	/static/images/demo-sweet.svg
171	Carrot halwa	Indian	Simmer grated carrot in milk until reduced, add ghee and sugar and cook until thick. Finish with cardamom.	40	5	\N	/static/images/demo-sweet.svg
172	Carrot halwa with raisins	Indian	Simmer grated carrot in milk until reduced, add ghee and sugar and cook until thick. Finish with cardamom. Stir in raisins before serving.	40	6	\N	/static/images/demo-sweet.svg
173	Carrot halwa with almonds	Indian	Simmer grated carrot in milk until reduced, add ghee and sugar and cook until thick. Finish with cardamom. Stir in almonds before serving.	40	6	\N	/static/images/demo-sweet.svg
174	Carrot halwa with cashews	Indian	Simmer grated carrot in milk until reduced, add ghee and sugar and cook until thick. Finish with cardamom. Stir in cashews before serving.	40	6	\N	/static/images/demo-sweet.svg
175	Carrot halwa with pistachios	Indian	Simmer grated carrot in milk until reduced, add ghee and sugar and cook until thick. Finish with cardamom. Stir in pistachios before serving.	40	6	\N	/static/images/demo-sweet.svg
176	Coconut ladoo	Indian	Cook grated coconut with milk and sugar until thick enough to shape. Add cardamom, cool slightly and roll into balls.	25	4	\N	/static/images/demo-sweet.svg
177	Coconut ladoo with raisins	Indian	Cook grated coconut with milk and sugar until thick enough to shape. Add cardamom, cool slightly and roll into balls. Stir in raisins before serving.	25	5	\N	/static/images/demo-sweet.svg
178	Coconut ladoo with almonds	Indian	Cook grated coconut with milk and sugar until thick enough to shape. Add cardamom, cool slightly and roll into balls. Stir in almonds before serving.	25	5	\N	/static/images/demo-sweet.svg
179	Coconut ladoo with cashews	Indian	Cook grated coconut with milk and sugar until thick enough to shape. Add cardamom, cool slightly and roll into balls. Stir in cashews before serving.	25	5	\N	/static/images/demo-sweet.svg
180	Coconut ladoo with pistachios	Indian	Cook grated coconut with milk and sugar until thick enough to shape. Add cardamom, cool slightly and roll into balls. Stir in pistachios before serving.	25	5	\N	/static/images/demo-sweet.svg
181	Sambar	Indian	Boil dal until soft. Simmer vegetables with tamarind and sambar powder until tender, add dal and temper with mustard seeds. Season with salt to taste.	40	8	\N	/static/images/demo-savory.svg
182	Sambar with coriander leaves	Indian	Boil dal until soft. Simmer vegetables with tamarind and sambar powder until tender, add dal and temper with mustard seeds. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	40	9	\N	/static/images/demo-savory.svg
183	Sambar with mint leaves	Indian	Boil dal until soft. Simmer vegetables with tamarind and sambar powder until tender, add dal and temper with mustard seeds. Season with salt to taste. Fold in finely chopped mint leaves before serving.	40	9	\N	/static/images/demo-savory.svg
184	Sambar with lemon	Indian	Boil dal until soft. Simmer vegetables with tamarind and sambar powder until tender, add dal and temper with mustard seeds. Season with salt to taste. Finish with a little lemon to taste.	40	9	\N	/static/images/demo-savory.svg
185	Sambar with black pepper	Indian	Boil dal until soft. Simmer vegetables with tamarind and sambar powder until tender, add dal and temper with mustard seeds. Season with salt to taste. Finish with a little black pepper to taste.	40	9	\N	/static/images/demo-savory.svg
186	Curd rice	Indian	Cook rice until soft and cool. Mix with yogurt, then add a tempering of mustard seeds, curry leaves and ginger. Season with salt to taste.	25	7	\N	/static/images/demo-savory.svg
187	Curd rice with coriander leaves	Indian	Cook rice until soft and cool. Mix with yogurt, then add a tempering of mustard seeds, curry leaves and ginger. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	8	\N	/static/images/demo-savory.svg
188	Curd rice with mint leaves	Indian	Cook rice until soft and cool. Mix with yogurt, then add a tempering of mustard seeds, curry leaves and ginger. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	8	\N	/static/images/demo-savory.svg
189	Curd rice with lemon	Indian	Cook rice until soft and cool. Mix with yogurt, then add a tempering of mustard seeds, curry leaves and ginger. Season with salt to taste. Finish with a little lemon to taste.	25	8	\N	/static/images/demo-savory.svg
190	Curd rice with black pepper	Indian	Cook rice until soft and cool. Mix with yogurt, then add a tempering of mustard seeds, curry leaves and ginger. Season with salt to taste. Finish with a little black pepper to taste.	25	8	\N	/static/images/demo-savory.svg
191	Peanut chutney	Indian	Roast peanuts, cool and blend with garlic, chilli, tamarind and water to a coarse paste. Season with salt to taste.	25	5	\N	/static/images/demo-savory.svg
192	Peanut chutney with coriander leaves	Indian	Roast peanuts, cool and blend with garlic, chilli, tamarind and water to a coarse paste. Season with salt to taste. Fold in finely chopped coriander leaves before serving.	25	6	\N	/static/images/demo-savory.svg
193	Peanut chutney with mint leaves	Indian	Roast peanuts, cool and blend with garlic, chilli, tamarind and water to a coarse paste. Season with salt to taste. Fold in finely chopped mint leaves before serving.	25	6	\N	/static/images/demo-savory.svg
194	Peanut chutney with lemon	Indian	Roast peanuts, cool and blend with garlic, chilli, tamarind and water to a coarse paste. Season with salt to taste. Finish with a little lemon to taste.	25	6	\N	/static/images/demo-savory.svg
195	Peanut chutney with black pepper	Indian	Roast peanuts, cool and blend with garlic, chilli, tamarind and water to a coarse paste. Season with salt to taste. Finish with a little black pepper to taste.	25	6	\N	/static/images/demo-savory.svg
196	Mint chutney	Indian	Wash herbs, blend with chilli, lemon and a little water, and season to taste. Season with salt to taste.	25	5	\N	/static/images/demo-savory.svg
197	Mint chutney with black pepper	Indian	Wash herbs, blend with chilli, lemon and a little water, and season to taste. Season with salt to taste. Finish with a little black pepper to taste.	25	6	\N	/static/images/demo-savory.svg
198	Mint chutney with roasted cumin powder	Indian	Wash herbs, blend with chilli, lemon and a little water, and season to taste. Season with salt to taste. Finish with a little roasted cumin powder to taste.	25	6	\N	/static/images/demo-savory.svg
199	Mint chutney with sesame seeds	Indian	Wash herbs, blend with chilli, lemon and a little water, and season to taste. Season with salt to taste. Finish with a little sesame seeds to taste.	25	6	\N	/static/images/demo-savory.svg
\.


--
-- Name: alias_names_alias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.alias_names_alias_id_seq', 55, true);


--
-- Name: ingredients_ingredient_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ingredients_ingredient_id_seq', 64, true);


--
-- Name: recipes_recipe_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.recipes_recipe_id_seq', 1, false);


--
-- Name: alias_names alias_names_alias_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alias_names
    ADD CONSTRAINT alias_names_alias_name_key UNIQUE (alias_name);


--
-- Name: alias_names alias_names_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alias_names
    ADD CONSTRAINT alias_names_pkey PRIMARY KEY (alias_id);


--
-- Name: ingredients ingredients_canonical_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingredients
    ADD CONSTRAINT ingredients_canonical_name_key UNIQUE (canonical_name);


--
-- Name: ingredients ingredients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingredients
    ADD CONSTRAINT ingredients_pkey PRIMARY KEY (ingredient_id);


--
-- Name: recipe_ingredient recipe_ingredient_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recipe_ingredient
    ADD CONSTRAINT recipe_ingredient_pkey PRIMARY KEY (recipe_id, ingredient_id, raw_ingredient_name);


--
-- Name: recipes recipes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recipes
    ADD CONSTRAINT recipes_pkey PRIMARY KEY (recipe_id);


--
-- Name: idx_ingredient_statistics_id; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_ingredient_statistics_id ON public.ingredient_statistics USING btree (ingredient_id);


--
-- Name: alias_names alias_names_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alias_names
    ADD CONSTRAINT alias_names_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.ingredients(ingredient_id);


--
-- Name: recipe_ingredient recipe_ingredient_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recipe_ingredient
    ADD CONSTRAINT recipe_ingredient_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES public.ingredients(ingredient_id);


--
-- Name: recipe_ingredient recipe_ingredient_recipe_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.recipe_ingredient
    ADD CONSTRAINT recipe_ingredient_recipe_id_fkey FOREIGN KEY (recipe_id) REFERENCES public.recipes(recipe_id);


--
-- Name: ingredient_statistics; Type: MATERIALIZED VIEW DATA; Schema: public; Owner: -
--

REFRESH MATERIALIZED VIEW public.ingredient_statistics;


--
-- PostgreSQL database dump complete
--

\unrestrict DKliXH4uTKLUT95paeB6DKfsBzFCc2sAYK4ogH8NXDMKhBA3ul2wb5hnTzba4dM

