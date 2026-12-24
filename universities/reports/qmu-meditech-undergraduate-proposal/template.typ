#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let song=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let heading-n(..nn)={let p=nn.pos(); if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#p.last().]} else {numbering("1.1",..p.slice(p.len()-2))}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:29mm,top:24.5mm,bottom:24mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:heading-n)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show heading.where(level:1): set block(above:14pt,below:12pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    v(40mm)
    block(text(font:hei,size:22pt,weight:"bold")[齐齐哈尔医学院])
    v(15pt)
    block(text(font:hei,size:26pt,weight:"bold")[本科毕业论文（设计）开题报告])
    v(.75fr)
    let ff=(
      ([论 文 题 目：],meta.title),([学 生 姓 名：],names.join("、")),
      ([学　　　院：],if named {[医学技术学院]} else {[]}),([年　　　级：],pr("grade")),
      ([专　　　业：],pr("major")),([指 导 教 师：],pr("supervisor")),
    )
    block(width:125mm,text(size:16pt,grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:11pt,align:(left,center),
      ..ff.map(x=>(strong(x.first()),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),x.last()))).flatten())))
    v(.6fr)
    text(size:14pt,if g("date")!="" {g("date")} else {[20　 年　 月　 日]})
    v(11mm)
  })
  pagebreak(weak:true)
  block(width:100%,stroke:.55pt,inset:7pt,breakable:true,{
    let h(t,d)=if d!=none {heading(level:1,t);d}
    let literature=if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      text(weight:"bold")[参考文献：]
      render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
    } else {none}
    if s("rationale")!=none or s("purpose")!=none or s("significance")!=none or s("previous-research")!=none {
      heading(level:1)[立题依据]
      if s("rationale")!=none {s("rationale")}
      if s("purpose")!=none {heading(level:2)[研究目的];s("purpose")}
      if s("significance")!=none {heading(level:2)[研究意义];s("significance")}
      if s("previous-research")!=none {heading(level:2)[国内外研究进展和趋势];s("previous-research")}
      if literature!=none {parbreak();literature}
    }
    h([主要研究内容],s("research"))
    if s("body")!=none {slots.body}
    h([具体研究方法],s("methods"))
    h([技术路线],s("roadmap"))
    h([可能存在的问题及对策],s("problems"))
    h([研究进度],s("timing"))
    h([预算及支出明细],s("budget"))
    if s("rationale")==none and s("purpose")==none and s("significance")==none and s("previous-research")==none and literature!=none {parbreak();literature}
    if s("appendix")!=none {s("appendix")}
  })
  if named {
    pagebreak(weak:true)
    let opinion(t,key,lab)={
      let r=s(key)
      let sec={
        set par(first-line-indent:0pt,justify:false)
        strong(t)
        if r!=none {parbreak();r} else {v(96pt)}
        v(14pt)
        align(right,block(breakable:false,[#lab：　　　　　　#parbreak() 年　　 月　　 日]))
      }
      block(width:100%,breakable:r!=none,stroke:.55pt,inset:7pt,above:0pt,below:0pt,sec)
    }
    opinion([指导教师意见],"supervisor-review",[指导教师（签名）])
    opinion([评审专家组意见],"committee-review",[专家组组长（签名）])
    opinion([学生所在学院意见],"department-review",[教学副院长（签章）])
  }
}
