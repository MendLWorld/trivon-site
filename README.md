# trivon.ai website

- `site/` is exactly what is served at https://www.trivon.ai. A push to `main` that touches `site/` publishes it (GitHub Actions, `.github/workflows/deploy.yml`).
- The deploy uses AWS role `trivon-site-deploy`, trusted only for this repo's `main` branch, allowed only to write the `trivon-ai-web` bucket and clear CloudFront `EVVPY478FFHFQ`. No keys are stored.
- `*.html` pages are also published without `.html` (`/intake`, `/tools/follow-up-tracker`).
- `lambda/` holds the questionnaire server source and its tests. It is NOT deployed by this repo.
