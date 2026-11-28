# 包裹单号本

留学生整理快递 / 转运 / 朋友代带单号的小工具：记录单号、取件码、驿站，标记「待取 / 运输中 / 已签收」，多人实时同步，可导出 PDF。

- 前端：单个 `index.html`，托管在 GitHub Pages
- 数据库与登录：Supabase（邮箱链接登录 + 白名单，Row Level Security）
- `vendor/`：supabase-js 2.119.0、html2canvas 1.4.1、jsPDF 2.5.1，本地托管，不依赖外部 CDN
