<div align="center">

<img src="assets/icon.png" width="96" alt="OniScholar">

# OniScholar 排版範本

**學位論文、期刊投稿與課程論文範本**

[**下載 OniScholar**](https://onischolar.com/zh-hant/desktop) · [貢獻範本](#貢獻範本) · [交流討論](https://github.com/onischolar/onischolar/discussions)

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文**

<br>

<img src="assets/showcase.png" alt="中文學位論文、IEEE 彙刊與 NeurIPS 審稿稿的排版效果" width="100%">

</div>

<br>

在 OniScholar 中用 Markdown 寫作，選一個範本即可匯出排版好的 PDF。這裡收集學位論文、期刊投稿與課程論文範本，使用 [Typst](https://typst.app) 編寫。上圖依序為中文學位論文的封面與正文、IEEE 彙刊雙欄排版、NeurIPS 附行號的匿名審稿稿。

## 範本

| 範本 | 類別 | 預設引文樣式 | 依據 |
|---|---|---|---|
| [中文學位論文（GB 風格）](universities/theses-mainland-china/thesis-zh-gb) | 學位論文 | GB/T 7714—2025 順序編碼制 | 學位論文通用版式 |
| [IEEE 彙刊](journals/international/ieee-trans) | 期刊 | IEEE | IEEE Author Center |
| [NeurIPS 會議論文](conferences/neurips-review) | 會議 | APA | NeurIPS |
| [文章](general/article) | 通用 | 跟隨文稿設定 | — |
| [APA 7 學生論文](general/apa-7-student-2026) | 課程論文 | APA | APA Student Paper Setup Guide |
| [MLA 9 研究論文](general/mla-9-paper-2026) | 課程論文 | MLA | MLA Style Center |

這六款已內建於 OniScholar，在文稿設定裡直接選擇即可。在文稿設定中開啟「匿名評審」，排出的稿件會依範本的規定隱去作者、單位、致謝等資訊，方便直接投稿送審。

## 使用範本

在 OniScholar 的文稿設定裡打開範本列表，搜尋學校、期刊或會議名稱，選取即可使用。

想先改再用，可以把範本目錄放進文獻庫資料夾裡的 `Templates` 資料夾。文獻庫預設位於 `~/Documents/OniScholar`，位置見 **設定 → 儲存**。與內建範本同名時，你放入的版本優先。

## 範本分類

共 10890 套範本。點開分類可以看到每套範本的引文樣式和依據的格式規範。

| 分類 | 數量 |
|---|---:|
| [中文期刊](journals/chinese) | 2096 |
| [國際期刊](journals/international) | 6075 |
| [會議論文](conferences) | 395 |
| [內地高校學位論文](universities/theses-mainland-china) | 568 |
| [港澳臺及海外學位論文](universities/theses-worldwide) | 1269 |
| [開題、實習與課程報告](universities/reports) | 85 |
| [計畫申請與結案](grants) | 386 |
| [通用範本](general) | 16 |

## 範本結構

每個範本是分類目錄下的一個目錄，目錄名即範本 `id`，全儲存庫不重複，使用小寫字母、數字、`.`、`_`、`-`：

```
example-paper/
├── manifest.json   名稱、說明、分類、預設引文樣式、文稿設定欄位
├── template.typ    Typst 模組，定義 oni-template(meta: (:), slots: (:))
├── packages/       可選，隨範本附帶的 Typst 套件
└── LICENSE         可選，不提供時沿用本儲存庫的 MIT 授權條款
```

### template.typ

OniScholar 把文稿拆成幾塊（slots）交給範本，範本決定每一塊放在頁面的什麼位置。下面是一個能直接使用的最小範本：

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

**slots**：作者在文稿裡用 `::: abstract` 到 `:::` 包起來的內容，會作為同名的區塊交給範本。

| 區塊 | 內容 |
|---|---|
| `body` | 正文 |
| `bibliography` | 參考文獻，用 `render-bib` 排版 |
| `abstract`、`abstract-en` | 中文與英文摘要 |
| `acknowledgements`、`appendix`、`declaration` | 致謝、附錄、聲明 |
| `biography`、`publications` | 作者簡介、發表成果 |
| `symbols`、`highlights` | 符號表、研究要點 |

學校有特殊部分時，用 `::: slot:名稱` 自訂一個區塊。匿名評審時要隱去哪些區塊，由 `manifest.json` 的 `review` 決定。

**meta**：文稿開頭 YAML 設定的內容，另外整理好了這些欄位：

| 欄位 | 內容 |
|---|---|
| `title` | 題目 |
| `authors` | 作者列表，每位作者含 `name` 與 `affiliation` |
| `keywords_list`、`keywords_en_list` | 中英文關鍵字列表 |
| `lang`、`lang_code`、`is_cjk` | 文稿語言 |
| `is_blind` | 是否為匿名評審稿，此時作者等資訊已從 `meta` 中隱去 |

`manifest.json` 裡 `params` 宣告的欄位也會出現在 `meta` 中，未填寫時取預設值。

**標準函式庫**：`/__oni__/prelude.typ` 提供學術排版預設樣式 `oni-academic-defaults`、字型回退清單 `zh-serif`、`zh-sans`、`zh-kai`、`latin-serif`、`latin-sans`，圖表與子圖 `oni-figure`、`oni-subfigures`，定理等學術環境 `oni-env`，章節編號 `oni-chapter-numbering`，以及嵌入 PDF 頁面（例如學校提供的封面）的 `oni-embed-pdf-pages`；`/__oni__/bib.typ` 提供參考文獻排版 `render-bib`。

**Typst 套件**：範本可以引用 [Typst Universe](https://typst.app/universe) 的 `@preview` 套件。把套件放進 `packages/preview/<名稱>/<版本>/`，範本離線時也能排版。

### manifest.json

| 欄位 | 說明 |
|---|---|
| `id` | 必填。與目錄名一致，以小寫字母或數字開頭 |
| `name`、`description` | `{ "zh": "...", "en": "..." }`，其中 `name.en` 必填 |
| `class` | 必填。版式類型：`article`（文章）或 `thesis`（學位論文） |
| `category` | 所屬分類：`thesis`、`journal`、`coursework`、`report`、`general` |
| `citationStyle` | 預設引文樣式的 CSL 編號，例如 `ieee`、`gb-t-7714-2025-numeric`；留空時跟隨文稿設定 |
| `lang` | 範本的預設語言，例如 `zh-CN`、`en-US` |
| `version`、`updatedAt` | 範本版本與更新日期 |
| `requires` | 範本需要的最低 OniScholar 版本，例如 `0.18.4`。目錄依範本用到的排版功能自動算出，只在需要更高版本時填寫 |
| `reference` | 依據的格式規範：`{ "label": "...", "url": "..." }` |
| `params` | 範本讀取的設定欄位，OniScholar 據此在文稿設定中顯示表單 |
| `slotOrder` | 各區塊在成稿中的先後順序，必須包含 `body`；註腳等依此順序編號 |
| `review` | 匿名評審時隱去的內容：`privateFields` 列出 `meta` 欄位，`privateSlots` 列出區塊。作者、單位、電子郵件等常見欄位一律會隱去 |

`params` 的每一項包含 `type`（`string`、`boolean` 或 `number`）、`label` 和可選的 `default`。提供 `options` 與 `optionLabels` 時顯示為下拉選單，`"setup": true` 的欄位會在新建文稿時請作者填寫。`slotOrder` 與 `review` 的寫法見 [`ieee-trans/manifest.json`](journals/international/ieee-trans/manifest.json)，學位論文封面欄位見 [`thesis-zh-gb/manifest.json`](universities/theses-mainland-china/thesis-zh-gb/manifest.json)。

能直接載入的最小 manifest：

```json
{
  "id": "example-paper",
  "name": { "zh": "範例論文", "en": "Example paper" },
  "class": "article",
  "category": "general"
}
```

## 預覽與除錯

把範本目錄放進文獻庫的 `Templates` 資料夾，在 OniScholar 中打開一篇文稿並選擇這個範本。右側預覽會在停筆後自動更新，排版問題逐條列在預覽的 **「問題」分頁**，點擊即可定位。也可以讓 Codex、Claude Code 直接修改範本檔案，下一次預覽立即生效。

## 貢獻範本

最需要的是**各大專院校的學位論文範本**。

1. Fork 本儲存庫，在對應的分類目錄下新建範本目錄，放入 `manifest.json` 與 `template.typ`。
2. 在 `reference` 中寫明依據的格式規範及年份，例如學校研究所發布的撰寫規範。
3. 在 OniScholar 中用一篇範例文稿排版，確認封面、目錄、頁首頁尾與參考文獻都符合規範。
4. 提交 Pull Request，附上排版後的 PDF 截圖。
5. 合併後，到 [onischolar/onischolar](https://github.com/onischolar/onischolar) 的 [`community-templates.json`](https://github.com/onischolar/onischolar/blob/main/community-templates.json) 登記，範本即會出現在社群目錄中。

有問題或想認領某所學校的範本，歡迎到 [Discussions](https://github.com/onischolar/onischolar/discussions) 交流。

範本預設採用 MIT 授權條款，範本目錄另有說明者除外。
