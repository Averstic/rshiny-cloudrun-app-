FROM rocker/r-ver:4.4.2

# install2.r ships with the rocker images. --error turns a failed install into
# a failed build, instead of quietly producing an image with no shiny in it.
RUN install2.r --error --skipinstalled shiny

WORKDIR /app
COPY app.R .

# Run as a non-root user. Cloud Run does not require this, but it costs
# nothing and limits the blast radius of a container escape.
RUN useradd --create-home --uid 1000 appuser
USER appuser

# Cloud Run injects PORT (default 8080). The default here is only a fallback
# for `docker run` locally.
ENV PORT=8080
EXPOSE 8080

# Bind to 0.0.0.0, NOT 127.0.0.1, or Cloud Run health checks will never pass.
# Shell form so ${PORT} is read at runtime rather than baked in at build time.
CMD exec R -e "shiny::runApp('/app', host = '0.0.0.0', port = as.integer(Sys.getenv('PORT')))"
