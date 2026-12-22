#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, breakable: false, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let m(k)=meta.at(k,default:none)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let authors=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=if has(m("experiment_name")){m("experiment_name")}else{m("title")}
  let visible(x)=if not blind and has(x){x}else{[]}
  set document(title:title,author:authors)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let field(label,value)=block(
    inset:(right:9pt),
    width:100%,
    {
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      [#label #value]
    }
  )
  block(width:100%,breakable:false)[
    #set par(first-line-indent:0pt,justify:false)
    #align(center,text([南昌理工学院实验报告],size:18pt,font:zh-serif,weight:"bold"))
    #v(10pt)
    #align(center,if not blind and has(m("report_date")){m("report_date")}else{[二〇　　 年　　月　　日]})
    #v(12pt)
    #grid(columns:(1.12fr,1fr),row-gutter:6pt,
      field([课程名称],if has(m("course_name")){m("course_name")}else{[]}),field([实验名称],title))
    #v(5pt)
    #grid(columns:(.85fr,1fr,1.1fr),
      field([班　　级],visible(m("class_name"))),field([姓名],authors.join("、")),field([同组人],visible(m("group_members"))))
    #v(5pt)
    #grid(columns:(1.45fr,1fr),field([指导教师评定],visible(m("teacher_grade"))),field([签　名],[]))
  ]
  v(9pt)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show heading:set text(size:12pt,font:zh-serif+latin-serif,weight:"regular")
  let sample-headings=(
    "实验名称": "一、", "实验目的": "二、", "实验内容和原理": "三、",
    "实验条件": "四、", "实验过程": "五、", "实验结果": "〖一、",
    "实验结果分析、讨论": "〖二、", "实验结论": "〖三、",
  )
  show heading: it=>{
    let title=it.body
    if it.level!=1 or not title.has("text") or not (title.text in sample-headings) { it }
    else {
      let pre=sample-headings.at(title.text)
      it.func()(level:it.level,outlined:it.outlined,bookmarked:it.bookmarked,
        [#pre#title#if pre.starts-with("〖") [〗]])
    }
  }
  s("body")
  if has(s("bibliography")){
    v(7pt)
    block(sticky:true)[参考文献]
    render-bib(s("bibliography"),size:10.5pt)
  }
  if has(s("appendix")){s("appendix")}
}
