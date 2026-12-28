#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doc=get("document_kind",d:"thesis")=="dissertation"
  let type-name=if doc{"Dissertation"}else{"Thesis"}
  let chapters=get("structure",d:"chapter")=="chapter"
  let numbered=not chapters or get("subheading_numbers",d:"no")=="yes"
  let lead=15.6pt
  let single=1.8pt
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app-nodes=if has(at("appendix")){seq(at("appendix"))}else{()}
  let app-count=app-nodes.filter(is-top).len()
  let committee=get("committee").split("\n").filter(x=>x!="")
  let prior=get("prior_degrees").split("\n").filter(x=>x!="")
  let sign(n,role)=block(width:100%,{
    set par(first-line-indent:0pt,leading:single,spacing:single)
    v(30pt)
    pdf.artifact(line(length:90%,stroke:.6pt))
    linebreak()
    if has(n){n;linebreak()}
    role
  })
  let foot(fmt)=context align(center,counter(page).display(fmt))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:1in,header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  align(center,{
    upper(meta.title)
    v(52pt)
    [A #type-name]
    linebreak()
    [by]
    if has(name){linebreak();upper(name)}
    if prior.len()>0{
      v(35pt)
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        for (i,d) in prior.enumerate(){if i>0{linebreak()};d}
      }
    }
    v(45pt)
    [Submitted in Partial Fulfillment of the Requirements for the Degree of]
    if has(get("degree_name")){v(50pt);upper(get("degree_name"))}
    if has(get("program")){linebreak();[in];linebreak();upper(get("program"))}
    v(48pt)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [Texas A&M University-Corpus Christi]
      linebreak()
      [Corpus Christi, Texas]
    }
    if has(get("graduation")){v(28pt);get("graduation")}
  })
  if full{
    pagebreak(weak:true)
    align(center+horizon,{
      [© #name]
      linebreak()
      [All Rights Reserved]
      if has(get("graduation")){linebreak();get("graduation")}
    })
    pagebreak(weak:true)
    align(center,{
      upper(meta.title)
      v(if not doc and committee.len()>2{42pt}else{65pt})
      [A #type-name]
      linebreak()
      [by]
      if has(name){linebreak();upper(name)}
      v(if not doc and committee.len()>2{48pt}else{65pt})
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        [This #lower(type-name) meets the standards for scope and quality of]
        linebreak()
        [Texas A&M University-Corpus Christi and is hereby approved.]
      }
      if not meta.is_blind{
        if doc{
          let ms=((get("chair"),[Chair]),)+if has(get("cochair")){((get("cochair"),[Co-Chair]),)}else{()}
          let rest=committee.map(m=>(m,[Committee Member]))
          let rep=((get("graduate_representative"),[Graduate Faculty Representative]),)
          v(18pt)
          grid(columns:(1fr,1fr),column-gutter:.5in,row-gutter:20pt,align:(center+top,center+top),..(ms+rest+rep).map(x=>sign(x.first(),x.last())))
        }else{
          v(16pt)
          block(width:3in,sign(get("chair"),[Chair]))
          let entries=if has(get("cochair")){((get("cochair"),[Co-Chair]),)}else{()}
          if committee.len()>0 or entries.len()>0{
            v(12pt)
            grid(columns:(1fr,1fr),column-gutter:.5in,row-gutter:8pt,align:(center+top,center+top),..(entries+committee.map(m=>(m,[Committee Member]))).map(x=>sign(x.first(),x.last())))
          }
        }
      }
      if has(get("graduation")){v(if (not doc and committee.len()+if has(get("cochair")){1}else{0}>2) or (doc and committee.len()>2){15pt}else{45pt});get("graduation")}
    })
    pagebreak(weak:true)
    set page(numbering:"i",footer:foot("i"),footer-descent:21pt)
    counter(page).update(4)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      v(15.6pt)
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if has(at("abstract")){major([ABSTRACT],{
      set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:lead)
      at("abstract")
    })}
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      align(right,[Page])
      show outline.entry:e=>block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{if app-count>1{[APPENDIX #numbering("A",counter(heading).at(e.element.location()).first()): ]}else{[APPENDIX: ]}}
        else if e.element.numbering==none{[]}
        else if e.level==1 and chapters{[CHAPTER #numbering("I",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[#counter(heading).at(e.element.location()).first(). ]}
        else{[#e.prefix()]},
        [#if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:.25in)
    })
    for (k,n) in ((image,[LIST OF FIGURES]),(table,[LIST OF TABLES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{major(n,{
          set par(first-line-indent:0pt,leading:single,spacing:lead)
          align(right,[Page])
          show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
            [#e.prefix().],
            [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
          )))
          outline(title:none,target:target)
        })}
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:"1.1")
    show heading.where(level:1):set heading(supplement:if chapters{[Chapter]}else{[Section]},numbering:if chapters{"I"}else{"1."})
    show heading.where(level:2):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:3):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:4):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:5):set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:6):set heading(numbering:if numbered{"1.1"}else{none})
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      #if chapters{[CHAPTER #context counter(heading).display("I")];linebreak()}else{[#context counter(heading).display("1.") ]}
      #upper(it.body)
    ]))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(if chapters{center}else{left},strong[
      #if numbered{[#context counter(heading).display("1.1") ]}#it.body
    ]))
    show heading.where(level:3):set text(weight:"bold")
    show heading.where(level:4):set text(weight:"bold",style:"italic")
    show heading.where(level:5):set text(style:"italic")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:it=>block(width:100%,below:4pt,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,{
        strong[#it.supplement #context it.counter.display(it.numbering)]
        linebreak()
        emph(it.body)
      })
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:lead,spacing:single)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(at("body")){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:if app-count>1{"A"}else{none})
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
        #if app-count>1{[APPENDIX #context counter(heading).display("A"): ]}else{[APPENDIX: ]}#upper(it.body)
      ]))
      if not app-nodes.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app-nodes{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
