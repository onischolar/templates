#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if meta.is_blind {""} else {g(k)}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:15mm,top:21mm,bottom:23mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  {
    set par(first-line-indent:0pt,justify:false)
    v(26mm)
    align(center,text(font:hei,size:23pt)[本科生毕业论文（设计）])
    v(11mm)
    align(center,text(font:hei,size:23pt)[开题报告])
    v(1fr)
    let ff=(( [学　　　号],pr("student_no")),([姓　　　名],names.join("、")),
      ([学　　　院],if meta.is_blind {""} else {"理学院"}),([专　　　业],pr("major")),
      ([班　　　级],pr("class_group")),([指 导 教 师],pr("supervisor")),([论 文 题 目],meta.title))
    align(left,block(width:155mm,inset:(left:15mm),text(size:16pt,grid(columns:(35mm,1fr),row-gutter:5mm,
      ..ff.map(f=>(f.first(),align(left,f.last()))).flatten()))))
    v(.3fr)
    align(center,text(size:14pt,[中国农业大学理学院化学系/应用化学系制 #linebreak() #if g("date")!="" {g("date")} else {[年　　 月　　 日]}]))
  }
  pagebreak(weak:true)
  set page(paper:"a4",margin:(x:15mm,top:22mm,bottom:22mm))
  let major(t,d)=if d!=none {
    block(sticky:true,breakable:false,text(font:hei,size:16pt,t))
    block(width:100%,breakable:true,stroke:.55pt,inset:4pt,d)
  }
  let bibliography=if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)
  } else {none}
  major([一、立论依据（以下各项均可加页）],{
    if s("rationale")!=none {s("rationale")}
    if s("body")!=none {s("body")}
    if bibliography!=none {parbreak();strong[参考文献：];parbreak();bibliography}
  })
  if s("targets")!=none or s("methods")!=none {
    pagebreak(weak:true)
    major([二、研究方案（以下各项均可加页）],{
      if s("targets")!=none {strong[1、研究目标、研究内容];parbreak();s("targets")}
      if s("methods")!=none {parbreak();strong[2、拟采取的研究方法、技术路线、实验方案及可行性分析];parbreak();s("methods")}
    })
  }
  if s("foundation")!=none {pagebreak(weak:true);major([三、研究基础],s("foundation"))}
  if s("appendix")!=none {s("appendix")}
}
