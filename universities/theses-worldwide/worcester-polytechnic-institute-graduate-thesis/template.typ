#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let value(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let doctoral=value("degree_type")!="masters"
  let degree=if filled(value("degree")){value("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let size=int(value("body_size",d:"12"))*1pt
  let leading=if value("spacing")=="double"{1.3*size}else{.5*size}
  let single=.15*size
  let continuous=value("pagination")=="continuous"
  let full=("abstract","acknowledgements","dedication","introduction","body","conclusion","appendix","bibliography").any(has)
  let body-present=("introduction","body","conclusion","appendix","bibliography").any(has)
  let next()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set par(leading:5.9pt,spacing:5.9pt,first-line-indent:0pt)
  {
    set block(above:0pt,below:0pt)
    align(center,{
      if full or filled(author){
        v(24pt)
        text(size:17pt,weight:"bold",meta.title)
        if filled(author){
          v(10pt)
          [by]
          parbreak()
          strong(author)
        }
        v(24pt)
        [A #if doctoral{[Dissertation]}else{[Thesis]}]
        parbreak()
        [Submitted to the Faculty]
        parbreak()
        [of the]
        parbreak()
        [WORCESTER POLYTECHNIC INSTITUTE]
        parbreak()
        [in partial fulfillment of the requirements for the]
        parbreak()
        [Degree of #degree]
        if filled(value("department")){
          parbreak();[in];parbreak();value("department")
        }
        if filled(value("date")){v(18pt);value("date")}
      }else if filled(meta.title){text(size:17pt,weight:"bold",meta.title)}
    })
    if (full or filled(author)) and not meta.is_blind{
      let members=()
      if filled(value("advisor")){members.push([#value("advisor"), Major #if doctoral{[Dissertation]}else{[Thesis]} Advisor])}
      if filled(value("coadvisor")){members.push([#value("coadvisor"), Co-Advisor])}
      for m in value("committee").split("\n").filter(filled){members.push([#m])}
      if filled(value("department_head")){members.push([#value("department_head"), Department Head])}
      if members.len()>0{
        v(26pt)
        if value("approval")=="lines"{
          [APPROVED:]
          for m in members{
            v(9pt)
            block(width:100%,sticky:true,{
              line(length:156pt,stroke:.5pt)
              v(1.5pt)
              m
            })
          }
        }else{
          strong[Committee Members:]
          v(9pt)
          {
            set par(leading:1.8pt,spacing:1.8pt)
            for m in members{m;parbreak()}
          }
        }
      }
    }
  }
  if full{
    next()
    set page(numbering:if continuous{"1"}else{"i"},footer:context align(if continuous{right}else{center},text(size:12pt,counter(page).display(if continuous{"1"}else{"i"}))),footer-descent:10pt)
    counter(page).update(2)
    next()
    set text(size:size)
    set par(leading:leading,spacing:leading+size*.5,first-line-indent:0pt,justify:false)
    set heading(numbering:none,supplement:none)
    show heading:set text(size:size+4pt,weight:"bold")
    show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
    show heading:set block(sticky:true,above:leading+size*.5,below:leading)
    let front(t,listed:true)=heading(level:1,numbering:none,supplement:none,outlined:listed,bookmarked:true,t)
    if has("abstract"){front([Abstract]);slot("abstract");next()}
    if not meta.is_blind and has("acknowledgements"){front([Acknowledgements]);slot("acknowledgements");next()}
    if not meta.is_blind and has("dedication"){front([Dedication]);slot("dedication");next()}
    if body-present{
      front([Table of Contents],listed:false)
      {
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        show outline.entry:set text(size:size,weight:"regular")
        show outline.entry:set block(above:3pt,below:3pt)
        show outline.entry:it=>{
          let e=it.element
          let prefix=if it.level==1 and e.supplement==[Appendix]{if e.numbering==none{[Appendix:]}else{[Appendix #it.prefix():]}}else{it.prefix()}
          link(e.location(),it.indented(prefix,[#it.body() #box(width:1fr,repeat([.],gap:.14em)) #it.page()]))
        }
        outline(title:none,target:heading.where(outlined:true),depth:3,indent:18pt)
      }
      next()
    }
    let list-page(t,s)={
      front(t)
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show outline.entry:set text(size:size,weight:"regular")
      outline(title:none,target:s)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([List of Figures],figure.where(kind:image,outlined:true))}
    if body-present{
      set page(numbering:"1",footer:context align(if continuous{right}else{center},text(size:12pt,counter(page).display("1"))))
      if not continuous{counter(page).update(1)}
      next()
      set par(leading:leading,spacing:leading+size*.5,first-line-indent:0pt,justify:false)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading:set text(size:size+2pt,weight:"bold")
      show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show heading:set block(sticky:true,above:leading+size*.5,below:leading)
      show heading.where(level:1):set text(size:size+4pt)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):set block(above:0pt,below:leading)
      show heading.where(level:3):set text(style:"italic",size:size)
      show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:"1",gap:4pt)
      set figure.caption(separator:[. ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:leading,below:leading)
      show:oni-figures.with(layout:f=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if f.above{
          f.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(center,f.captions))
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:leading,below:leading)
      let started=state("wpi-chapter",false)
      let chapter()=context{if started.get(){next()};started.update(true)}
      let contents(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,t) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,t)}
          contents(slot(k))
        }
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let total=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if total>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if total>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,[Appendix#if total>1{[ #context counter(heading).display("A")]}: #it.body])
        if total==0{heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
      if has("bibliography"){
        next()
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,it.body)
        front([Bibliography])
        render-bib(slot("bibliography"),size:size,leading:single,entry-spacing:leading+size*.5,hanging-indent:36pt)
      }
    }
  }
}
