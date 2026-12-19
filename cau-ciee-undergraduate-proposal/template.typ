#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let n(..ss)={let p=ss.pos();if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#p.last().]} else {[（#p.last()）]}}
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:21mm,right:22mm,top:24mm,bottom:24mm))
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:n)
  show heading: set text(font:hei,size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(font:hei,size:16pt,weight:"bold")[中国农业大学本科生毕业论文（设计）开题报告])
  v(21pt)
  align(center,{
    set par(first-line-indent:0pt,justify:false)
    table(columns:(auto,150pt,auto,118pt),stroke:none,align:(right,left,right,left),inset:4pt,
      [学院：],if named {underline[信息与电气工程学院]} else {[]}, [专业：],pr("major"),
      [学号：],block(width:100%,stroke:(bottom:.5pt),pr("student_no")),[年级：],pr("grade"))
  })
  v(4pt)
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(150pt,112pt,117pt,1fr),stroke:.6pt,align:(center,left,center,left),inset:6pt,
      [学 生 姓 名],authors.join("、"),[指 导 教 师],pr("supervisor"),
      [论文（设计）题目],table.cell(colspan:3,meta.title))
  }
  let line(l,d,min)=block(width:100%,stroke:.55pt,inset:6pt,above:0pt,below:0pt,breakable:true,{
    block({set par(first-line-indent:0pt);strong(l)})
    if d==none {v(min)} else {context {let h=measure(d,width:461pt).height;d;if h < min {v(min - h)}}}
  })
  line([一、研究课题介绍],s("topic"),104pt)
  line([二、与本课题有关的国内外研究情况],{
    if s("previous-research")!=none {s("previous-research")}
    if s("body")!=none {slots.body}
    parbreak()
    text(weight:"bold")[参考文献：]
    if slots.at("bib_entries",default:()).len()>0 {render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)}
  },338pt)
  line([三、本课题所需要解决的问题],s("questions"),64pt)
  line([四、本课题研究的技术流程],s("methods"),64pt)
  line([五、预期结果及其意义],s("expected"),64pt)
  {
    set par(first-line-indent:0pt,justify:false)
    let ds=g("phase_dates").split("\n")
    let ws=g("phase_work").split("\n")
    table(columns:(150pt,1fr),stroke:.55pt,inset:(x:6pt,y:6pt),align:(center,left),
      table.cell(colspan:2,align:center)[完成课题的各阶段工作具体安排], [起止日期],table.cell(align:center)[本阶段的工作安排],
      ..range(calc.max(6,ds.len(),ws.len())).map(i=>(ds.at(i,default:""),ws.at(i,default:""))).flatten())
  }
  if s("appendix")!=none {s("appendix")}
  if named {
    let review={
      if s("supervisor-review")!=none {s("supervisor-review")} else {v(68pt)}
      align(right,block(breakable:false,width:65mm,{
        set par(first-line-indent:0pt,justify:false)
        [签名：];parbreak();[日期：]
      }))
    }
    if s("supervisor-review")==none {block(breakable:false,line([六、指导教师意见：],review,107pt))}
    else {line([六、指导教师意见：],review,107pt)}
  }
}
