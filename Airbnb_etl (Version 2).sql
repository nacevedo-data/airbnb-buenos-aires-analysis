---------------------------------------------------------------------------
# Creacion de la base de datos
---------------------------------------------------------------------------
create database airbnb_data;
Use airbnb_data;
---------------------------------------------------------------------------
# creacion de las tablas staging y carga de datos
---------------------------------------------------------------------------
CREATE TABLE stg_calendar (
    listing_id      VARCHAR(50),
    fecha           VARCHAR(50),
    available       VARCHAR(50),
    price           VARCHAR(50),
    adjusted_price  VARCHAR(50),
    minimum_nights  VARCHAR(50),
    maximum_nights  VARCHAR(50)
);

CREATE TABLE stg_listings (
    id VARCHAR(50),
    listing_url VARCHAR(255),
    scrape_id VARCHAR(50),
    last_scraped VARCHAR(50),
    nombre TEXT,
    summary TEXT,
    space TEXT,
    descripcion TEXT,
    experiences_offered VARCHAR(50),
    neighborhood_overview TEXT,
    notes TEXT,
    transit TEXT,
    access TEXT,
    interaction TEXT,
    house_rules TEXT,
    thumbnail_url VARCHAR(255),
    medium_url VARCHAR(255),
    picture_url VARCHAR(255),
    xl_picture_url VARCHAR(255),
    host_id VARCHAR(50),
    host_url VARCHAR(255),
    host_name VARCHAR(100),
    host_since VARCHAR(50),
    host_location VARCHAR(100),
    host_about TEXT,
    host_response_time VARCHAR(50),
    host_response_rate VARCHAR(10),
    host_acceptance_rate VARCHAR(10),
    host_is_superhost VARCHAR(5),
    host_thumbnail_url VARCHAR(255),
    host_picture_url VARCHAR(255),
    host_neighbourhood VARCHAR(100),
    host_listings_count VARCHAR(10),
    host_total_listings_count VARCHAR(10),
    host_verifications TEXT,
    host_has_profile_pic VARCHAR(5),
    host_identity_verified VARCHAR(5),
    street VARCHAR(255),
    neighbourhood VARCHAR(100),
    neighbourhood_cleansed VARCHAR(100),
    neighbourhood_group_cleansed VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    zipcode VARCHAR(20),
    market VARCHAR(100),
    smart_location VARCHAR(100),
    country_code VARCHAR(10),
    country VARCHAR(100),
    latitude VARCHAR(20),
    longitude VARCHAR(20),
    is_location_exact VARCHAR(5),
    property_type VARCHAR(100),
    room_type VARCHAR(100),
    accommodates VARCHAR(10),
    bathrooms VARCHAR(10),
    bedrooms VARCHAR(10),
    beds VARCHAR(10),
    bed_type VARCHAR(50),
    amenities TEXT,
    square_feet VARCHAR(20),
    price VARCHAR(20),
    weekly_price VARCHAR(20),
    monthly_price VARCHAR(20),
    security_deposit VARCHAR(20),
    cleaning_fee VARCHAR(20),
    guests_included VARCHAR(10),
    extra_people VARCHAR(20),
    minimum_nights VARCHAR(10),
    maximum_nights VARCHAR(10),
    minimum_minimum_nights VARCHAR(10),
    maximum_minimum_nights VARCHAR(10),
    minimum_maximum_nights VARCHAR(10),
    maximum_maximum_nights VARCHAR(10),
    minimum_nights_avg_ntm VARCHAR(10),
    maximum_nights_avg_ntm VARCHAR(10),
    calendar_updated VARCHAR(50),
    has_availability VARCHAR(5),
    availability_30 VARCHAR(10),
    availability_60 VARCHAR(10),
    availability_90 VARCHAR(10),
    availability_365 VARCHAR(10),
    calendar_last_scraped VARCHAR(50),
    number_of_reviews VARCHAR(10),
    number_of_reviews_ltm VARCHAR(10),
    first_review VARCHAR(20),
    last_review VARCHAR(20),
    review_scores_rating VARCHAR(10),
    review_scores_accuracy VARCHAR(10),
    review_scores_cleanliness VARCHAR(10),
    review_scores_checkin VARCHAR(10),
    review_scores_communication VARCHAR(10),
    review_scores_location VARCHAR(10),
    review_scores_value VARCHAR(10),
    requires_license VARCHAR(5),
    license VARCHAR(100),
    jurisdiction_names VARCHAR(100),
    instant_bookable VARCHAR(5),
    is_business_travel_ready VARCHAR(5),
    cancellation_policy VARCHAR(50),
    require_guest_profile_picture VARCHAR(5),
    require_guest_phone_verification VARCHAR(5),
    calculated_host_listings_count VARCHAR(10),
    calculated_host_listings_count_entire_homes VARCHAR(10),
    calculated_host_listings_count_private_rooms VARCHAR(10),
    calculated_host_listings_count_shared_rooms VARCHAR(10),
    reviews_per_month VARCHAR(10)
);

