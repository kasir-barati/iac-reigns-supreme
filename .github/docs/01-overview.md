# 01 — Overview

## What this branch does

- Terraform creates an S3 bucket with **Static Website Hosting** enabled.
- The bucket is made publicly readable via a bucket policy.
- A GitHub Action builds the Vite app and syncs `app/dist/` to the bucket on every push to `reactjs`.
- You open the website at `http://<bucket-name>.s3-website.eu-central-1.amazonaws.com`.

## The client-side routing trick

React Router does routing in the browser. But when a visitor types `http://.../about` directly, the request goes to S3 first, and S3 has no `about` key. Two ways to solve that:

1. Configure the S3 website's `error_document` to point at `index.html`. S3 returns `index.html` with a `404` HTTP status; the browser still renders it, React Router reads `location.pathname` (`/about`), and the About page renders.
2. Use a CDN like CloudFront with a routing rewrite.

We use (1). Cheaper and simpler. The trade-off is that legitimate 404s (a real missing asset) also return `index.html`, so make sure asset URLs are correct.

## Why S3 Static Website Hosting and not CloudFront

CloudFront gives HTTPS, edge caching, and proper 404 handling. But it costs a bit more, needs a certificate, and is more moving parts. For a two-page demo, plain S3 Static Website Hosting is enough.

## Security note

The bucket is world-readable — anyone can `GET` any object in it. Do not put anything sensitive there. The account-level `BlockPublicAccess` defaults are relaxed **only for this one bucket** via `aws_s3_bucket_public_access_block`.
