FROM rocker/r-ver:4.5.2

RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libsodium-dev \
    libicu-dev \
    cmake \
    make \
    && rm -rf /var/lib/apt/lists/*

RUN R -e "install.packages(c('plumber', 'tidyverse', 'tidymodels', 'ranger', 'arrow'), repos='https://cloud.r-project.org')"

RUN apt-get update && apt-get install -y \
    libfontconfig1-dev \
    libfreetype6-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libpng-dev \
    libtiff-dev \
    libjpeg-dev \
    libzmq3-dev \
    zlib1g-dev \
    pkg-config \
    libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

RUN Rscript -e 'p <- c("plumber", "tidyverse", "tidymodels", "ranger", "arrow"); missing <- p[!sapply(p, requireNamespace, quietly = TRUE)]; if (length(missing)) install.packages(missing, repos="https://cloud.r-project.org"); stopifnot(all(sapply(p, requireNamespace, quietly = TRUE)))'

WORKDIR /app

COPY plumber.R .
COPY final_model.rds .
COPY data/nba_2025_26.parquet data/nba_2025_26.parquet

EXPOSE 8000

CMD ["R", "-e", "plumber::plumb('plumber.R')$run(host='0.0.0.0', port=8000)"]