#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:32mm,top:29mm,bottom:25mm),footer:context {
    let c=counter(page)
    align(center,text(font:hei,size:9pt,weight:"bold",[#c.get().first() / #c.final().first()]))
  })
  set text(font:song,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:11pt,spacing:11pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:(..n)=>{let p=n.pos();if p.len()==1 {numbering("1",..p)} else {numbering("1.1",..p)}})
  show heading: set text(size:10.5pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    v(-3mm,weak:false)
    align(left,image("school-wordmark.png",width:80mm))
    v(20mm)
    align(center,text(font:hei,size:25pt,weight:"bold")[本科毕业设计（论文）开题报告])
    v(1fr)
    let fields=(
      ([题　　目],meta.title),([学　　院：],if named and pr("school")=="" {[海洋与空间信息学院]} else {pr("school")}),
      ([专　　业：],pr("major")),([姓　　名：],names.join("、")),
      ([学　　号：],pr("student_no")),([指导教师：],pr("supervisor")),
    )
    align(center,block(width:115mm,text(size:16pt,grid(columns:(34mm,1fr),row-gutter:6mm,column-gutter:2mm,
      ..fields.map(f=>(f.first(),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),align(center,f.last())))).flatten()))))
    v(.65fr)
    align(center,text(size:13pt,[教务处制表 #linebreak() #if g("date")!="" {g("date")} else {[年　　 月　　 日]}]))
  }
  pagebreak(weak:true)
  let form(t,part,short)=if part!=none {
    block(width:100%,breakable:false,sticky:true,below:3pt,above:7pt,text(t))
    block(width:100%,stroke:.7pt,breakable:true,inset:4mm,{
      part
      if short > 0mm {v(short,weak:true)}
    })
  }
  let bib=if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt)} else {none}
  let is-structured=("rationale","literature","research","methods","schedule").any(k=>s(k)!=none)
  form([一、选题依据],if is-structured {s("rationale")} else {s("body")},if s("rationale")!=none {98mm} else {0mm})
  form([二、文献综述],if s("literature")!=none {[#s("literature") #parbreak() #if bib!=none {bib}]} else {bib},if s("literature")!=none {77mm} else {0mm})
  if s("research")!=none or s("methods")!=none {
    form([三、研究内容],{
      if s("research")!=none {strong[1．主要研究内容及拟解决的关键问题];parbreak();s("research")}
      if s("methods")!=none {parbreak();strong[2．拟采取的研究方法、技术路线、实施方案及可行性分析];parbreak();s("methods")}
    },0mm)
  }
  form([四、进度安排],s("schedule"),0mm)
  if is-structured and s("body")!=none {s("body")}
  if s("appendix")!=none {s("appendix")}
}
