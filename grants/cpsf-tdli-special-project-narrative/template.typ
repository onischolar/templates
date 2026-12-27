#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let f(k)=meta.at(k,default:"")
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:70.7pt,right:70.7pt,top:72.5pt,bottom:94.5pt),
    footer:context align(center,text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))),footer-descent:10%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let title(t)=text(font:zh-serif,size:12pt,weight:"bold",top-edge:12pt,t)
  let limit(t)=text(size:9pt,top-edge:9pt,t)
  let lbl(t)=table.cell(align:left+horizon,inset:(x:5.4pt,y:3pt),t)
  let val(t,span:3)=table.cell(colspan:span,align:left+horizon,inset:(x:5.4pt,y:3pt),t)
  let keys=meta.at("keywords_list",default:()).join("；")
  pad(left:19.3pt,text(size:12pt,weight:"bold",[三、项目信息]))
  v(10pt)
  context {
  let dyn(t,w,h)=if measure(block(width:w,t)).height+6pt>h {auto}else{h}
  table(columns:(55.2pt,158.3pt,55.5pt,1fr),rows:(32.2pt,dyn(meta.title,387.9pt,29.4pt),dyn(keys,387.9pt,29.1pt),if dyn(f("discipline_primary"),147.5pt,29.3pt)==auto or dyn(f("discipline_secondary"),174.1pt,29.3pt)==auto {auto}else{29.3pt},dyn(f("industry"),387.9pt,29.4pt),dyn(if blind {[]} else {f("project_relation")},387.9pt,47.7pt)),
    align:left+horizon,stroke:.96pt,inset:(x:5.4pt,y:3pt),
    table.cell(colspan:4,title([（一）基本信息])),
    lbl([项目名称]),val(meta.title),
    lbl([关键词]),val(if has(keys) {keys} else {[（限 5 个）]}),
    lbl([一级学科]),val(f("discipline_primary"),span:1),lbl([二级学科]),val(f("discipline_secondary"),span:1),
    lbl([产业领域]),val(f("industry")),
    lbl([与合作导师承担项目的关系]),val(if blind {[]} else {f("project_relation")}))
  }
  pagebreak(weak:true)
  let refs=s("bibliography")
  let main=s("body")
  let foundation=s("research-foundation")
  let impact=s("disciplinary-impact")
  let prose(c)={
    set par(first-line-indent: (amount: 21pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  let main-content={block(above:0pt,below:5.1pt,sticky:has(main) or has(refs),limit([（限 5000 字）])); if has(main) {prose(main)}; if has(refs) {render-bib(refs)}}
  let foundation-content={block(above:0pt,below:5.1pt,sticky:has(foundation),limit([（限 1000 字）])); if has(foundation) {prose(foundation)}}
  let impact-content={block(above:0pt,below:5.1pt,sticky:has(impact),limit([（限 1000 字）])); if has(impact) {prose(impact)}}
  context {
    let mh=measure(block(width:387.9pt,main-content)).height+8.8pt
    let fh=measure(block(width:387.9pt,foundation-content)).height+8.8pt
    table(columns:(55.2pt,1fr),rows:(32.2pt,if mh>328.6pt {auto}else{328.6pt},if fh>312.9pt {auto}else{312.9pt}),
      stroke:.96pt,inset:(left:5.4pt,right:5.4pt,top:3pt,bottom:5.8pt),
      table.cell(colspan:2,align:left+horizon,title([（二）项目内容])),
      table.cell(align:left+horizon,breakable:true,[项目内容]),
      table.cell(align:left+top,breakable:true,main-content),
      table.cell(align:left+horizon,breakable:true,[研究基础]),
      table.cell(align:left+top,breakable:true,foundation-content))
  }
  pagebreak(weak:true)
  context {
    let ih=measure(block(width:387.9pt,impact-content)).height+8.8pt
    table(columns:(55.2pt,1fr),rows:(if ih>344.2pt {auto}else{344.2pt},),
      stroke:.96pt,inset:(left:5.4pt,right:5.4pt,top:3pt,bottom:5.8pt),
      table.cell(align:left+horizon,breakable:true,[申报项目对所属学科领域的推动作用]),
      table.cell(align:left+top,breakable:true,impact-content))
  }
}
