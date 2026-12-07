# 捷创智为建材官网（JVI Tech Rebuild）

> 基于 Astro 4.x 的静态站点，保留旧站 jvitk.com 的 5 页框架，全面替换为捷创智为建材贸易业务。

## 项目代号

JVI-ReBuild-2026

## 技术栈

- Astro 4.x（静态站点生成器）
- 原生 CSS（CSS 变量 + 模块化样式）
- 原生 ES6 JavaScript（少量，无框架）
- 部署：Vercel / 腾讯云静态托管 / 任何静态服务器

## 目录结构

```
/
├── public/                    # 静态资源（图片等）
│   ├── assets/
│   │   ├── image/             # Logo、Banner、Favicon
│   │   └── products/          # 产品图（3 个分类各 3 张）
│   └── robots.txt
├── src/
│   ├── pages/                 # 5 个页面 + 404
│   │   ├── index.astro        首页
│   │   ├── about.astro        关于我们
│   │   ├── products.astro     产品中心
│   │   ├── solutions.astro    解决方案
│   │   ├── contact.astro      联系我们
│   │   └── 404.astro
│   ├── layouts/
│   │   └── BaseLayout.astro   公共布局（Navbar + Footer + 全局样式）
│   ├── components/            # 复用组件
│   └── styles/                # 全局样式（variables.css + common.css）
├── astro.config.mjs
├── package.json
└── tsconfig.json
```

## 本地运行

```bash
# 安装依赖
npm install

# 启动开发服务（默认 http://localhost:4321）
npm run dev

# 构建生产产物（输出到 dist/）
npm run build

# 本地预览生产产物
npm run preview
```

## 部署

`npm run build` 后将 `dist/` 目录上传至静态托管平台即可：

- Vercel：直接连接 Git 仓库，Astro 框架自动识别
- 腾讯云 / 阿里云 OSS：上传 `dist/` 内全部文件
- Nginx：把 `dist/` 配置为 root 目录

## 页面说明

| 页面 | URL | 内容 |
|------|-----|------|
| 首页 | `/` | Hero + 4 数据 + 公司概述 + 使命愿景 + 3 大业务 + 9 条历程 + 4 价值观 + 3 方案入口 + 联系 CTA |
| 关于我们 | `/about` | 公司介绍 + 使命愿景 + 9 条历程 + 服务承诺（替团队/资质） |
| 产品中心 | `/products` | 3 大分类 Tab + 9 个子产品（图文 + 参数） |
| 解决方案 | `/solutions` | 3 大方案（描述 + 核心能力 + 场景标签 + CTA） |
| 联系我们 | `/contact` | 4 联系卡片 + 表单（含校验）+ 地图占位 |

## 素材简化说明

由于素材限制，以下内容做了简化处理（未编造虚假信息）：

- **关于我们 - 核心团队**：未提供团队照片 → 改为「我们的承诺」板块（4 条服务承诺）
- **关于我们 - 资质荣誉**：未提供资质证书 → 删除该区块，避免编造 ISO/3C 等
- **首页/子页 - Banner**：所有页面 Hero 沿用 `banner-home.jpg` 作为底图
- **Logo 反白**：未提供反白版本 → 通过 CSS `filter: brightness(0) invert(1);` 复用主 Logo
- **Favicon**：从主 Logo 直接引用 PNG（占位，正式上线建议生成 .ico）
- **联系我们 - 地图**：未提供地图坐标 → 灰色占位块 + 注脚"坐标待补充"
- **联系我们 - 表单**：未对接后端 → 前端模拟提交并显示成功提示

## 字体

字体声明（CSS 变量）：思源黑体 / 阿里巴巴普惠体 / 苹方 / Noto Sans SC 等系统字体栈，
未引入外链字体，保证零网络资源、首屏极速加载。

## 后续迭代建议

- 补充团队照片后启用「核心团队」区块
- 补充资质证书（ISO/3C 等）后启用「资质荣誉」区块
- 接入企业地图坐标后嵌入高德/百度地图
- 如需表单后端，可对接 Formspree、腾讯云函数或自建后端