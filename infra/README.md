# qntm.rorads.com

Private S3 bucket (`qntm-exhib-prod-249085384162`, versioned) behind CloudFront
with OAC, ACM certificate in us-east-1, Route 53 alias in the `rorads.com` zone.
No CloudFront Function: `default_root_object` serves `/`. Tagged
`project=qntm-exhib`, `environment=prod`.

    aws login --profile hub          # session for the personal-admin-tf profile
    terraform init && terraform apply

**Pages and code:** run `npm run build`, commit `dist/` and push to `main`.
`.github/workflows/deploy.yml` checks that `dist/` matches the source, then
uploads it. Its role (`qntm-exhib-deploy`) can't touch `media/`.

**Photos and audio** aren't in git, so they need a Mac that has
`offline_pictures/`: run `infra/deploy.sh` from the repo root.

`deploy.sh` syncs `offline_pictures/` to `media/` and `dist/` to the bucket
root, then invalidates `/*`.

State: `s3://pa-cloud-ops-tfstate-249085384162/qntm-exhib/prod/terraform.tfstate`.
