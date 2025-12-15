# README

This README would normally document whatever steps are necessary to get the
application up and running.

## Background jobs

### Default (recommended): Solid Queue (Postgres)

This template defaults to Solid Queue for Active Job.

- **Development**: `config.active_job.queue_adapter` defaults to `:solid_queue`.
- **Production**: `config.active_job.queue_adapter = :solid_queue`.

Run a worker locally:

```sh
bin/jobs
```

If you use `Procfile.dev`, the `worker` process runs `bin/jobs`.

### Opt-in: Sidekiq (Redis)

Sidekiq is supported as an opt-in adapter for apps that want Redis-backed queues.

- **Enable**: set `USE_SIDEKIQ=1`
- **Run**: start Redis + Sidekiq (for example via your own Procfile)

Note: the template does not start Redis/Sidekiq by default.

## Media processing

### Thumbnails and previews

Media processing is implemented via Active Job jobs (see `GenerateThumbnailsJob` and
`GenerateOfficePreviewJob`). They will run on whichever Active Job adapter you have
configured (Solid Queue by default, Sidekiq if opted-in).

### Opt-in: Office document previews (LibreOffice + ImageMagick)

`GenerateOfficePreviewJob` shells out to system binaries.

- **Required**: LibreOffice (`soffice`) and ImageMagick (`convert` or `magick`).
- **Config**: you can point to binaries using `SOFFICE_BIN` and `CONVERT_BIN`.

If you deploy to a container-based platform (including Fly.io), make sure your image
includes these packages if you want Office previews enabled.

## Deployment notes (Fly.io)

Fly typically runs one or more processes.

- **Web**: run Puma.
- **Worker**: run `bin/jobs` (recommended for most apps).

For very small deployments you can also run the Solid Queue supervisor inside Puma
by setting `SOLID_QUEUE_IN_PUMA=true`, but separating `web` and `worker` is clearer
and scales better.

Things you may want to cover:

- Ruby version

- System dependencies

- Configuration

- Database creation

- Database initialization

- How to run the test suite

- Services (job queues, cache servers, search engines, etc.)

- Deployment instructions

- ...