create table stg_reviews (
listing_id VARCHAR(100),
id VARCHAR(100),
fecha VARCHAR(100),
reviewer_id VARCHAR(100),
reviewer_name VARCHAR(100),
comments TEXT
);

--

SET GLOBAL local_infile = 1; # Activa el LOAD DATA LOCAL INFILE

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/calendar.csv'
INTO TABLE stg_calendar
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(listing_id, fecha, available, price, adjusted_price, minimum_nights, maximum_nights);

# Check de carga
select * from stg_calendar;

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/listings.csv'
INTO TABLE stg_listings
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

# Check de carga
select * from stg_listings;

LOAD DATA LOCAL INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/reviews.csv'
INTO TABLE stg_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
    OPTIONALLY ENCLOSED BY '"'
    ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

# Check de carga
select * from stg_reviews;
---------------------------------------------------------------------------
# Exploracion previa a la limpieza de datos
---------------------------------------------------------------------------
# Diagnostico completo en stg_listings 

SELECT
    -- Precios
    SUM(CASE WHEN price = '' OR price IS NULL THEN 1 ELSE 0 END) AS price_vacios,
    SUM(CASE WHEN cleaning_fee = '' OR cleaning_fee IS NULL THEN 1 ELSE 0 END) AS cleaning_fee_vacios,
    -- Fechas
    SUM(CASE WHEN first_review = '' OR first_review IS NULL THEN 1 ELSE 0 END) AS first_review_vacios,
    SUM(CASE WHEN last_review = '' OR last_review IS NULL THEN 1 ELSE 0 END) AS last_review_vacios,
    SUM(CASE WHEN host_since = '' OR host_since IS NULL THEN 1 ELSE 0 END) AS host_since_vacios,
    -- Numéricos
    SUM(CASE WHEN bathrooms = '' OR bathrooms IS NULL THEN 1 ELSE 0 END) AS bathrooms_vacios,
    SUM(CASE WHEN bedrooms = '' OR bedrooms IS NULL THEN 1 ELSE 0 END) AS bedrooms_vacios,
    SUM(CASE WHEN beds = '' OR beds IS NULL THEN 1 ELSE 0 END) AS beds_vacios,
    -- Porcentajes
    SUM(CASE WHEN host_response_rate = '' OR host_response_rate IS NULL OR host_response_rate = 'N/A' THEN 1 ELSE 0 END) AS response_rate_vacios,
    SUM(CASE WHEN host_acceptance_rate = '' OR host_acceptance_rate IS NULL OR host_acceptance_rate = 'N/A' THEN 1 ELSE 0 END) AS acceptance_rate_vacios,
    -- Scores
    SUM(CASE WHEN review_scores_rating = '' OR review_scores_rating IS NULL THEN 1 ELSE 0 END) AS rating_vacios,
    -- Ubicación
    SUM(CASE WHEN neighbourhood_cleansed = '' OR neighbourhood_cleansed IS NULL THEN 1 ELSE 0 END) AS neighbourhood_vacios,
    SUM(CASE WHEN latitude = '' OR latitude IS NULL THEN 1 ELSE 0 END) AS latitude_vacios,
    SUM(CASE WHEN longitude = '' OR longitude IS NULL THEN 1 ELSE 0 END) AS longitude_vacios
