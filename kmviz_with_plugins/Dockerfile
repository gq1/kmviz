FROM tlemane/kmviz:0.7.3

RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*
ENV PIP_SRC=/opt/
RUN pip install -e "git+https://github.com/tlemane/kmviz.git#subdirectory=plugins/kmviz_instance_plugin&egg=kmviz_instance_plugin"

# executor 23.2 imports the stdlib 'pipes' module, removed in Python 3.13.
# It only uses pipes.quote, which shlex provides.
RUN sed -i 's/^import pipes$/import shlex as pipes/' \
    "$(python -c 'import importlib.util; print(importlib.util.find_spec("executor").origin)')" \
    && python -c "import executor"

# dataclass-wizard 0.22 imports dataclasses._create_fn, removed in Python 3.13.
# dash[diskcache] provides the default callback cache backend; dash stays pinned
# to the base image version because dash_daq breaks on dash >= 3.
# redis is required by the redis cache backends configured in config.toml.
RUN pip install --no-cache-dir -U "dataclass-wizard>=0.30.1" "dash[diskcache]==2.18.2" redis \
    && python -c "import kmviz.api, kmviz.init"

# kmviz 0.7.3: Plugin.notifiers() has no return statement, so config loading
# fails with "'NoneType' object is not iterable" for plugins not overriding it.
RUN sed -i '/:returns: The notifiers implemented by the plugin/{n;s/^\( *\)"""$/\1"""\n\1return []/}' \
    "$(python -c 'import importlib.util; print(importlib.util.find_spec("kmviz.core.plugin").origin)')" \
    && python -c "from kmviz.core.plugin import KmVizPlugin; assert KmVizPlugin().notifiers() == []"

