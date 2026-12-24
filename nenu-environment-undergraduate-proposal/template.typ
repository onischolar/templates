#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let private(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let n(..nn)={let p=nn.pos();if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#numbering("a",p.last()).]} else {[（#p.last()）]}}
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(x:30.7mm,top:30mm,bottom:24mm))
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:n)
  show heading: set text(size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  let title(t)={
    align(center,text(weight:"bold",size:14pt,t));v(13pt)
  }
  let top-ident()=(
    [学生姓名],authors.join("、"),[学号],private("student_no"),[专业],private("major")
  )
  let tc(cols,align-expected: left+horizon,body)=table.cell(colspan:cols,align:align-expected,body)
  title([东北师范大学本科生毕业论文（设计）开题报告])
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(66pt,85pt,56pt,57pt,43pt,1fr),stroke:.5pt,inset:(x:6pt,y:6pt),align:center+horizon,
      ..top-ident(),[论文题目],tc(5,meta.title))
  }
  let area(label,c,min)=block(width:100%,stroke:.5pt,inset:5pt,above:0pt,below:0pt,breakable:true,{
    block({set par(first-line-indent:0pt);strong(label)})
    if c==none {v(min)} else {context {let h=measure(c,width:410pt).height;c;if h < min {v(min - h)}}}
  })
  let research={
    if s("research")!=none {s("research")}
    if s("body")!=none {slots.body}
  }
  area([一、选题依据、研究目标与内容、研究意义，研究方法和手段],research,100pt)
  area([二、论文提纲、进度安排],s("planned-outline"),160pt)
  let bib=if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  } else {none}
  area([三、参考文献],bib,100pt)
  if s("appendix")!=none {slots.appendix}
  if named {
    pagebreak(weak:true)
    title([东北师范大学本科生毕业论文（设计）开题报告审核意见])
    set par(first-line-indent:0pt,justify:false)
    let val(l,k)=[#l #g(k)]
    table(columns:(66pt,85pt,56pt,57pt,43pt,1fr),stroke:.5pt,inset:(x:6pt,y:7pt),align:center+horizon,
      ..top-ident(),[指导教师],g("supervisor"),[职称],tc(3,g("supervisor_rank")),
      [审查小组],tc(5,[#val([组长：],"chair") #h(1em) #val([成员：],"members")]),
      [论文题目],tc(5,meta.title),[论文类型],tc(3,g("paper_type")),[选题来源],g("origin"))
    table(columns:(1fr,1fr),stroke:.5pt,inset:6pt,align:left+top,rows:(285pt,),
      { [指导教师意见：]; if s("supervisor-review")!=none {parbreak();s("supervisor-review")};v(1fr);
        [签字： #h(1fr) 年　月　日] },
      { [审查小组意见：]; if s("committee-review")!=none {parbreak();s("committee-review")};v(1fr);
        [成绩：];parbreak();[组长签字： #h(1fr) 年　月　日] })
  }
}