FROM stg_listings;

# RESULTADOS
# price_vacios: 0
# cleaning_fee_vacios: 6785
# first_review_vacios: 6507
# last_review_vacios: 6507
# host_since_vacios: 3
# bathrooms_vacios: 62
# bedrooms_vacios: 43
# beds_vacios: 167
# response_rate_vacios: 6886
# acceptance_rate_vacios: 5199
# rating_vacios: 6890
# neighbourhood_vacios: 0
# latitude_vacios: 0
# longitude_vacios: 0

# Análisis de los resultados:
# Los vacíos en first_review, last_review y review_scores_rating son consistentes — todos tienen ~6500-6900 vacíos. Eso no es corrupción, son listings sin reseñas todavía. El NULL es válido.
# Los vacíos en cleaning_fee, response_rate, acceptance_rate también son válidos — no todos los hosts configuran tarifa de limpieza ni tienen historial de respuesta.
# Los vacíos en bathrooms, bedrooms, beds son pocos — probablemente listings mal cargados. También van como NULL.

# UPDATE de limpieza en el staging antes de crear clean_listings:
SET SQL_SAFE_UPDATES = 0;

-- Limpiar valores N/A que rompen conversiones numéricas

UPDATE stg_listings SET host_response_rate = NULL 
WHERE host_response_rate = 'N/A' OR host_response_rate = '';

UPDATE stg_listings SET host_acceptance_rate = NULL 
WHERE host_acceptance_rate = 'N/A' OR host_acceptance_rate = '';

-- Limpiar vacíos en fechas
UPDATE stg_listings SET first_review = NULL WHERE first_review = '';
UPDATE stg_listings SET last_review = NULL WHERE last_review = '';
UPDATE stg_listings SET host_since = NULL WHERE host_since = '';

-- Limpiar vacíos en numéricos
UPDATE stg_listings SET bathrooms = NULL WHERE bathrooms = '';
UPDATE stg_listings SET bedrooms = NULL WHERE bedrooms = '';
UPDATE stg_listings SET beds = NULL WHERE beds = '';

-- Limpiar vacíos en precios
UPDATE stg_listings SET cleaning_fee = NULL WHERE cleaning_fee = '';

SET SQL_SAFE_UPDATES = 1;

-- VERIFICACION --
SELECT
    SUM(CASE WHEN host_response_rate IS NULL THEN 1 ELSE 0 END) AS response_rate_nulos,
    SUM(CASE WHEN host_acceptance_rate IS NULL THEN 1 ELSE 0 END) AS acceptance_rate_nulos,
    SUM(CASE WHEN first_review IS NULL THEN 1 ELSE 0 END) AS first_review_nulos,
    SUM(CASE WHEN last_review IS NULL THEN 1 ELSE 0 END) AS last_review_nulos,
    SUM(CASE WHEN bathrooms IS NULL THEN 1 ELSE 0 END) AS bathrooms_nulos,
    SUM(CASE WHEN bedrooms IS NULL THEN 1 ELSE 0 END) AS bedrooms_nulos,
    SUM(CASE WHEN beds IS NULL THEN 1 ELSE 0 END) AS beds_nulos,
    SUM(CASE WHEN cleaning_fee IS NULL THEN 1 ELSE 0 END) AS cleaning_fee_nulos
FROM stg_listings;

# Los números tienen que coincidir exactamente con el diagnóstico anterior

# RESULTADO
# response_rate_nulos: 6886
# acceptance_rate_nulos: 5199
# first_review_nulos: 6507
# last_review_nulos: 6507
# bathrooms_nulos: 62
# bedrooms_nulos: 43
# beds_nulos: 167
# cleaning_fee_nulos: 6785

