#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let inp(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: [])
  let has(v) = {
    if v == "" or v == [] or v == none { false }
    else if v.has("children") { v.children.any(has) }
    else if repr(v.func()) in ("space", "parbreak", "linebreak") { false }
    else { true }
  }
  set page(paper: "a4", margin: (top: 72pt, bottom: 80.8pt, left: 90pt, right: 88.6pt),
    footer-descent: 39%, footer: align(center, text(size: 9pt, context [第#counter(page).display("1")页])))
  set document(title: inp("title"), author: ())
  set text(font: zh-sans, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 20.7pt, spacing: 20.7pt, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show heading: set block(above: 20.7pt, below: 20.7pt, sticky: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { set block(above: line, below: line);it }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let note(s) = text(fill: red, weight: "bold", s)
  let item(s, body) = { block(above: 20.7pt, below: 20.7pt, sticky: has(body), s); body }
  let rule = .4pt
  let body = slot("body")
  let rationale = slot("rationale")
  let innovation = slot("innovation")
  let outcomes = slot("outcomes")
  let references = slot("bibliography")
  let blank = not (has(body) or has(rationale) or has(innovation) or has(outcomes) or has(references))
  v(15.4pt)
  block(width: 100%, below: 13.7pt, sticky: true, align(center, text(size: 18pt, top-edge: 18pt)[论证活页（限 6000 字）]))
  block(above: 0pt, below: 0pt, table(columns: (89.8pt, 1fr), stroke: rule, inset: (x:5.5pt,y:5.5pt), align: left + horizon,
    rows: (31.7pt,31.7pt,auto,auto),
    text(size:12pt)[项目名称], inp("title"),
    text(size:12pt)[预期成果形式], inp("expected_format"),
    text(size:12pt)[生成式人工智能（AI）使用说明],
    table.cell(align:left+top,if has(slot("ai-disclosure")) {slot("ai-disclosure")} else {[
      1.研究过程是否使用生成式人工智能？

      2.请注明使用的 AI 工具名称、使用场景及使用范围。（注：AI 仅可用于文献检索、文字校对、格式规整、语言润色等非核心辅助工作，核心研究内容严禁由 AI 主导生成、改写、拼接或洗稿，严禁利用 AI 伪造、篡改调研数据、案例、文献及实证结果）

      #note[（填写时请自行删除提纲 1、2）]
    ]}),
    [#text(size:12pt)[选题说明]（300 字以内）],
    table.cell(align:left+top,if has(slot("topic-statement")) {slot("topic-statement")} else {[选题所研究的具体问题、研究视角和核心概念 #note[（填写时请自行删除提纲）]]}),
  ))
  block(width: 100%, above: 0pt, below: 0pt, breakable: true, inset: (x:5.5pt, y:5.5pt),
    stroke: (left: rule, right: rule, bottom: rule), {
    if blank { [本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。]; parbreak() }
    item(if has(rationale) {[（一）选题依据]} else {[（一）选题依据：国内外研究现状评述，选题意义和价值。]}, rationale)
    item(if has(body) {[（二）研究内容]} else {[（二）研究内容：本课题的研究对象、主要目标、重点难点、研究计划及其可行性等（框架思路要列出提纲或目录）。]}, body)
    item(if has(innovation) {[（三）创新之处]} else {[（三）创新之处：在学术观点、研究方法等方面的特色和创新。]}, innovation)
    item(if has(outcomes) {[（四）预期成果]} else {[（四）预期成果：成果形式、宣传转化及预期学术价值和社会效益等。]}, outcomes)
    item([（五）参考文献（限填 10 项）。], if has(references) {render-bib(references)} else {[]})
    if blank { note[（填写时可自行删除上述提纲）]; v(32pt) }
  })
  if blank {
    pagebreak(weak: true)
    block(width: 100%, height: 234.7pt, stroke: rule)
  }
  block(above: 11.2pt, below: 14pt)[注：1.限 6000 字（含项目负责人前期相关研究成果表填报字数），可加页，请严格执行字数要求。2.设计论证中的文字表述不得出现任何可能透露申请人、参与人身份的信息。3.主要参考文献限填 10 项，申请人、参与人的前期成果不得列入参考文献。]
  block(above: 0pt, below: 10pt, sticky: true, text(weight: "bold")[（六）项目负责人前期相关研究成果（限 5 项）])
  let keys = ("kind","title","role","venue","grade","date")
  let values = range(1,6).map(i => keys.map(k => inp("work_" + str(i) + "_" + k)))
  let rows = values.enumerate().map(pair => { let (j, vals) = pair
    (block(height:10.5pt, if j == 0 or vals.any(v => v != "") {str(j+1)} else {[]}), ..vals)
  }).flatten()
  {
  set par(leading: 4.5pt, spacing: 4.5pt)
  pad(left:-27.8pt, right:-26.3pt, table(
    columns: (31.2pt,71.2pt,57.6pt,77.8pt,63.4pt,112.2pt,1fr),
    align: left + horizon, stroke: rule, inset: (x:5.5pt,y:6.7pt),
    table.header([序号], [成果类型（论文、研究报告、专著）], [成果名称], [作者署名（独著、一作、二作等）],
      [期刊名／出版社／采纳单位], [成果等级（期刊收录情况／著作出版社等级／采纳批示单位级别）], [发表／出版／采纳时间]), ..rows,
    table.footer(repeat: false, table.cell(colspan:7, stroke:none, inset:(top:18pt, left:27.8pt, right:26.3pt))[注：1.文字表述中不得出现任何可能透露申请人身份的信息。2.前期相关研究成果限报 5 项，申请人主持或参与的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。]),
  ))
  }
}
