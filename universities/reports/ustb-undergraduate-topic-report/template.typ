#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let p(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,top:32mm,bottom:30mm),header-ascent:7mm,footer-descent:2mm)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show heading: set block(above:13pt,below:12pt)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:2): set text(size:14pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt)
  show table: set text(size:10.5pt)
  show table: set par(first-line-indent:0pt)
  {
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      v(5mm)
      align(left,image("official-emblem.png",alt:"北京科技大学校徽",width:29mm))
      v(16mm)
      block(text(font:cn,size:24pt)[北　京　科　技　大　学])
      v(20mm)
      block(text(font:hei,size:24pt)[本科生毕业设计（论文）选题报告])
      v(.8fr)
      let rows=(
        ([题　　目：],meta.title),([学　　院：],p("department")),([专　　业：],p("major")),
        ([姓　　名：],names.join("、")),([学　　号：],p("student_no")),([指导教师签字：],[])
      )
      block(width:103mm,text(size:14pt,grid(columns:(auto,1fr),column-gutter:7pt,row-gutter:11pt,align:(right,center),
        ..rows.map(x=>(strong(x.first()),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),x.last()))).flatten())))
      v(13mm)
      if g("date")!="" {text(size:13pt,g("date"))} else {text(size:13pt)[年　　 月　　 日]}
      v(12mm)
    })
  }
  pagebreak(weak:true)
  let header=align(center,{
    text(size:10.5pt)[北京科技大学本科生毕业设计（论文）选题报告]
    v(0pt);line(stroke:.6pt,length:100%)
  })
  let footer=context align(center,text(font:latin-serif,size:10.5pt)[- #counter(page).display() -])
  set page(margin:(x:30mm,top:42mm,bottom:30mm),header-ascent:13mm,numbering:"1",header:header,footer:footer)
  counter(page).update(1)
  align(center,text(font:hei,weight:"bold",size:15pt)[目　录])
  v(12pt)
  {set par(first-line-indent:0pt,leading:8pt,spacing:8pt);outline(title:none,depth:3,indent:2em)}
  pagebreak(weak:true)
  counter(page).update(1)
  {
    show heading.where(level:1): h=>{
      if h.numbering!=none {pagebreak(weak:true)}
      h
    }
    slots.body
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    pagebreak(weak:true);heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:11pt,leading:7pt,entry-spacing:7pt)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")!=none {render-appendix(slots.appendix, bare:{pagebreak(weak:true);heading(numbering:none)[附录]})}
  if named {
    pagebreak(weak:true)
    if g("review_pdf")!="" {oni-embed-pdf-pages(g("review_pdf"))}
    else {
      heading(numbering:none,outlined:false)[指导教师意见]
      if s("supervisor-review")!=none {s("supervisor-review")}
      v(.84fr)
      align(right,block(width:75mm,{
        set par(first-line-indent:0pt,justify:false)
        [指导教师签字：]
        v(13mm)
        align(right,if g("review_date")!="" {g("review_date")} else {[年　　月　　日]})
      }))
      v(23mm)
    }
  }
}
