# 🏠 Análisis del Mercado Airbnb · Buenos Aires

> *"El mercado premia la escala justa por encima del lujo absoluto."*

Proyecto de análisis de datos end-to-end sobre el mercado de alquileres temporarios en Buenos Aires, sobre un dataset de **23.729 propiedades**. El objetivo: identificar qué tipo de propiedad, en qué barrio y con qué atributos maximiza el retorno para un inversor o gestor de propiedades.

---

## 📁 Estructura del proyecto

```
airbnb-buenos-aires-analysis/
│
├── 01_EDA/
│   └── Airbnb_eda.ipynb        # Análisis exploratorio en Python
├── 02_ETL/
│   └── Airbnb_etl.sql          # Limpieza, transformación y carga en MySQL
├── 03_Dashboard/
│   └── capturas/               # Screenshots del dashboard en Power BI
└── data/
    └── README.md               # Descripción de los datasets utilizados
```

---

## 🔄 Etapas del proyecto

### Etapa 1 — Análisis Exploratorio (EDA)
**Herramientas:** Python · Pandas · Matplotlib · Seaborn · Jupyter

- Exploración del dataset de 23.729 propiedades activas en Buenos Aires
- Análisis de precios, ocupación y ratings por barrio y tipo de habitación
- Identificación de patrones de estacionalidad en ingresos mensuales
- Detección del "sweet spot" de rentabilidad por perfil de propiedad

### Etapa 2 — ETL & Data Warehouse
**Herramientas:** MySQL · SQL

- Limpieza y normalización del dataset fuente
- Construcción de un **star schema** con `fact_listings` como tabla central
- 4 tablas dimensionales: `dim_host_v2`, `dim_property_type_v2`, `dim_location_v2`, `Calendario`
- Tabla de medidas DAX separada con +15 métricas calculadas (Score de Inversión, Ratio Valor/Precio, Ingreso Potencial, entre otras)

### Etapa 3 — Dashboard en Power BI
**Herramientas:** Power BI · DAX

4 páginas interactivas con filtros por barrio y año:

| Página | Descripción |
|---|---|
| Resumen General | KPIs globales, mapa de propiedades, distribución por tipo y evolución anual |
| Análisis de Atributos | Ingreso y ocupación por tipo de habitación · relación Rating vs Precio |
| Análisis Geográfico | Mapa de ocupación por barrio · top 10 barrios por precio · estacionalidad |
| Precio vs. Valoraciones | Top barrios por rating · matriz precio-ocupación-rating |

---

## 📊 Hallazgo principal

### El "Sweet Spot" de la rentabilidad en Buenos Aires

El análisis revela una paradoja: **los barrios más caros no son los más rentables**.

- El **Top 10 por precio** incluye zonas como Puerto Madero y Villa Gral. Mitre
- Pero el **Top 10 por ocupación** lo lideran Almagro, Belgrano y Villa Crespo
- Las propiedades con mayor ingreso potencial no son las de tarifa extrema, sino los **Entire home/apt orientados a grupos de 3–5 huéspedes** (77% de la oferta)

**Conclusión estratégica:** Para un inversor, el negocio óptimo en Buenos Aires está en unidades completas, preparadas para familias o grupos chicos, ubicadas en el corredor residencial-comercial consolidado (Almagro · Villa Crespo · Palermo). Esos atributos garantizan una ocupación sostenida superior al 50–60% con una tarifa competitiva que maximiza el ingreso total mensual.

---

## 🔑 Otros hallazgos clave

- Almagro, Belgrano y Villa Crespo lideran en noches ocupadas
- **Entire home/apt** representa el 77% de la oferta y sostiene la facturación general
- Grupos de 3–5 huéspedes generan los valores más altos de ingreso potencial
- Los barrios más caros por noche (Villa Gral. Mitre, Puerto Madero) no aparecen entre los líderes de ocupación

---

## 🛠️ Stack técnico

![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-150458?style=flat-square&logo=pandas&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=flat-square&logo=powerbi&logoColor=black)

---

## 📂 Datos

El dataset proviene de **Inside Airbnb** ([insideairbnb.com](http://insideairbnb.com)), un proyecto independiente que recopila datos públicos de listings de Airbnb por ciudad.

> Los archivos CSV no están incluidos en el repositorio por su tamaño. El dataset original está disponible en el portal mencionado.

---

## 👤 Autor

**Nicolás Acevedo**  
Data Analyst · E-commerce & Digital

[![LinkedIn](https://img.shields.io/badge/LinkedIn-nicolas--acevedo-0077B5?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/nicolas-acevedo-)
[![Portfolio](https://img.shields.io/badge/Portfolio-nacevedo--data.github.io-00c8ff?style=flat-square&logo=github&logoColor=white)](https://nacevedo-data.github.io)
[![Email](https://img.shields.io/badge/Email-acevedonicolas83@gmail.com-D14836?style=flat-square&logo=gmail&logoColor=white)](mailto:acevedonicolas83@gmail.com)
