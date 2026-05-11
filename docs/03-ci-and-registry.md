# CI and registry guide

The goal is to move from manual container builds to repeatable, policy-controlled image builds.

## Recommended workflow

1. Developers work on branches.
2. Merge requests build images without pushing them.
3. Protected `main` builds and pushes `:sha-<short-sha>` images.
4. Git tags build and push versioned release images.
5. Manual/web container pipelines can push branch-scoped images named `:<branch-slug>-<short-sha>`.
6. Production analyses use version tags or digests, not unreviewed local images.

## GitLab CI

The GitLab CI layout follows this pattern:

```text
.gitlab-ci.yml
.gitlab/ci/variables.yml
.gitlab/ci/templates/kaniko.yml
.gitlab/ci/containers.yml
scripts/kaniko-build.sh
```

The top-level file only defines workflow rules and includes the CI fragments.

The Kaniko template runs:

```bash
sh scripts/kaniko-build.sh
```

The script supports:

- `BUILD_CONTEXT`
- `DOCKERFILE_PATH`
- `IMAGE_DESTINATION`
- `IMAGE_EXTRA_DESTINATIONS`
- `IMAGE_NO_PUSH=true`
- `KANIKO_CACHE=true`
- `KANIKO_CACHE_REPO`
- `EXTRA_KANIKO_ARGS`

When `IMAGE_NO_PUSH=true`, the script disables Kaniko layer caching unless
`KANIKO_CACHE_REPO` is set. Kaniko requires an explicit cache repository for
cached no-push builds.

## GitLab image outputs

On `main`:

```text
codecr.jlab.org/<namespace>/<project>/root-python-analysis:sha-<short-sha>
codecr.jlab.org/<namespace>/<project>/root-cpp-analysis:sha-<short-sha>
```

On manual/web pipeline with `CI_INPUT_PIPELINE_TYPE=containers` from a non-main branch:

```text
codecr.jlab.org/<namespace>/<project>/root-python-analysis:<branch-slug>-<short-sha>
codecr.jlab.org/<namespace>/<project>/root-cpp-analysis:<branch-slug>-<short-sha>
```

On tag `v1.0.0`:

```text
codecr.jlab.org/<namespace>/<project>/root-python-analysis:v1.0.0
codecr.jlab.org/<namespace>/<project>/root-cpp-analysis:v1.0.0
```

## GitHub Actions / GHCR

The GitHub workflow publishes SHA-tagged images to GHCR on `main`, version-tagged images on Git tags, and SHA-tagged images on manual dispatch. It deliberately does not publish `latest`.

Pull requests build but do not push.

Image names:

```text
ghcr.io/<owner>/<repo>-root-python-analysis:<version-tag-or-sha-tag>
ghcr.io/<owner>/<repo>-root-cpp-analysis:<version-tag-or-sha-tag>
```

## Provenance labels

Both CI systems add or can add OCI labels such as:

```text
org.opencontainers.image.source
org.opencontainers.image.revision
org.opencontainers.image.description
```

These should be treated as part of the scientific provenance story, but not as a replacement for storing the runtime command, config file, and input identifiers.

## Release recommendation

For production training examples, prefer:

```bash
git tag v0.1.0
git push origin v0.1.0
```

Then teach users to pull:

```bash
docker pull ghcr.io/<owner>/<repo>-root-python-analysis:v0.1.0
```

or:

```bash
apptainer pull root-python-analysis_v0.1.0.sif docker://ghcr.io/<owner>/<repo>-root-python-analysis:v0.1.0
```
