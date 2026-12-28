#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let named=not meta.is_blind
  let who=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let song=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let n(..a)={
    let p=a.pos();let k=p.last()
    if g("title_numbering")=="arabic"{numbering("1.1",..p)}
    else if p.len()==1 {[#numbering("一",k)、]}
    else if p.len()==2 {[（#numbering("一",k)）]}
    else if p.len()==3 {[#k.]}
    else {[（#k）]}
  }
  let fmt(l,c)=if c!=none {pagebreak(weak:true);heading(numbering:none)[#l];c}
  let kw(k,l)={
    let x=meta.at(k,default:())
    if x.len()>0 {parbreak();v(20pt);text(font:hei,weight:"bold",l);x.join("　　")}
  }
  set document(title:meta.title,author:who)
  set page(paper:"a4",margin:(left:40mm,right:25mm,y:25mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:(amount:2em,all:true))
  set heading(numbering:n)
  show heading: set text(font:song,size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:2): set text(size:15pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption: set text(font:song,size:10.5pt)
  show table: set text(font:song,size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  if named and g("cover_pdf")!="" {oni-embed-pdf-pages(g("cover_pdf"))}
  else {
    align(center,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if named and g("student_no")!="" {align(left,[序号（学号）：#g("student_no")])}
      v(90pt)
      block(text(font:song,size:24pt,weight:"bold")[长春大学旅游学院])
      v(7mm)
      block(text(font:song,size:22pt,weight:"bold")[毕　业　设　计（论　文）])
      v(12mm)
      block(text(font:hei,size:18pt,meta.title))
      v(80pt)
      let x=(([姓　名],who.join("、")),([学　院],g("department")),([专　业],g("major")),([班　级],g("group")),
        ([指导教师],if named{g("supervisor")+"　"+g("supervisor_rank")}else{""}))
      set text(size:14pt)
      block(width:260pt,grid(columns:(58pt,1fr),column-gutter:8pt,row-gutter:8pt,align:(right,center),
        ..x.map(a => (a.first(),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),a.last()))).flatten()))
      v(15mm)
      g("date")
      v(.4fr)
    })
  }
  pagebreak(weak:true)
  let roman()=context align(center,text(size:10.5pt)[第 #counter(page).display("I") 页])
  set page(numbering:"I",footer:roman())
  counter(page).update(1)
  if s("abstract")!=none {
    align(center,text(font:song,size:15pt,meta.title))
    v(20pt)
    [#text(font:hei,weight:"bold")[［摘 要］] #slots.abstract]
    kw("keywords_list",[［关键词］])
  }
  if s("abstract-en")!=none {
    pagebreak(weak:true)
    if g("title_en")!=""{ align(center,text(font:latin-serif,size:15pt,g("title_en"))) }
    v(20pt)
    [#strong[［Abstract］] #slots.at("abstract-en")]
    kw("keywords_en_list",[［Keywords］])
  }
  pagebreak(weak:true)
  set page(numbering:none,footer:none)
  align(center,heading(numbering:none,outlined:false)[目　录])
  {set par(first-line-indent:0pt);outline(title:none,depth:2,indent:1em)}
  pagebreak(weak:true)
  set page(numbering:"1",number-align:center+bottom,footer:context {
    let first=query(<tccu-main-start>).first(default:none)
    let last=query(<tccu-main-end>).first(default:none)
    if first!=none and last!=none and here().page()<=last.location().page(){
      align(center,text(size:10.5pt)[共 #str(last.location().page()-first.location().page()+1) 页　第 #str(here().page()-first.location().page()+1) 页])
    }
  })
  counter(page).update(1)
  [#metadata(none)<tccu-main-start>]
  let intro-content=s("introduction")
    let intro-nodes=if intro-content in (none,[]){()}else if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
  if intro-titled{pagebreak(weak:true);for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{fmt([引言],s("introduction"))}
  {
    let chap(n)=numbering("1-1",calc.max(1,counter(heading).get().first()),n)
    show figure: set figure(numbering:chap)
    show math.equation: set math.equation(numbering:chap)
    show heading.where(level:1):h=>{
      if h.numbering!=none{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    slots.body
  }
  fmt([结　论],s("conclusion"))
  if named {fmt([致　谢],s("acknowledgements"))}
  if slots.at("bibliography",default:none) not in (none,[]){fmt([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt))}
  fmt([注　释],s("endnotes"))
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
  if s("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(s("appendix"))}
  [#metadata(none)<tccu-main-end>]
  if named and g("back_cover")!=""{pagebreak(weak:true);oni-embed-pdf-pages(g("back_cover"))}
}
