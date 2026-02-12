# User Guide

## Nano Dev Blog

**Blog URL:** http://82.156.237.95:4000/

---

## Cursor IDE: Post Article

**New, Edit and Preview** via the path below:

```
/Users/nanohe/nano-blog/source/_posts/My-Sample_Article.md
```

**Post to 82.156.237.95:4000** via the terminal command below:

```bash
nanohe@Nanos-MacBook-Pro nano-blog % ./post-sample-article.sh My-Sample_Article.md
```

---

## Cursor IDE: Delete Article

**Delete an article** by its URL path or slug:

```bash
nanohe@Nanos-MacBook-Pro nano-blog % ./delete-sample-article.sh /2026/02/12/Web-Game-Design-Learning-Path/
# or with just the slug:
nanohe@Nanos-MacBook-Pro nano-blog % ./delete-sample-article.sh Web-Game-Design-Learning-Path
```

The script removes the source file from `source/_posts/`, rebuilds Hexo, and deploys (rsync by default; use `git` as second arg for git deploy).