# Hay conincidencia ✔
---------------------------------------------------------------------------
-- Creacion de la tabla Clean_listings --
---------------------------------------------------------------------------
CREATE TABLE clean_listings (
    -- Identificadores
    id                      BIGINT PRIMARY KEY,
    host_id                 BIGINT,
    -- Características de la propiedad
    property_type           VARCHAR(100),
    room_type               VARCHAR(100),
    accommodates            INT,
    bathrooms               DECIMAL(4,1),
    bedrooms                INT,
    beds                    INT,
    bed_type                VARCHAR(50),
    -- Ubicación
    neighbourhood_cleansed  VARCHAR(100),
    latitude                DECIMAL(9,6),
    longitude               DECIMAL(9,6),
    -- Precios
    price                   DECIMAL(10,2),
    cleaning_fee            DECIMAL(10,2),
    -- Valoraciones
    number_of_reviews       INT,
    number_of_reviews_ltm   INT,
    first_review            DATE,
    last_review             DATE,
    review_scores_rating    DECIMAL(5,2),
    review_scores_accuracy  DECIMAL(4,2),
    review_scores_cleanliness DECIMAL(4,2),
    review_scores_checkin   DECIMAL(4,2),
    review_scores_communication DECIMAL(4,2),
    review_scores_location  DECIMAL(4,2),
    review_scores_value     DECIMAL(4,2),
    -- Perfil del host
    host_is_superhost       BOOLEAN,
    host_since              DATE,
    host_response_time      VARCHAR(50),
    host_response_rate      DECIMAL(5,2),
    host_acceptance_rate    DECIMAL(5,2),
    host_identity_verified  BOOLEAN
);

# Ahora el INSERT. Como el staging ya está limpio, es mucho más simple su ejecucion:

INSERT INTO clean_listings (
    id, host_id,
    property_type, room_type, accommodates, bathrooms, bedrooms, beds, bed_type,
    neighbourhood_cleansed, latitude, longitude,
    price, cleaning_fee,
    number_of_reviews, number_of_reviews_ltm, first_review, last_review,
    review_scores_rating, review_scores_accuracy, review_scores_cleanliness,
    review_scores_checkin, review_scores_communication, review_scores_location,
    review_scores_value,
    host_is_superhost, host_since, host_response_time,
    host_response_rate, host_acceptance_rate, host_identity_verified
)
SELECT
    CAST(id AS UNSIGNED),
    CAST(host_id AS UNSIGNED),
    property_type, room_type,
    CAST(accommodates AS UNSIGNED),
    CAST(bathrooms AS DECIMAL(4,1)),
    CAST(bedrooms AS UNSIGNED),
    CAST(beds AS UNSIGNED),
    bed_type,
    neighbourhood_cleansed,
    CAST(latitude AS DECIMAL(9,6)),
    CAST(longitude AS DECIMAL(9,6)),
    CAST(REPLACE(REPLACE(price, '$', ''), ',', '') AS DECIMAL(10,2)),
    CAST(REPLACE(REPLACE(cleaning_fee, '$', ''), ',', '') AS DECIMAL(10,2)),
    CAST(number_of_reviews AS UNSIGNED),
    CAST(number_of_reviews_ltm AS UNSIGNED),
    CAST(first_review AS DATE),
    CAST(last_review AS DATE),
    CAST(review_scores_rating AS DECIMAL(5,2)),
    CAST(review_scores_accuracy AS DECIMAL(4,2)),
    CAST(review_scores_cleanliness AS DECIMAL(4,2)),
    CAST(review_scores_checkin AS DECIMAL(4,2)),
    CAST(review_scores_communication AS DECIMAL(4,2)),
    CAST(review_scores_location AS DECIMAL(4,2)),
    CAST(review_scores_value AS DECIMAL(4,2)),
    CASE WHEN host_is_superhost = 't' THEN 1 ELSE 0 END,
    CAST(host_since AS DATE),
    host_response_time,
    CAST(REPLACE(host_response_rate, '%', '') AS DECIMAL(5,2)),
    CAST(REPLACE(host_acceptance_rate, '%', '') AS DECIMAL(5,2)),
    CASE WHEN host_identity_verified = 't' THEN 1 ELSE 0 END
