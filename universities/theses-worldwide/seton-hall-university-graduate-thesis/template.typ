#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let mode=get("document_kind",d:"thesis")
  let doc=mode=="dissertation"
  let kind=if doc{"dissertation"}else if mode=="project"{"scholarly project"}else{"thesis"}
  let font=("Times New Roman",)+latin-serif
  let sz=12pt
  let lead=sz
  let single=.15*sz
  let covers=false
  let committee=get("committee").split("\n").filter(n=>n!="")
  let year=if has(get("copyright_year")){get("copyright_year")}else{get("graduation").split(" ").last()}
  let sn=get("section_numbering",d:"yes")=="yes"
  let copyright=true
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has(at("body")){seq(at("body"))}else{()}
  let app=if has(at("appendix")){seq(at("appendix"))}else{()}
  let margins=1in
  let foot(fmt)=context {
    let start=if fmt=="1"{query(<shu-body-start>).first(default:none)}else{query(<shu-front-start>).first(default:none)}
    if start!=none{align(center,text(size:12pt,font:font,numbering(fmt,here().page()-start.location().page()+if fmt=="1"{1}else{2})))}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"us-letter",margin:margins,header:none,footer:none)
  set text(font:font,size:sz,lang:"en",hyphenate:false,top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead)
  align(center,{
    v(54pt)
    meta.title
    if has(name){linebreak();[by];linebreak();name}
    v(1fr)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      if mode=="thesis" and has(get("chair")){[Master's Project Adviser: #get("chair")]}
      if mode!="thesis" and (has(get("chair")) or committee.len()>0){
        [#if doc{[Dissertation Committee]}else{[Project Committee]}]
        if has(get("chair")){linebreak();get("chair")}
      }
      for n in committee{linebreak();n}
    }
    v(1fr)
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      [A #kind submitted in partial fulfillment of the requirements for the degree of]
      if has(get("degree_name")){linebreak();get("degree_name")}
      if has(get("academic_unit")){linebreak();get("academic_unit")}else if has(get("program")){linebreak();get("program")}
      linebreak()
      [Seton Hall University]
      linebreak()
      [South Orange, NJ]
      if has(get("graduation")){linebreak();get("graduation").split(" ").last()}
    }
    v(48pt)
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    set page(numbering:"i",footer:foot("i"),footer-descent:21pt)
    counter(page).update(2)
    [#metadata(none) <shu-front-start>]
    align(center+horizon,{
      if has(name){[© #name #year]}
      linebreak()
      [All Rights Reserved]
    })
    pagebreak(weak:true)
    {
      set text(font:("Arial",)+latin-sans,size:14pt,top-edge:14pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:8pt)
      align(center,text(size:16pt,top-edge:16pt,{
        if has(get("academic_college")){get("academic_college")}
        if has(get("academic_unit")){linebreak();get("academic_unit")}
      }))
      v(23pt)
      align(center,text(size:16pt,top-edge:16pt)[APPROVAL FOR SUCCESSFUL DEFENSE])
      v(15pt)
      [#name has successfully defended and made the required modifications to the text of the #if doc{[doctoral dissertation]}else if mode=="project"{[scholarly project]}else{[master's thesis]} for the #get("degree_name") during this #get("approval_term").]
      v(24pt)
      align(center,text(size:16pt,top-edge:16pt,upper([#if doc{[Dissertation]}else if mode=="project"{[Project]}else{[Thesis]} Committee])))
      let sign(n,role)=block(width:100%,above:30pt,below:0pt,{
        pdf.artifact(line(length:100%,stroke:.6pt))
        v(1pt)
        grid(columns:(1fr,auto),column-gutter:12pt,align:left+top,[#n #role],[Date])
      })
      if has(get("chair")){sign(get("chair"),[Mentor])}
      for n in committee{sign(n,[Committee Member])}
    }
    pagebreak(weak:true)
    let major(n,c,outlined:true,newpage:true)={
      if newpage{pagebreak(weak:true)}
      {
        show heading:set text(weight:"bold",size:sz)
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.numbering==none{[]}
        else if e.level==1 and e.element.supplement==[Appendix]{[Appendix #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.level==1{[Chapter #numbering("I",counter(heading).at(e.element.location()).first()): ]}
        else{e.prefix()},
        [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:6,indent:sz)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context {
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix() ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("abstract")){
      major([ABSTRACT],{
        at("abstract")
        if has(get("keywords")){
          v(1fr)
          [#emph[Keywords:] #get("keywords")]
        }
      })
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:foot("1"))
    counter(page).update(1)
    [#metadata(none) <shu-body-start>]
    show:oni-academic-defaults.with(continued:(p,last)=>if p==0{none}else{
      context pad(bottom:4pt,align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
    })
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    set heading(numbering:if sn{"I.1"}else{none})
    show heading:set text(size:sz,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    show heading:set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):set heading(supplement:[Chapter],numbering:"I")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
      CHAPTER #context counter(heading).display("I"): #upper(it.body)
    ]))
    show heading.where(level:3):set text(style:"italic")
    show heading.where(level:4):set text(style:"normal",weight:"bold")
    show heading.where(level:5):set text(style:"italic",weight:"regular")
    show heading.where(level:6):set text(style:"normal",weight:"regular")
    set figure(numbering:"1",gap:6pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:if get("figure_caption",d:"top")=="top"{top}else{bottom})
    show figure.caption:it=>block(width:100%,below:4pt,sticky:it.kind==table or get("figure_caption",d:"top")=="top",{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(left,[#strong[#it.supplement #context it.counter.display(it.numbering)] #linebreak() #emph(it.body)])
    })
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:lead)
    show footnote.entry:set text(size:sz)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:lead)
    counter(heading).update(0)
    if has(at("body")){
      for node in body{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      major([REFERENCES],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:if sn{"A.1"}else{none})
      show heading.where(level:1):set heading(supplement:[Appendix],numbering:"A")
      show heading.where(level:1):it=>{
        let title=align(center,[APPENDIX #context counter(heading).display("A"): #upper(it.body)])
        if covers{align(center+horizon,title);pagebreak(weak:true)}
        else{block(width:100%,above:0pt,below:lead,sticky:true,title)}
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
