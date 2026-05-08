FROM 866383111875.dkr.ecr.us-east-1.amazonaws.com/python-legacy-base:6cfda8ce55d22504eea738089e0e06e0f30879c9

WORKDIR /home/uwsgi

ADD requirements.txt /home/uwsgi/
RUN --mount=type=secret,id=PIP_INDEX_URL \
  PIP_INDEX_URL=${PIP_INDEX_URL:=$(cat /run/secrets/PIP_INDEX_URL)} \
  pip install -r requirements.txt

ADD conman ./conman
ADD setup.py ./
RUN python setup.py -q sdist --dist-dir dist/ install

# Collect static files to the designated STATIC_ROOT directory
# This ensures all static files are in /home/uwsgi/conman/conman-static/
RUN cd conman && python manage.py collectstatic --noinput --settings=conman.settings.prod

# The app identifier to get secrets for from AWS SSM Parameter Store
ARG appname
ENV appname=${appname}

# WSGI parameters to launch the app
ARG module
ENV module=${module}
ARG callable
ENV callable=${callable}

ADD docker_entrypoint_conman.sh /usr/bin/

EXPOSE 8000
ENTRYPOINT ["/usr/bin/docker_entrypoint_conman.sh"]
CMD [""]
