---
title: Useful macOS Commands
date: 2026-02-13
categories:
  - Tutorial
tags:
  - macOS
  - Terminal
  - Commands
---

## Get IP Information

Check your public IP address and location information:

```bash
curl -s https://ipinfo.io/json
```

Example output:
```json
{
  "ip": "39.144.101.6",
  "city": "Shanghai",
  "region": "Shanghai",
  "country": "CN",
  "loc": "31.2222,121.4581",
  "org": "AS134810 China Mobile Group JiLin communications corporation",
  "postal": "200000",
  "timezone": "Asia/Shanghai",
  "readme": "https://ipinfo.io/missingauth"
}
```
