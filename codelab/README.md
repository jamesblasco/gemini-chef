# Google Codelabs (`claat`) Build & Hosting Guide

This folder contains the `claat`-ready Google Codelab source for the **Chef Gemini 90-Minute Workshop**: [`chef-gemini-workshop.md`](chef-gemini-workshop.md).

## 1. Install `claat`

- **macOS (Apple Silicon / arm64 — recommended via Go):**
  ```bash
  brew install go
  GOBIN=/opt/homebrew/bin go install github.com/googlecodelabs/tools/claat@latest
  ```
- **Linux / Windows / Intel macOS:** Download the prebuilt binary from [googlecodelabs/tools releases](https://github.com/googlecodelabs/tools/releases) and place `claat` on your `PATH`.

## 2. Export & Preview Locally

```bash
cd codelab

# Export static HTML/CSS/JS into ./chef-gemini-workshop/
claat export chef-gemini-workshop.md

# Preview locally at http://localhost:9090/chef-gemini-workshop/
claat serve
```

## 3. Deploy Anywhere

`claat export` generates a self-contained static site in `codelab/chef-gemini-workshop/` that you can host on:
- **Firebase Hosting** (`firebase deploy --only hosting`)
- **GitHub Pages** (publish `codelab/chef-gemini-workshop/` from a GitHub Action or `gh-pages` branch)
- **Cloudflare Pages / Netlify** (set publish directory to `codelab/chef-gemini-workshop`)