FROM stg_listings;

# VERIFICACIONES
select * from clean_listings;

# Conteo final
SELECT COUNT(*) FROM clean_listings;
# RESULTADO: 23729
---------------------------------------------------------------------------
# Diagnostico completo en stg_calendar
SELECT
    SUM(CASE WHEN listing_id = '' OR listing_id IS NULL THEN 1 ELSE 0 END) AS listing_id_vacios,
    SUM(CASE WHEN fecha = '' OR fecha IS NULL THEN 1 ELSE 0 END) AS fecha_vacios,
    SUM(CASE WHEN available = '' OR available IS NULL THEN 1 ELSE 0 END) AS available_vacios,
    SUM(CASE WHEN price = '' OR price IS NULL THEN 1 ELSE 0 END) AS price_vacios,
    SUM(CASE WHEN adjusted_price = '' OR adjusted_price IS NULL THEN 1 ELSE 0 END) AS adj_price_vacios,
    SUM(CASE WHEN minimum_nights = '' OR minimum_nights IS NULL THEN 1 ELSE 0 END) AS min_nights_vacios,
    SUM(CASE WHEN maximum_nights = '' OR maximum_nights IS NULL THEN 1 ELSE 0 END) AS max_nights_vacios
FROM stg_calendar;

# RESULTADOS
# listing_id_vacios: 0
# fecha_vacios: 0
# available_vacios: 0
# price_vacios: 0
# adj_price_vacios: 0
# min_nights_vacios: 105
# max_nights_vacios: 105

# Perfecto. Solo 105 vacíos en minimum_nights y maximum_nights sobre 8.6 millones de filas — es insignificante y van como NULL.
# Hacé los UPDATE de limpieza:
SET SQL_SAFE_UPDATES = 0;

UPDATE stg_calendar SET minimum_nights = NULL WHERE minimum_nights = '';
UPDATE stg_calendar SET maximum_nights = NULL WHERE maximum_nights = '';

SET SQL_SAFE_UPDATES = 1;

# VERIFICACION
SELECT
    SUM(CASE WHEN minimum_nights IS NULL THEN 1 ELSE 0 END) AS min_nights_nulos,
    SUM(CASE WHEN maximum_nights IS NULL THEN 1 ELSE 0 END) AS max_nights_nulos
FROM stg_calendar;

# RESULTADO
# min_nights_nulos: 105
# max_nights_nulos: 105

# Hay conincidencia ✔

-- Creacion de la clean_calendar --
CREATE TABLE clean_calendar (
    listing_id      BIGINT,
    fecha           DATE,
    available       VARCHAR(1),
    price           DECIMAL(10,2),
    adjusted_price  DECIMAL(10,2),
    minimum_nights  INT,
    maximum_nights  INT
);

INSERT INTO clean_calendar (
    listing_id, fecha, available, price, adjusted_price, minimum_nights, maximum_nights
)
SELECT
    CAST(listing_id AS UNSIGNED),
    CAST(fecha AS DATE),
    available,
    CAST(REPLACE(REPLACE(NULLIF(price, ''), '$', ''), ',', '') AS DECIMAL(10,2)),
    CAST(REPLACE(REPLACE(NULLIF(adjusted_price, ''), '$', ''), ',', '') AS DECIMAL(10,2)),
    CAST(NULLIF(minimum_nights, '') AS UNSIGNED),
    CAST(NULLIF(maximum_nights, '') AS UNSIGNED)
FROM stg_calendar;
---------------------------------------------------------------------------
# Diagnostico completo en stg_reviews

