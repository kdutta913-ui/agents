FROM python:3.11-slim AS dependencies
ENV VIRTUAL_ENV=/opt/venv
RUN python -m venv $VIRTUAL_ENV
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
WORKDIR /app
COPY requirements.txt ./requirements.txt
COPY constraints.txt ./constraints.txt
RUN pip install --no-cache-dir --upgrade -c constraints.txt pip setuptools wheel jaraco.context
RUN pip install --no-cache-dir -r requirements.txt -c constraints.txt

FROM python:3.11-slim AS runtime
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
WORKDIR /app
RUN groupadd --system app && useradd --system --gid app --create-home app
COPY constraints.txt /tmp/constraints.txt
RUN /usr/local/bin/python -m pip install --no-cache-dir --upgrade \
      -c /tmp/constraints.txt pip setuptools wheel jaraco.context \
    && rm /tmp/constraints.txt
COPY --from=dependencies /opt/venv /opt/venv
RUN /usr/local/bin/python -m pip show setuptools \
    && /opt/venv/bin/python -m pip show setuptools
COPY --chown=app:app app ./app
COPY --chown=app:app ui ./ui
USER app

FROM runtime AS api
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

FROM runtime AS ui
EXPOSE 8501
CMD ["streamlit", "run", "ui/app.py", "--server.address=0.0.0.0", "--server.port=8501"]

