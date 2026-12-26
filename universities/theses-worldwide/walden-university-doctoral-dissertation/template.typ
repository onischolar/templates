#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let sz=12pt
  let lead=15.6pt
  let single=1.8pt
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(oni-run-in-headings(at("appendix"),levels:(5,6)))}else{()}
  let app-count=calc.max(1,app.filter(is-top).len())
  let roman()=context align(center,counter(page).display("i"))
  let arabic()=context{
    let start=query(<walden-main-start>).first(default:none)
    if start!=none{align(right,numbering("1",here().page()-start.location().page()+1))}
  }
  let title-page(abstract:false)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      if abstract{[Abstract];linebreak()}else{v(27.6pt)}
      title
      linebreak()
      [by]
      if has(name){linebreak();name}
      v(27.6pt)
      for (i,d) in get("prior_degrees").split("\n").filter(x=>x!="").enumerate(){if i>0{linebreak()};d}
      v(55.2pt)
      [Dissertation Submitted in]
      if get("fulfillment",d:"partial")=="partial"{[ Partial]}
      [ Fulfillment]
      linebreak()
      [of the Requirements for the Degree of]
      linebreak()
      [Doctor of Philosophy]
      if has(get("program")){linebreak();get("program")}
      v(69pt)
      [Walden University]
      if has(get("graduation")){linebreak();get("graduation")}
    })
  }
  set document(title:title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:85pt,bottom:86.5pt),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  if not meta.is_blind and get("certification",d:"no")=="yes" and has(name) and has(get("college")) and has(get("committee")) and has(get("provost")) {
    align(center,{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      v(7.5pt)
      [Walden University]
      v(43pt)
      get("college")
      v(55.2pt)
      [This is to certify that the doctoral dissertation by]
      v(27.6pt)
      strong(name)
      v(27.6pt)
      [has been found to be complete and satisfactory in all respects,]
      linebreak()
      [and that any and all revisions required by]
      linebreak()
      [the review committee have been made.]
      v(13.8pt)
      strong[Review Committee]
      linebreak()
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        for (i,m) in get("committee").split("\n").filter(x=>x!="").enumerate(){if i>0{linebreak()};m}
      }
      v(82.8pt)
      strong[Chief Academic Officer and Provost]
      linebreak()
      get("provost")
      v(41.4pt)
      [Walden University]
      if has(get("graduation")){linebreak();get("graduation").split(" ").last()}
    })
    pagebreak(weak:true)
  }
  if has(at("abstract")){
    title-page(abstract:true)
    pagebreak(weak:true)
    align(center,[Abstract])
    at("abstract")
    pagebreak(weak:true)
  }
  title-page()
  if has(at("body")) or has(at("bibliography")) or has(at("appendix")){
    let major(n,c,outlined:true,bold:false)={
      pagebreak(weak:true)
      {
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading:set text(size:sz,weight:if bold{"bold"}else{"regular"})
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if not meta.is_blind and has(at("dedication")){major([Dedication],at("dedication"),outlined:false)}
    if not meta.is_blind and has(at("acknowledgements")){major([Acknowledgments],at("acknowledgements"),outlined:false)}
    pagebreak(weak:true)
    set page(numbering:"i",footer:roman(),footer-descent:0pt)
    counter(page).update(1)
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{
          if app-count>1{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}else{[Appendix: ]}
        }else if e.element.numbering==none{[]}
        else if e.level==1{[Chapter #counter(heading).at(e.element.location()).first(): ]}
        else{[]},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (k,n) in ((table,[List of Tables]),(image,[List of Figures])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",margin:(left:1.5in,right:1in,top:92.8pt,bottom:1in),header:arabic(),footer:none,header-ascent:9.6pt)
    counter(page).update(1)
    [#metadata(none)<walden-main-start>]
    set heading(numbering:"1")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"bold")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(weight:"regular",[
      Chapter #context counter(heading).display("1"): #it.body
    ])))
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set align(left)
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set text(style:"italic")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:4):set par(first-line-indent:0pt,leading:lead)
    show heading.where(level:2):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:3):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:4):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:5):it=>strong[#it.body. ]
    show heading.where(level:6):it=>strong(emph[#it.body. ])
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.caption:c=>block(width:100%,sticky:true,below:4pt,align(left,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      strong[#c.supplement #context c.counter.display(c.numbering)]
      linebreak()
      emph(c.body)
    }))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    show quote.where(block:true):set block(inset:(left:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(5,6))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([References],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      },bold:true)
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set figure(outlined:false)
      set heading(numbering:if app-count>1{"A"}else{none},supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong[
        Appendix#if app-count>1{[ #context counter(heading).display("A")]}: #it.body
      ]))
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