SELECT
    SUM(CASE WHEN listing_id = '' OR listing_id IS NULL THEN 1 ELSE 0 END) AS listing_id_vacios,
    SUM(CASE WHEN id = '' OR id IS NULL THEN 1 ELSE 0 END) AS id_vacios,
    SUM(CASE WHEN fecha = '' OR fecha IS NULL THEN 1 ELSE 0 END) AS fecha_vacios,
    SUM(CASE WHEN reviewer_id = '' OR reviewer_id IS NULL THEN 1 ELSE 0 END) AS reviewer_id_vacios,
    SUM(CASE WHEN reviewer_name = '' OR reviewer_name IS NULL THEN 1 ELSE 0 END) AS reviewer_name_vacios,
    SUM(CASE WHEN comments = '' OR comments IS NULL THEN 1 ELSE 0 END) AS comments_vacios
FROM stg_reviews;

# RESULTADOS
# listing_id_vacios: 0
# id_vacios: 0
# fecha_vacios: 0
# reviewer_id_vacios: 0
# reviewer_name_vacios: 0
# comments_vacios: 164

# Bien. Los 164 comentarios vacíos son válidos — algunos huéspedes dejan la reseña sin texto. Van como NULL.

SET SQL_SAFE_UPDATES = 0;
UPDATE stg_reviews SET comments = NULL WHERE comments = '';
SET SQL_SAFE_UPDATES = 1;

# VERIFICACION
SELECT SUM(CASE WHEN comments IS NULL THEN 1 ELSE 0 END) AS comments_nulos
FROM stg_reviews;

# RESULTADO
# comments_nulos: 164

-- Creacion de la clean_reviews --
CREATE TABLE clean_reviews (
    listing_id      BIGINT,
    id              BIGINT,
    fecha           DATE,
    reviewer_id     BIGINT,
    reviewer_name   VARCHAR(100),
    comments        TEXT
);

INSERT INTO clean_reviews (
    listing_id, id, fecha, reviewer_id, reviewer_name, comments
)
SELECT
    CAST(listing_id AS UNSIGNED),
    CAST(id AS UNSIGNED),
    CAST(fecha AS DATE),
    CAST(reviewer_id AS UNSIGNED),
    reviewer_name,
    comments
FROM stg_reviews;

--------- # Resumen de lo que tengo hasta ahora: ---------

# clean_listings — ~23.700 filas, 31 columnas limpias y tipadas
# clean_calendar — 8.6 millones de filas, precios y fechas correctos
# clean_reviews — 387.000 filas, sin errores

# El siguiente paso es construir el star schema.

# dim_host
# dim_location
# dim_property_type
# fact_listings  ← con métricas agregadas desde clean_calendar

# REPASO DE LA ARQUITECTURA

# Claves primarias y foráneas en star schema:
# La estructura es:
# dim_location    → location_id  (PRIMARY KEY)
# dim_host        → host_id      (PRIMARY KEY)
# dim_property    → property_type_id (PRIMARY KEY)

# fact_listings   → listing_id   (PRIMARY KEY)
#                 → location_id  (FOREIGN KEY → dim_location)
#                 → host_id      (FOREIGN KEY → dim_host)
#                 → property_type_id (FOREIGN KEY → dim_property)
# Las FK garantizan integridad referencial — no podés tener en la fact un location_id que no exista en dim_location.

# Índices:
# En Power BI los índices son especialmente importantes porque aceleran los JOINs entre tablas. La regla práctica es:

# Las PKs se indexan automáticamente en MySQL
# Las FKs en la fact table conviene indexarlas manualmente

# EJEMPLO DE INDICE
# CREATE INDEX idx_fact_location ON fact_listings(location_id);
# CREATE INDEX idx_fact_host ON fact_listings(host_id);

# El orden correcto de creación es:

# Crear dimensiones primero con sus PKs
# Crear fact table con sus FKs apuntando a las dimensiones
# Crear índices sobre las FKs de la fact table

---------------------------------------------------------------------------
-- CREAMOS LAS DIMENSIONES --
---------------------------------------------------------------------------
CREATE TABLE dim_location (
    location_id INT PRIMARY KEY,
    neighbourhood_cleansed  VARCHAR(100),
    latitude                DECIMAL(9,6),
    longitude               DECIMAL(9,6)
);

