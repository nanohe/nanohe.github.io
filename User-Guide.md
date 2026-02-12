# User Guide

## Sample Article Deployment Log

```bash
nanohe@Nanos-MacBook-Pro nano-blog % export REMOTE_SERVER="root@82.156.237.95"
nanohe@Nanos-MacBook-Pro nano-blog % ./post-sample-article.sh                 
=== Post Sample-Article to Remote Hexo Blog ===
Found Sample-Article.md in source/_posts/
Building Hexo...
INFO  Validating config
INFO  Deleted database.
INFO  Deleted public folder.
INFO  Validating config
INFO  Start processing
INFO  Files loaded in 96 ms
INFO  Generated: search.xml
INFO  Generated: archives/index.html
INFO  Generated: archives/2025/index.html
INFO  Generated: archives/2026/index.html
INFO  Generated: index.html
INFO  Generated: tags/Spring-Boot/index.html
INFO  Generated: tags/GitHub-Pages/index.html
INFO  Generated: tags/First-Post/index.html
INFO  Generated: tags/Life/index.html
INFO  Generated: tags/Java/index.html
INFO  Generated: tags/Static-Sites/index.html
INFO  Generated: categories/Setup/index.html
INFO  Generated: tags/Deployment/index.html
INFO  Generated: tags/Test/index.html
INFO  Generated: archives/2025/02/index.html
INFO  Generated: archives/2026/02/index.html
INFO  Generated: tags/Hexo/index.html
INFO  Generated: categories/Tutorial/index.html
INFO  Generated: categories/Meta/index.html
INFO  Generated: categories/General/index.html
INFO  Generated: categories/Backend-Development/index.html
INFO  Generated: tags/Blog/index.html
INFO  Generated: js/jquery-3.6.4.min.js
INFO  Generated: fancybox/jquery.fancybox.min.css
INFO  Generated: css/style.css
INFO  Generated: fancybox/jquery.fancybox.min.js
INFO  Generated: css/images/banner.jpg
INFO  Generated: js/script.js
INFO  Generated: 2026/02/12/set-up-programmer-blog/index.html
INFO  Generated: 2025/02/12/Sample-Article/index.html
INFO  Generated: 2026/02/12/hello-world/index.html
INFO  Generated: 2026/02/12/My-First-Post/index.html
INFO  Generated: 2026/02/12/Heox-blog-how-to-post/index.html
INFO  Generated: 2026/02/12/My-Java-Article/index.html
INFO  Generated: 2025/02/12/Hexo-blog-setup-guide/index.html
INFO  35 files generated in 130 ms
Deploying via rsync to root@82.156.237.95:/var/www/nano-blog/public/
root@82.156.237.95's password: 
Transfer starting: 75 files
./
index.html
search.xml
2025/
2025/02/
2025/02/12/
2025/02/12/Hexo-blog-setup-guide/
2025/02/12/Hexo-blog-setup-guide/index.html
2025/02/12/Sample-Article/
2025/02/12/Sample-Article/index.html
2026/
2026/02/
2026/02/12/
2026/02/12/Heox-blog-how-to-post/
2026/02/12/Heox-blog-how-to-post/index.html
2026/02/12/My-First-Post/
2026/02/12/My-First-Post/index.html
2026/02/12/My-Java-Article/
2026/02/12/My-Java-Article/index.html
2026/02/12/hello-world/
2026/02/12/hello-world/index.html
2026/02/12/set-up-programmer-blog/
2026/02/12/set-up-programmer-blog/index.html
archives/
archives/index.html
archives/2025/
archives/2025/index.html
archives/2025/02/
archives/2025/02/index.html
archives/2026/
archives/2026/index.html
archives/2026/02/
archives/2026/02/index.html
categories/
categories/Backend-Development/
categories/Backend-Development/index.html
categories/General/
categories/General/index.html
categories/Meta/
categories/Meta/index.html
categories/Setup/
categories/Setup/index.html
categories/Tutorial/
categories/Tutorial/index.html
css/
css/style.css
css/images/
css/images/banner.jpg
fancybox/
fancybox/jquery.fancybox.min.css
fancybox/jquery.fancybox.min.js
js/
js/jquery-3.6.4.min.js
js/script.js
tags/
tags/Blog/
tags/Blog/index.html
tags/Deployment/
tags/Deployment/index.html
tags/First-Post/
tags/First-Post/index.html
tags/GitHub-Pages/
tags/GitHub-Pages/index.html
tags/Hexo/
tags/Hexo/index.html
tags/Java/
tags/Java/index.html
tags/Life/
tags/Life/index.html
tags/Spring-Boot/
tags/Spring-Boot/index.html
tags/Static-Sites/
tags/Static-Sites/index.html
tags/Test/
tags/Test/index.html

sent 61376 bytes  received 6124 bytes  399172 bytes/sec
total size is 797230  speedup is 11.81
Done! Blog updated on remote server.
nanohe@Nanos-MacBook-Pro nano-blog % 
```
