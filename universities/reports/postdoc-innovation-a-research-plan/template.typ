#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  set document(title:meta.title,author:())
  let folio = align(center,text(font:latin-serif,size:9pt,context counter(page).display("1")))
  set page(paper:"a4",margin:(top:83.05pt,bottom:84pt,left:70.85pt,right:70.33pt),numbering:none,footer:folio,footer-descent:24pt)
  counter(page).update(8)
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt)
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:[])
  let has(it)=it!=none and it!="" and it!=[] and it!=[ ]
  let all-body=("body","research-method","research-basis","innovation","impact").any(k=>has(part(k))) or (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let title = block(inset:(left:10.5pt),text(size:12pt,weight:"bold",stroke:.16pt)[三、在站期间拟开展的研究计划])
  let intro = block(above:9pt,below:5.06pt,{set par(first-line-indent:2em,leading:1.9pt,spacing:1.9pt);text(size:9.95pt)[#h(2em)（注：在填写本部分内容时，请勿填写申请人姓名、设站单位名称、合作导师姓名等个人相关#linebreak()信息，可参考使用“本人”“本单位”“本实验室”等表述，否则评审专家可视为故意泄露个人信息，计#linebreak()0 分。）]})
  let source-labels=(("national","自主获得的国家或省部级课题"),("mentor","合作导师项目"),("self","自选"),("other","其他"))
  let sources = source-labels.map(((val,label))=>[
    #box(baseline:1pt,width:7.5pt,height:7.5pt,stroke:.5pt,if field("project_source")==val {align(center+horizon,text(size:7pt)[×])}) #label
  ]).join(h(4pt))
  let cell-label(it) = table.cell(align:center+horizon,inset:(x:.25pt,top:0.3pt,bottom:5.5pt),{set par(leading:1.8pt,spacing:1.8pt);it})
  let wide(it)=table.cell(colspan:5,align:left+horizon,it)
  let section(it)=table.cell(colspan:6,align:left+horizon,text(size:12pt,it))
  let row(n,k,limit,height,bib:false)=(
    table.cell(breakable:true,align:center+horizon,[#n]),
    table.cell(breakable:true,align:left+top,[
      #{
        if not all-body {block(height:height - 6.5pt, text(size:12pt,"（限 " + str(limit) + " 字）"))}
        else if has(part(k)) {
          set par(spacing: 7.6pt)
          set block(spacing: 8pt)
          part(k)
        }
        else {text(size:12pt,"（限 " + str(limit) + " 字）")}
      }
      #if bib and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
    ]),
  )
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image): it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  title
  intro
  table(columns:(70.55pt,89.45pt,82.4pt,61.45pt,74.9pt,75.35pt),
    rows:(32.65pt,30.3pt,31.9pt,29.1pt,31.85pt,37.8pt,32.15pt),
    stroke:.72pt,inset:(x:4pt,top:0.3pt,bottom:5.5pt),align:center+horizon,
    section("（一）基本信息"),
    cell-label([研究计划#linebreak()名称]),wide(if has(meta.title) {meta.title}else{[]}),
    cell-label([研究计划#linebreak()来源]),wide(sources),
    cell-label([关键词]),wide(if has(field("keywords")){field("keywords")}else{[（限5个）]}),
    cell-label([研究计划#linebreak()一级学科]),field("discipline_primary"),
    cell-label([研究计划#linebreak()二级学科]),field("discipline_secondary"),
    cell-label([资助领域]),field("funding_field"),
    cell-label(text(tracking:-.7pt,[与合作导师承#linebreak()担项目的关系])),wide(field("mentor_project_relation")),
    section("（二）研究计划内容"))
  v(-3.6pt)
  table(columns:(70.55pt,383.55pt),stroke:.72pt,inset:(x:4pt,top:3pt,bottom:7pt),
    ..row("研究内容","body",2000,190.65pt),
    ..row("研究方案","research-method",3000,190.65pt),
  )
  let last-table()=table(columns:(71.1pt,383pt),stroke:.72pt,inset:(x:4pt,top:3pt,bottom:7pt),
    ..row("研究基础","research-basis",1000,199.2pt),
    ..row("研究内容的特色与创新性","innovation",1000,199.2pt),
    ..row("研究内容对所属领域研究或技术发展的推动作用","impact",1000,199.2pt,bib:true))
  if not all-body {pagebreak(weak:true);set page(margin:(top:72.41pt,bottom:84pt,left:71.4pt,right:69.78pt));last-table()} else {v(-3.6pt);last-table()}
}
