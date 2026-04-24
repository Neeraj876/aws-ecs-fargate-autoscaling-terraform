FROM ubuntu:20.04

ENV FLASK_ENV=development \
    PYTHONPATH=/app/ \
    AWS_DEFAULT_REGION=eu-central-1

RUN apt-get update && \
    apt-get -y install python3-pip && \
    apt-get -y install nano && \
    apt-get -y install curl

ENV APP_HOME=/app
RUN mkdir $APP_HOME

COPY requirements.txt /app/requirements.txt
RUN pip install -r /app/requirements.txt

COPY docker-entrypoint-app.sh $APP_HOME/docker-entrypoint-app.sh

COPY api/ $APP_HOME/api
COPY command/ $APP_HOME/command
COPY main.py $APP_HOME/main.py
COPY tests/ $APP_HOME/tests
COPY pytest.ini $APP_HOME/pytest.ini
COPY .flake8 $APP_HOME/.flake8

RUN addgroup --system app && adduser --system --group app
RUN chown -R app:app $APP_HOME
WORKDIR $APP_HOME
USER app

ENTRYPOINT ["bash","docker-entrypoint-app.sh"]