INSERT INTO dim_location (location_id, neighbourhood_cleansed, latitude, longitude)
SELECT 
    ROW_NUMBER() OVER (ORDER BY neighbourhood_cleansed),
    neighbourhood_cleansed,
    AVG(latitude),
    AVG(longitude)
FROM clean_listings
GROUP BY neighbourhood_cleansed;

# A diferencia de dim_location, acá el host_id ya existe en los datos — no necesito generarlo con ROW_NUMBER().
CREATE TABLE dim_host (
	host_id BIGINT PRIMARY KEY,
    host_name VARCHAR(100),
    host_since DATE,
    host_is_superhost BOOLEAN,
    host_response_time VARCHAR(50),
    host_response_rate DECIMAL(5,2),
	host_acceptance_rate DECIMAL(5,2),
    host_identity_verified BOOLEAN
    );

# El concepto clave es que necesitás una fila por host, y como un host puede tener múltiples listings, usás DISTINCT para eliminar duplicados.

INSERT INTO dim_host (
    host_id, host_name, host_since, host_is_superhost,
    host_response_time, host_response_rate, host_acceptance_rate,
    host_identity_verified
)
SELECT DISTINCT
    host_id,
    host_name,
    host_since,
    host_is_superhost,
    host_response_time,
    host_response_rate,
    host_acceptance_rate,
    host_identity_verified
FROM clean_listings;

# El INSERT me tiró un error porque estamos queriendo meter la columna host_name, la cual no existe en la tabla clean_listings

-- Agregar la columna a clean_listings
ALTER TABLE clean_listings ADD COLUMN host_name VARCHAR(100);

-- Rellenar desde el staging
UPDATE clean_listings cl
JOIN stg_listings sl ON cl.id = CAST(sl.id AS UNSIGNED)
SET cl.host_name = sl.host_name;

INSERT INTO dim_host (
    host_id, host_name, host_since, host_is_superhost,
    host_response_time, host_response_rate, host_acceptance_rate,
    host_identity_verified
)
SELECT DISTINCT
    host_id,
    host_name,
    host_since,
    host_is_superhost,
    host_response_time,
    host_response_rate,
    host_acceptance_rate,
    host_identity_verified
FROM clean_listings;

SELECT COUNT(*) FROM dim_host;

CREATE TABLE dim_property_type (
	property_type_id  BIGINT PRIMARY KEY,
    property_type           VARCHAR(100),
    room_type               VARCHAR(100),
    bed_type				VARCHAR(50)

);

INSERT INTO dim_property_type (property_type_id, property_type, room_type, bed_type)
SELECT 
    ROW_NUMBER() OVER (ORDER BY property_type, room_type, bed_type),
    property_type,
    room_type,
    bed_type
FROM clean_listings
GROUP BY property_type, room_type, bed_type;

# 93 combinaciones únicas de tipo de propiedad, tipo de habitación y tipo de cama. dim_property_type lista.


# clean_listings tiene neighbourhood_cleansed y dim_location también tiene neighbourhood_cleansed. Esa columna en común es el puente entre las dos tablas.

# Antes de escribir la fact_listings, ejecutá estas dos queries de prueba para verificar que los JOINs funcionan:

# JOIN con dim_location:
SELECT cl.id, dl.location_id
FROM clean_listings cl
JOIN dim_location dl ON cl.neighbourhood_cleansed = dl.neighbourhood_cleansed
LIMIT 5;
		
# JOIN con dim_property_type:
SELECT cl.id, cl.property_type, cl.room_type, dpt.property_type_id
FROM clean_listings cl
JOIN dim_property_type dpt 
    ON cl.property_type = dpt.property_type 
    AND cl.room_type = dpt.room_type
    AND cl.bed_type = dpt.bed_type
LIMIT 5;

# Perfecto, ambos JOINs funcionan correctamente. Ahora tenés todo lo necesario para construir la fact_listings.
# Antes de escribirla, necesitás decidir qué métricas de clean_calendar vas a agregar. Recordá que available = 'f' significa día reservado.
# Las métricas que te propongo calcular son:
  
