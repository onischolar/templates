#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let lead=if get("line_spacing")=="2"{15.6pt}else{8.7pt}
  let next()=pagebreak(weak:true)
  let active=("declaration","acknowledgements","abbreviations","publications","abstract","body","bibliography","bib_manual","appendix").any(k=>has(at(k)))
  let degree=get("degree",d:"Doctor of Philosophy")
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"IE",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1.5em,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let folio(n)=context align(center,counter(page).display(n))
  let front(t,b,listed:true)={
    next()
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(50pt)
    text(size:18pt,weight:"bold",meta.title)
    if has(get("subtitle")){parbreak();text(size:14pt,get("subtitle"))}
    v(30pt)
    if has(name){name;parbreak()}
    if named and has(get("qualifications")){get("qualifications")}
    v(1fr)
    [Submitted for the award of #degree]
    parbreak()
    [Dundalk Institute of Technology \ Dublin City University]
    if has(get("school")){parbreak();get("school")}
    if named and has(get("supervisors")){parbreak();[Supervisor(s): #get("supervisors")]}
    if named and has(get("external_supervisors")){parbreak();[External supervisor(s): #get("external_supervisors")]}
    if has(get("volume")){v(10pt);get("volume")}
    if has(get("date")){v(15pt);get("date")}
    v(1fr)
  }))
  if active{
    next()
    set page(numbering:"i",footer:folio("i"),footer-descent:16pt)
    counter(page).update(2)
    if named and has(at("declaration")){
      heading(level:1,numbering:none)[Declaration]
      at("declaration")
      v(24pt)
      [Signed (Candidate):]
      line(length:2in,stroke:.5pt)
      if has(get("student_id")){parbreak();[ID No.: #get("student_id")]}
      if has(get("declaration_date")){parbreak();[Date: #get("declaration_date")]}
    }
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    front([Table of Contents],{
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
      show outline.entry:e=>context{
        let h=e.element
        if h.level==1 and h.numbering=="A.1"{link(h.location(),e.indented([], [Appendix #e.prefix(): #h.body #box(width:1fr,e.fill) #e.page()]))}else{e}
      }
      outline(title:none,depth:4)
    },listed:false)
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    for (t,k) in (([List of Tables],table),([List of Figures],image)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:3pt,spacing:4pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    if named and has(at("publications")){front([Publications],at("publications"))}
    if has(at("abstract")){
      front([Abstract],{
        set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
        strong(meta.title)
        if has(name){parbreak();name}
        v(10pt)
        at("abstract")
      })
    }
    next()
    set page(numbering:"1",footer:folio("1"),footer-descent:16pt)
    counter(page).update(1)
    counter(heading).update(0)
    {
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front([References],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:1.5em,leading:lead,entry-spacing:lead)}
        else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,above:0pt,below:lead,sticky:true,strong([Appendix #counter(heading).display("A"): #h.body]))
      let a=at("appendix")
      let nodes=if a.has("children"){a.children}else{(a,)}
      let groups=()
      let current=()
      for item in nodes{
        if item.func()==heading and item.depth==1 and current.len()>0{groups.push(current);current=()}
        current.push(item)
      }
      if current.len()>0{groups.push(current)}
      for (i,group) in groups.enumerate(){
        next()
        let letter=numbering("A",i+1)
        let pn(n)=letter+"-"+str(n)
        set page(numbering:pn,footer:folio(pn),footer-descent:16pt)
        counter(page).update(1)
        if not group.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Supplementary material]}
        group.join()
      }
    }
  }
}
