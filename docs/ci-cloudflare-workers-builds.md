# Cloudflare Workers Builds CI (qg-frontend-v2)

CI checks run from `scripts/ci-checks.sh`. GitHub Actions and Cloudflare Workers Builds both call `scripts/ci-provider.sh`.

## Pilot Worker (`qg-frontend-v2-ci-pilot`)

Connect **only** `QueerGlobal/qg-frontend-v2`. Do not attach this Worker to any production site.

| Setting | Value |
| --- | --- |
| Build command | `CI_PROVIDER=cloudflare bash scripts/ci-provider.sh` |
| Deploy command | `bash scripts/cf-noop-deploy.sh` |
| Preview builds | On (pull requests) |
| Production branch | `main` |
| Routes / custom domains | None |
| workers.dev | Off |

This port is **CI only**; the deploy step is a no-op.

## Local verification

```bash
bash scripts/ci-provider.sh
CI_PROVIDER=cloudflare bash scripts/ci-provider.sh
```