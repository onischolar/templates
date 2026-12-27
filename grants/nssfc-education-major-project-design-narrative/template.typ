#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let sl(k) = slots.at(k, default: [])
  let fm(k) = meta.at(k, default: "")
  let has(v) = v != none and v != [] and v != [ ] and v != ""
  let outline = (
    ("表4.研究现状和选题价值（3000字以内）", [填写参考提示：1.选题依据。2.研究综述，对已有相关代表性成果及观点作出评价。3.本研究的学术价值和社会价值。], sl("rationale"), 613pt),
    ("表5.研究框架和预期目标（6000字以内）", [填写参考提示：1.主要研究对象、总体框架、子课题构成及内在逻辑关系。2.主要研究内容。3.预期研究目标，包括学术创新、社会服务等方面。4.人才培养计划。], sl("body"), 645pt),
    ("表6.研究方法及可行性分析（4000字以内）", [填写参考提示：1.总体研究思路。具体阐明研究思路的学理依据、科学性和可行性。2.具体研究方法。3.研究团队的合作研究成果与本项目研究的学术关联性。], sl("methods"), 645pt),
    ("表7.重点难点和创新之处（3000字以内）", [填写参考提示：1.拟解决的关键性问题和重点难点问题。分别阐述解决这些问题的理由和依据。2.推进相关领域知识创新、理论创新、方法创新和应用创新方面的重要作用。], sl("innovation"), 662pt),
  )
  let subproject(i,k) = fm("subproject_" + str(i) + "_" + k)
  let roman = ("一","二","三","四","五")
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (left:65.5pt,right:57.1pt,top:85.4pt,bottom:70.9pt),
    background: image("assets/source-watermark.svg", width:100%),
    footer-descent: 10.45%, footer: pad(left:6pt, align(center, text(font:latin-serif,size:9pt,context counter(page).display("1")))))
  counter(page).update(7)
  set text(lang:"zh",font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(justify:true, leading:7.3pt, spacing:7.3pt)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,font:zh-sans)
  show heading: set block(above:7.3pt,below:7.3pt,sticky:true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let form-title(x) = block(above: 0pt, below: 0pt, height:22pt, sticky:true,
    pad(left:5.4pt, top:5.3pt,text(font:zh-sans,weight:"bold",size:12pt,x)))
  let small(x) = {
    set text(size:10.5pt,top-edge:10.5pt)
    set par(leading:8.8pt,spacing:8.8pt)
    x
  }
  let narrative(x)={
    set par(first-line-indent:(amount:24pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    x
  }
  let panel(prompt, data, blank-height, wide: false) = block(
    width: if wide {478pt} else {100%}, above:0pt, below:0pt,
    breakable:has(data), height: if has(data) {auto} else {blank-height},
    stroke:if wide {.8pt}else{.5pt}, inset:(x:5.4pt, top:5.15pt, bottom:6pt),
    if has(data) {narrative(data)} else {small(prompt)},
  )
  block(width:100%, above:0pt, below:0pt, height:44.1pt, sticky:true,
    align(center+top,pad(top:7.2pt,left:6pt,text(font:zh-sans,size:16pt,top-edge:16pt)[三、项目设计论证])))
  for (i,(title,prompt,data,hgt)) in outline.enumerate() {
    if i > 0 {
      pagebreak(weak:true)
      if i in (1,2) {v(17.4pt)}
    }
    form-title(title)
    panel(prompt,data,hgt)
  }
  let subprompt = [填写参考提示：1.本子课题拟解决的主要问题、重点内容，思路方法及预期成果。2.子课题负责人的学术概况和相关代表性成果（可略写）。]
  let at-least(v, alignment: left) = grid(columns: (0pt, 1fr), align: alignment + horizon, box(height: 23.5pt), v)
  let footnotes = small[
    注：1.除规模较大项目和切实研究需要外，子课题一般不超过5个。请自行复制本表之二、之三、……

    #h(18pt, weak:false)2.每个子课题所填内容须征得子课题负责人和成员的同意和确认，子课题负责人须签字。
  ]
  for i in range(1,6) {
    let data = sl("subproject-" + str(i))
    let title = subproject(i,"title")
    let lead = if meta.is_blind {""} else {subproject(i,"lead")}
    let unit = if meta.is_blind {""} else {subproject(i,"unit")}
    if i == 1 or has(data) or has(title) or has(lead) or has(unit) {
      pagebreak(weak:true)
      form-title("表8.子课题结构和主要内容（每个子课题2000字以内）")
      block(above:0pt, below:0pt, sticky:true,
        small(table(
          columns:(79.65pt,79.65pt,66.6pt,92.7pt,59.6pt,99.8pt), rows:(auto,auto),
          align:center+horizon, inset:(x:5.4pt,y:3pt), stroke:.8pt,
          table.cell(colspan:6,align:left+horizon,at-least([子课题名称（之#(roman.at(i - 1))）：#title])),
          at-least([负责人姓名], alignment: center),lead,[承担单位],unit,[本人签字],[],
        )))
      panel(subprompt,data,518pt,wide:true)
      block(above:3pt,below:0pt,pad(left:5.4pt,footnotes))
    }
  }
  pagebreak(weak:true)
  form-title("表9.参考文献和研究资料（2000字以内）")
  let materials = sl("research-materials")
  let bib = sl("bibliography")
  let content = if has(materials) or has(bib) {
    if has(materials) {materials}
    if has(bib) {render-bib(bib)}
  } else {[]}
  panel([填写参考提示：按文献规范列出本项目研究所涉及的主要参考文献，简要说明重要文献资料概况和选择依据。],content,662pt)
}
