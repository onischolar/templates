#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let m(k)=meta.at(k,default:none)
  let s(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 10pt)
   content
  }
 }
  let has(x)=x not in ([],none,"")
  let blind=m("is_blind")==true
  let names=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let pv(k)=if not blind and has(m(k)){m(k)}else{[]}
  let title=m("title")
  let pen=0.5pt + black
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:87.5pt,right:81.5pt,top:112.5pt,bottom:59pt),header:none,footer:none)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):it=>block(above:6pt,below:6pt,oni-raw-block(it))
  show figure.where(kind:"algorithm"):set block(above:6pt,below:6pt)
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let row(cols,h,values,positions,top:true)=table(
    columns:cols,inset:0pt,stroke:none,
    table.hline(y:0,stroke:if top{pen}else{none}),
    ..values.enumerate().map(((i,v))=>table.cell(
      stroke:(left:pen,right:if i==values.len()-1{pen}else{none},bottom:pen),
      inset:(left:5pt,right:5pt),
      grid(columns:(1fr,0pt),align:(positions.at(i)+horizon,horizon),v,box(height:h,width:0pt))
    ))
  )
  align(left,text([附件 4],font:zh-sans+latin-serif,size:15pt))
  v(12pt)
  align(center,text([毕业设计（论文）答辩委员会评语],weight:"bold",size:22pt))
  v(36pt)
  grid(columns:(1fr,1fr),
    [系别：#pv("department")],
    [填表日期：#if has(pv("fill_date")){pv("fill_date")}else{[　　年　　月　　日]}]
  )
  v(3pt)
  set block(spacing:0pt)
  row((.141fr,.171fr,.088fr,.231fr,.085fr,.284fr),34.5pt,
    ([学生姓名],names.join("、"),[学号],pv("student_id"),[班级],pv("student_class")),
    (left,left,left,left,left,left))
  row((.235fr,.54fr,.132fr,.093fr),56.5pt,
    ([设计（论文）题#linebreak()目],title,[答辩成#linebreak()绩],pv("defense_grade")),
    (center,center,left,center),top:false)
  block(width:100%,above:0pt,below:0pt,stroke:(left:pen,right:pen,bottom:pen),inset:(x:5pt,top:10pt,bottom:8pt),
    [
      #block(sticky:true)[毕业设计（论文）答辩委员会评语]
      #v(4pt)
      #grid(columns:(1fr,0pt), grid.cell(breakable:true, s("body")), box(width:0pt,height:106pt))
      #if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt)}
      #if has(s("appendix")){s("appendix")}
    ])
  block(width:100%,above:0pt,below:0pt,breakable:false,[
    #row((1fr,),29pt,([毕业设计（论文）答辩委员会成员签字],),(center,),top:false)
    #let widths=(.206fr,.272fr,.267fr,.255fr)
    #row(widths,29pt,([姓　名],[职　称],[工作单位],[签　字]),(center,center,center,center),top:false)
    #for n in range(1,7){
      row(widths,if n==6{34.5pt}else{29pt},
        (pv("member"+str(n)),pv("position"+str(n)),pv("workplace"+str(n)),[]),
        (center,center,center,center),top:false)
    }
  ])
}