CREATE TABLE fact_listings (
    -- PK
    listing_id BIGINT PRIMARY KEY,
    
    -- FKs
    host_id BIGINT,
    location_id INT,
    property_type_id BIGINT,
    
    -- Características
    accommodates INT,
    bedrooms INT,
    beds INT,
    bathrooms DECIMAL(4,1),
    
    -- Precios
    price DECIMAL(10,2),
    cleaning_fee DECIMAL(10,2),
    
    -- Métricas de calendario
    dias_totales INT,
    dias_ocupados INT,
    ocupacion_pct DECIMAL(5,2),
    precio_promedio_ocupado DECIMAL(10,2),
    ingreso_potencial_anual DECIMAL(12,2),
    
    -- Métricas de reviews
    number_of_reviews INT,
    review_scores_rating DECIMAL(5,2),
    reviews_per_month DECIMAL(6,2),
    
    -- FK constraints
    FOREIGN KEY (host_id) REFERENCES dim_host(host_id),
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
    FOREIGN KEY (property_type_id) REFERENCES dim_property_type(property_type_id)
);

# Perfecto, la estructura es exactamente la correcta. Se ven las FK configuradas y todos los tipos de dato bien definidos.
# Ahora el INSERT — esta es la query más compleja del proyecto porque combina tres fuentes de datos a la vez. Te la armo:

INSERT INTO fact_listings (
    listing_id, host_id, location_id, property_type_id,
    accommodates, bedrooms, beds, bathrooms,
    price, cleaning_fee,
    dias_totales, dias_ocupados, ocupacion_pct,
    precio_promedio_ocupado, ingreso_potencial_anual,
    number_of_reviews, review_scores_rating, reviews_per_month
)
SELECT 
    cl.id,
    cl.host_id,
    dl.location_id,
    dpt.property_type_id,
    cl.accommodates,
    cl.bedrooms,
    cl.beds,
    cl.bathrooms,
    cl.price,
    cl.cleaning_fee,
    cal.dias_totales,
    cal.dias_ocupados,
    cal.ocupacion_pct,
    cal.precio_promedio_ocupado,
    ROUND(cal.precio_promedio_ocupado * cal.dias_ocupados, 2),
    cl.number_of_reviews,
    cl.review_scores_rating,
    CAST(NULLIF(s.reviews_per_month, '') AS DECIMAL(6,2))
FROM clean_listings cl
JOIN dim_location dl 
    ON cl.neighbourhood_cleansed = dl.neighbourhood_cleansed
JOIN dim_property_type dpt 
    ON cl.property_type = dpt.property_type 
    AND cl.room_type = dpt.room_type
    AND cl.bed_type = dpt.bed_type
JOIN (
    SELECT 
        listing_id,
        COUNT(*) AS dias_totales,
        SUM(CASE WHEN available = 'f' THEN 1 ELSE 0 END) AS dias_ocupados,
        ROUND(SUM(CASE WHEN available = 'f' THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS ocupacion_pct,
        ROUND(AVG(CASE WHEN available = 'f' THEN price END), 2) AS precio_promedio_ocupado
    FROM clean_calendar
    GROUP BY listing_id
) cal ON cl.id = cal.listing_id
JOIN stg_listings s ON cl.id = CAST(s.id AS UNSIGNED);

# Resumen de lo construido:

# dim_host         → 15.536 hosts únicos
# dim_location     → 48 barrios de Buenos Aires
# dim_property_type → 93 combinaciones de tipo de propiedad
# fact_listings    → 23.729 listings con métricas agregadas

# Ahora creá los índices sobre las FK de la fact table para optimizar el rendimiento en Power BI:

CREATE INDEX idx_fact_host ON fact_listings(host_id);
CREATE INDEX idx_fact_location ON fact_listings(location_id);
CREATE INDEX idx_fact_property ON fact_listings(property_type_id);
