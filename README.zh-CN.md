<div align="center">

<img src="assets/icon.png" width="96" alt="OniScholar">

# OniScholar 排版模板

**学位论文、期刊投稿与课程论文模板**

[**下载 OniScholar**](https://onischolar.com/zh/desktop) · [贡献模板](#贡献模板) · [交流讨论](https://github.com/onischolar/onischolar/discussions)

[English](README.md) · **简体中文** · [繁體中文](README.zh-Hant.md)

<br>

<img src="assets/showcase.png" alt="中文学位论文、IEEE 汇刊与 NeurIPS 审稿稿的排版效果" width="100%">

</div>

<br>

在 OniScholar 中用 Markdown 写作，选一个模板即可导出排版好的 PDF。这里收集学位论文、期刊投稿与课程论文模板，使用 [Typst](https://typst.app) 编写。上图依次为中文学位论文的封面与正文、IEEE 汇刊双栏排版、NeurIPS 带行号的匿名审稿稿。

## 模板

| 模板 | 类别 | 默认引文样式 | 依据 |
|---|---|---|---|
| [中文学位论文（GB 风格）](universities/theses-mainland-china/thesis-zh-gb) | 学位论文 | GB/T 7714—2025 顺序编码制 | 学位论文通用版式 |
| [IEEE 汇刊](journals/international/ieee-trans) | 期刊 | IEEE | IEEE Author Center |
| [NeurIPS 会议论文](conferences/neurips-review) | 会议 | APA | NeurIPS |
| [文章](general/article) | 通用 | 跟随文稿设置 | — |
| [APA 7 学生论文](general/apa-7-student-2026) | 课程论文 | APA | APA Student Paper Setup Guide |
| [MLA 9 研究论文](general/mla-9-paper-2026) | 课程论文 | MLA | MLA Style Center |

这六款已内置在 OniScholar 中，在文稿设置里直接选择即可。在文稿设置中打开「匿名评审」，排出的稿件会按模板的规定隐去作者、单位、致谢等信息，方便直接投稿送审。

## 使用模板

在 OniScholar 的文稿设置里打开模板列表，搜索学校、期刊或会议名称，选中即可使用。

想先改再用，可以把模板目录放进文献库文件夹里的 `Templates` 文件夹。文献库默认在 `~/Documents/OniScholar`，位置见 **设置 → 存储**。与内置模板同名时，你放入的版本优先。

## 模板分类

共 11119 套模板。点开分类可以看到每套模板的引文样式和依据的格式规范。

| 分类 | 数量 |
|---|---:|
| [中文期刊](journals/chinese) | 2102 |
| [国际期刊](journals/international) | 6298 |
| [会议论文](conferences) | 395 |
| [内地高校学位论文](universities/theses-mainland-china) | 568 |
| [港澳台及海外高校学位论文](universities/theses-worldwide) | 1269 |
| [开题、实习与课程报告](universities/reports) | 85 |
| [项目申报与结题](grants) | 386 |
| [通用模板](general) | 16 |

## 模板结构

每个模板是分类目录下的一个目录，目录名即模板 `id`，全仓库不重复，使用小写字母、数字、`.`、`_`、`-`：

```
example-paper/
├── manifest.json   名称、说明、分类、默认引文样式、文稿设置字段
├── template.typ    Typst 模块，定义 oni-template(meta: (:), slots: (:))
├── packages/       可选，随模板附带的 Typst 包
└── LICENSE         可选，不提供时沿用本仓库的 MIT 许可证
```

### template.typ

OniScholar 把文稿拆成几块（slots）交给模板，模板决定每一块放在页面的什么位置。下面是一个能直接使用的最小模板：

```typst
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set page(paper: "a4", margin: 2.5cm, numbering: "1")
  set text(font: if meta.is_cjk { zh-serif } else { latin-serif }, lang: meta.lang_code)
  align(center, text(size: 18pt, meta.title))
  if "abstract" in slots { par[*Abstract.* #slots.abstract] }
  slots.body
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, [References])
    render-bib(slots.bibliography)
  }
}
```

**slots**：作者在文稿里用 `::: abstract` 到 `:::` 包起来的内容，会作为同名的块交给模板。

| 块 | 内容 |
|---|---|
| `body` | 正文 |
| `bibliography` | 参考文献，用 `render-bib` 排版 |
| `abstract`、`abstract-en` | 中文与英文摘要 |
| `acknowledgements`、`appendix`、`declaration` | 致谢、附录、声明 |
| `biography`、`publications` | 作者简介、发表成果 |
| `symbols`、`highlights` | 符号表、研究要点 |

学校有特殊部分时，用 `::: slot:名称` 自定义一个块。匿名评审时要隐去哪些块，由 `manifest.json` 的 `review` 决定。

**meta**：文稿开头 YAML 设置的内容，另外整理好了这些字段：

| 字段 | 内容 |
|---|---|
| `title` | 题目 |
| `authors` | 作者列表，每位作者含 `name` 与 `affiliation` |
| `keywords_list`、`keywords_en_list` | 中英文关键词列表 |
| `lang`、`lang_code`、`is_cjk` | 文稿语言 |
| `is_blind` | 是否为匿名评审稿，此时作者等信息已从 `meta` 中隐去 |

`manifest.json` 里 `params` 声明的字段也会出现在 `meta` 中，未填写时取默认值。

**标准库**：`/__oni__/prelude.typ` 提供学术排版默认样式 `oni-academic-defaults`、字体回退列表 `zh-serif`、`zh-sans`、`zh-kai`、`latin-serif`、`latin-sans`，图表与子图 `oni-figure`、`oni-subfigures`，定理等学术环境 `oni-env`，章节编号 `oni-chapter-numbering`，以及嵌入 PDF 页面（例如学校提供的封面）的 `oni-embed-pdf-pages`；`/__oni__/bib.typ` 提供参考文献排版 `render-bib`。

**Typst 包**：模板可以引用 [Typst Universe](https://typst.app/universe) 的 `@preview` 包。把包放进 `packages/preview/<名称>/<版本>/`，模板在离线时也能排版。

### manifest.json

| 字段 | 说明 |
|---|---|
| `id` | 必填。与目录名一致，以小写字母或数字开头 |
| `name`、`description` | `{ "zh": "...", "en": "..." }`，其中 `name.en` 必填 |
| `class` | 必填。版式类型：`article`（文章）或 `thesis`（学位论文） |
| `category` | 所属分类：`thesis`、`journal`、`coursework`、`report`、`general` |
| `citationStyle` | 默认引文样式的 CSL 编号，例如 `ieee`、`gb-t-7714-2025-numeric`；留空时跟随文稿设置 |
| `lang` | 模板的默认语言，例如 `zh-CN`、`en-US` |
| `version`、`updatedAt` | 模板版本与更新日期 |
| `requires` | 模板需要的最低 OniScholar 版本，例如 `0.18.4`。目录按模板用到的排版功能自动算出，只在需要更高版本时填写 |
| `reference` | 依据的格式规范：`{ "label": "...", "url": "..." }` |
| `params` | 模板读取的设置字段，OniScholar 据此在文稿设置中显示表单 |
| `slotOrder` | 各块在成稿中的先后顺序，必须包含 `body`；脚注等按这个顺序编号 |
| `review` | 匿名评审时隐去的内容：`privateFields` 列出 `meta` 字段，`privateSlots` 列出块。作者、单位、邮箱等常见字段始终会隐去 |

`params` 的每一项包含 `type`（`string`、`boolean` 或 `number`）、`label` 和可选的 `default`。提供 `options` 与 `optionLabels` 时显示为下拉选择，`"setup": true` 的字段会在新建文稿时请作者填写。`slotOrder` 与 `review` 的写法见 [`ieee-trans/manifest.json`](journals/international/ieee-trans/manifest.json)，学位论文封面字段见 [`thesis-zh-gb/manifest.json`](universities/theses-mainland-china/thesis-zh-gb/manifest.json)。

能直接加载的最小 manifest：

```json
{
  "id": "example-paper",
  "name": { "zh": "示例论文", "en": "Example paper" },
  "class": "article",
  "category": "general"
}
```

## 预览与调试

把模板目录放进文献库的 `Templates` 文件夹，在 OniScholar 中打开一篇文稿并选择这个模板。右侧预览会在停笔后自动刷新，排版问题逐条列在预览的**问题**标签页，点击即可定位。也可以让 Codex、Claude Code 直接修改模板文件，下一次预览立即生效。

## 贡献模板

最需要的是**各高校的学位论文模板**。

1. Fork 本仓库，在对应的分类目录下新建模板目录，放入 `manifest.json` 和 `template.typ`。
2. 在 `reference` 中写明依据的格式规范及年份，例如学校研究生院发布的撰写规范。
3. 在 OniScholar 中用一篇示例文稿排版，确认封面、目录、页眉页脚和参考文献都符合规范。
4. 提交 Pull Request，附上排版后的 PDF 截图。
5. 合并后，到 [onischolar/onischolar](https://github.com/onischolar/onischolar) 的 [`community-templates.json`](https://github.com/onischolar/onischolar/blob/main/community-templates.json) 登记，模板即出现在社区目录中。

有问题或想认领某所学校的模板，欢迎到 [Discussions](https://github.com/onischolar/onischolar/discussions) 交流。

模板默认采用 MIT 许可证，模板目录另有说明的除外。
