#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let blind = meta.at("is_blind", default: false)
  let inp(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: [])
  let empty(v) = v == [] or v == "" or v == none
  let cap(t) = block(above: 8pt, below: 4.6pt, sticky: true, text(size: 12pt, top-edge: 12pt, weight: "bold", t))
  let title(t) = block(sticky: true, above: 28pt, below: 18pt, align(center,text(size: 16pt, top-edge: 16pt, t)))
  let hint(t) = block(above: 0pt, below: 6pt, text(size: 10.5pt, top-edge: 10.5pt, t))
  let frame(x, reserve: auto) = block(width: 100%, height: reserve, breakable: reserve == auto, stroke: .5pt, outset: (x: 2.5pt), inset: (x: 3pt, y: 4.8pt), x)
  let flow(x) = {
    set par(first-line-indent: (amount: 21pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    x
  }
  let panel(c,h,b) = {
    cap(c)
    if empty(b) { frame(hint(h), reserve: 504pt) }
    else { frame({ hint(h); flow(b) }) }
  }
  let cnt = (1,2,3,4,5)
  let present(i) = not empty(inp("topic_" + str(i) + "_title")) or not empty(slot("topic-" +str(i))) or (not blind and (not empty(inp("topic_" +str(i)+"_leader")) or not empty(inp("topic_" +str(i)+"_institution"))))
  set page(paper: "a4", margin: (left: 70.9pt, right: 56.7pt, top: 85.05pt, bottom: 70.9pt),
    footer: align(center, text(font: latin-serif, size: 9pt, top-edge: 9pt, context counter(page).display("1"))))
  set document(title: meta.title, author: ())
  set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 8.8pt, spacing: 8.8pt, justify: true, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show heading: set block(above: 10pt, below: 8pt, sticky: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(),place.clearance.to-absolute())); it }
  }
  show figure.where(kind: table): set figure.caption(position: top)
  set table(inset: 4pt, stroke: .5pt)
  title([三、课题设计论证])
  panel([表4. 研究现状和选题价值（4000 字以内）], [填写参考提示：1. 选题依据。2. 研究综述，对已有相关代表性成果及观点作出评价。3. 本研究的学术价值和社会价值。], slot("state-of-research"))
  panel([表5. 研究框架和预期目标（10000 字以内）], [填写参考提示：1. 主要研究对象、总体框架、子课题构成及内在逻辑关系。2. 主要研究内容。3. 预期研究目标，包括学术创新、社会服务等方面。4. 人才培养计划。], slot("body"))
  panel([表6. 研究方法及可行性分析（4000 字以内）], [填写参考提示：1. 总体研究思路。具体阐明研究思路的学理依据、科学性和可行性。2. 具体研究方法。3. 研究团队的合作研究成果与本课题研究的学术关联性。], slot("methods"))
  panel([表7. 重点难点和创新之处（4000 字以内）], [填写参考提示：1. 拟解决的关键性问题和重点难点问题。分别阐述解决这些问题的理由和依据。2. 推进相关领域知识创新、理论创新、方法创新和应用创新方面的重要作用。], slot("innovation"))
  cap([表8. 子课题结构和主要内容（每个子课题 2000 字以内）])
  let topics = cnt.filter(present)
  for i in if topics.len()>0 {topics} else {(1,)} {
    let prefix = "topic_" + str(i) + "_"
    let title-val = inp(prefix + "title")
    let leader = if blind {""} else {inp(prefix + "leader")}
    let org = if blind {""} else {inp(prefix + "institution")}
    table(columns: (16%,17%,14%,19%,12%,22%), inset: (x:5pt,y:7pt),
      table.cell(colspan:6)[子课题名称（之#numbering("一",i)）：#title-val],
      [负责人姓名],leader,[承担单位],org,[本人签字],[])
    let b = slot("topic-" + str(i))
    frame({
      hint([填写参考提示：1. 本子课题拟解决的主要问题、重点内容、思路方法及预期成果。2. 子课题负责人的学术概况和相关代表性成果（可略写）。])
      flow(b)
    }, reserve: if empty(b) {470pt} else {auto})
  }
  hint([注：1. 除规模较大项目和切实研究需要外，子课题一般不超过 5 个。请自行复制本表之二、之三……

  2. 本表之二、之三项所填内容须征得子课题负责人和参加者的同意和确认，子课题负责人须签字。])
  panel([表9. 参考文献和研究资料（2000 字以内）], [填写参考提示：按文献规范列出本课题研究所涉及的主要参考文献，简要说明重要文献资料概况和选择依据。], {
    slot("research-materials")
    let b = slot("bibliography")
    if not empty(b) {render-bib(b)}
  })
  title([四、研究计划])
  panel([表10. 研究进度和任务分工（2000 字以内）], [填写参考提示：1. 本课题研究的调研（或实验）方案、资料搜集整理方案。2. 年度进展计划。3. 首席专家和核心成员的具体任务分工。4. 主要预期阶段性成果、最终成果简介及宣传转化安排。], slot("schedule"))
}
