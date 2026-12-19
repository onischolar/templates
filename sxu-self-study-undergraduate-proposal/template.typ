#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=if named {meta.at(k,default:"")} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let level(..ns)={let p=ns.pos();if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#p.last().]} else {[（#p.last()）]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:27mm,top:26mm,bottom:23mm))
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:9pt,spacing:9pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:level)
  show heading: set text(font:hei,size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,{
    set text(font:hei,size:16pt,weight:"bold")
    [山西大学高等教育自学考试毕业论文（设计）]
    parbreak()
    [开　题　报　告]
  })
  v(6pt)
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(85pt,1fr,52pt,1fr),stroke:.55pt,inset:(x:6pt,y:7pt),align:center+horizon,
      [准考证号],g("exam_no"),[姓名],names.join("、"),
      [专业],table.cell(colspan:3,g("major")),
      [论文题目],table.cell(colspan:3,meta.title))
  }
  let cell(label,data,min) = block(width:100%,breakable:true,stroke:.55pt,inset:6pt,above:0pt,below:0pt,{
    block({set par(first-line-indent:0pt);label})
    if data==none {v(min)} else {context {let h=measure(data,width:440pt).height;data;if h < min {v(min - h)}}}
  })
  let bib=if slots.at("bib_entries",default:()).len()>0 {
    render-bib(slots.bibliography,size:10.5pt,leading:9pt,entry-spacing:9pt)
  } else {none}
  cell([选题目的和意义：],s("purpose"),262pt)
  cell([主要参考文献：],bib,225pt)
  pagebreak(weak:true)
  cell([主要研究内容及论文提纲：],{
    if s("research")!=none {s("research")}
    if s("body")!=none {slots.body}
    if s("appendix")!=none {s("appendix")}
  },420pt)
}
