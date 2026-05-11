CONTAINER_RUNTIME ?= docker
PYTHON_IMAGE ?= root-python-analysis:dev
CPP_IMAGE ?= root-cpp-analysis:dev

.PHONY: build-python build-cpp generate-data run-python run-cpp all clean

build-python:
	CONTAINER_RUNTIME=$(CONTAINER_RUNTIME) PYTHON_IMAGE=$(PYTHON_IMAGE) ./scripts/build-python.sh

build-cpp:
	CONTAINER_RUNTIME=$(CONTAINER_RUNTIME) CPP_IMAGE=$(CPP_IMAGE) ./scripts/build-cpp.sh

generate-data:
	CONTAINER_RUNTIME=$(CONTAINER_RUNTIME) PYTHON_IMAGE=$(PYTHON_IMAGE) ./scripts/generate-sample-data.sh

run-python:
	CONTAINER_RUNTIME=$(CONTAINER_RUNTIME) PYTHON_IMAGE=$(PYTHON_IMAGE) ./scripts/run-python-analysis.sh

run-cpp:
	CONTAINER_RUNTIME=$(CONTAINER_RUNTIME) CPP_IMAGE=$(CPP_IMAGE) ./scripts/run-cpp-analysis.sh

all: build-python build-cpp generate-data run-python run-cpp

clean:
	rm -f data/*.root output/*.root
