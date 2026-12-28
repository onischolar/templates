#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = slots.at(k, default: [])
  let mode = meta.at("plan_type", default: "revision")
  set document(title: "报告正文", author: ())
  set page(paper: "a4", margin: 25mm, header: none, footer: none, numbering: none)
  set text(font: zh-serif, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  show heading: set text(font: zh-sans, size: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): it => {
    set par(first-line-indent: 0pt)
    show figure.caption: set block(sticky: true)
    it
  }
  show figure.where(kind: image): set block(above: 8pt, below: 8pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt)
  let part(n, title, id) = {
    heading(level: 1, [#numbering("一", n)、#title])
    get(id)
  }
  align(center, text(font: zh-sans, size: 16pt, weight: "bold", [报告正文]))
  if mode == "young_ab" or mode == "innovative" {
    part(1, [研究方向], "direction")
    part(2, [结合国内外研究现状，说明研究工作的学术思想和科学意义（限两个页面）], "significance")
    part(3, [研究内容、研究方案及预期目标（限两个页面）], "plan")
    part(4, [年度研究计划], "annual")
    if mode == "innovative" { part(5, [研究队伍的组成情况], "team") }
  } else if mode == "excellent" {
    part(1, [五年拟开展的研究工作（包括主要研究方向、关键科学问题与研究内容）], "direction")
    part(2, [研究方案（包括骨干成员之间的分工及合作方式、学科交叉融合研究计划等）], "plan")
    part(3, [年度研究计划], "annual")
    part(4, [五年预期目标和可能取得的重大突破等], "expected")
    part(5, [研究队伍的组成情况], "team")
  } else if mode == "key" {
    get("body")
    part(1, [研究的难点和在实施过程中可能遇到的问题（或仪器研制风险），拟采用的研究（研制）方案和技术路线], "plan")
    part(2, [项目主要参与者分工，合作研究单位（如有）之间的关系与分工，重大项目还需说明课题之间的关联], "team")
    part(3, [详细的年度研究（研制）计划], "annual")
  } else {
    get("body")
  }
  let bib = get("bibliography")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) and bib != [] and bib != none {
    heading(level: 1)[参考文献]
    render-bib(bib)
  }

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if mode not in ("young_ab","innovative","excellent") {
    omitted-field-notice(
      (
      "direction",
    ),
      "Choose Young Scientists A/B, Innovative Research Group, or Excellent Research Group to review research direction.",
      "请切换“青年A/B”“创新群体”或“卓越群体”查看研究方向。",
      "請切換“青年A/B”“創新群體”或“卓越群體”查看研究方向。",
      "Choose Young Scientists A/B, Innovative Research Group, or Excellent Research Group to review research direction.",
      "Choose Young Scientists A/B, Innovative Research Group, or Excellent Research Group to review research direction.",
    )
  }
  if mode not in ("young_ab","innovative") {
    omitted-field-notice(
      (
      "significance",
    ),
      "Choose Young Scientists A/B or Innovative Research Group to review scientific significance.",
      "请切换“青年A/B”或“创新群体”查看科学意义。",
      "請切換“青年A/B”或“創新群體”查看科學意義。",
      "Choose Young Scientists A/B or Innovative Research Group to review scientific significance.",
      "Choose Young Scientists A/B or Innovative Research Group to review scientific significance.",
    )
  }
  if mode == "revision" {
    omitted-field-notice(
      (
      "plan",
      "annual",
    ),
      "Choose the applicable project type (Key and related, Young Scientists A/B, Innovative or Excellent Research Group) to view the research plan and annual plan.",
      "请切换实际项目类别（重点及同式项目、青年A/B、创新群体或卓越群体）查看研究及年度计划。",
      "請切換實際項目類別（重點及同式項目、青年A/B、創新群體或卓越群體）查看研究及年度計劃。",
      "Choose the applicable project type (Key and related, Young Scientists A/B, Innovative or Excellent Research Group) to view the research plan and annual plan.",
      "Choose the applicable project type (Key and related, Young Scientists A/B, Innovative or Excellent Research Group) to view the research plan and annual plan.",
    )
  }
  if mode != "excellent" {
    omitted-field-notice(
      (
      "expected",
    ),
      "Choose Excellent Research Group to review expected results.",
      "请切换“卓越群体”查看预期目标。",
      "請切換“卓越群體”查看預期目標。",
      "Choose Excellent Research Group to review expected results.",
      "Choose Excellent Research Group to review expected results.",
    )
  }
  if mode not in ("key","innovative","excellent") {
    omitted-field-notice(
      (
      "team",
    ),
      "Choose Key and related projects, Innovative Research Group, or Excellent Research Group to review team information.",
      "请切换“重点及同式项目”“创新群体”或“卓越群体”查看研究队伍。",
      "請切換“重點及同式項目”“創新群體”或“卓越群體”查看研究隊伍。",
      "Choose Key and related projects, Innovative Research Group, or Excellent Research Group to review team information.",
      "Choose Key and related projects, Innovative Research Group, or Excellent Research Group to review team information.",
      private:true,
    )
  }
}
