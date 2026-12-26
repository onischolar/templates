#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=if get("document_kind",d:"thesis")=="project"{"Project"}else{"Thesis"}
  let font-key=get("font_choice",d:"arial")
  let sz=if font-key=="calibri" or font-key=="arial" or get("font_size",d:"12")=="11"{11pt}else{12pt}
  let font=if font-key=="arial"{("Arial",)+latin-sans}else if font-key=="calibri"{("Calibri",)+latin-sans}else if font-key=="helvetica"{("Helvetica",)+latin-sans}else{("Aptos",)+latin-sans}
  let lead=sz*1.3
  let single=sz*.15
  let step=sz+lead
  let top-title=upper(meta.title)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(oni-run-in-headings(at("appendix"),levels:(4,5)))}else{()}
  let app-count=calc.max(1,app.filter(is-top).len())
  let committee=if meta.is_blind{()}else{get("committee").split("\n").filter(x=>x!="")}
  let page-no(fmt)=context align(center,counter(page).display(fmt))
  let pyramid(t,limit:6in)=context {
    let words=t.split(" ")
    let rows=()
    let current=""
    let cap=limit
    for w in words{
      let trial=if current==""{w}else{current+" "+w}
      if current=="" or measure(text(trial)).width <= cap{current=trial}else{
        rows.push(current)
        cap=measure(text(current)).width
        current=w
      }
    }
    if current!=""{rows.push(current)}
    for (i,r) in rows.enumerate(){if i>0{linebreak()};r}
  }
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:(top:1in,left:1in,right:1in,bottom:1.25in),header:none,footer:none)
  set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  align(center,{
    pyramid(top-title)
    v(1fr)
    [A #kind Presented]
    linebreak()
    [to the Faculty of]
    linebreak()
    [California State University, Chico]
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")){linebreak();get("degree_name")}
    v(1fr)
    [by]
    if has(name){linebreak();[© #name]}
    if has(get("graduation")){linebreak();get("graduation")}
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")){
    pagebreak(weak:true)
    align(center,{
      pyramid(top-title)
      v(1fr)
      [A #kind]
      linebreak()
      [by]
      if has(name){linebreak();name}
      if has(get("graduation")){linebreak();get("graduation")}
      v(1fr)
      align(left,{
        [GRADUATE ADVISORY COMMITTEE:]
        v(lead)
        for (i,m) in committee.enumerate(){
          m
          if i < committee.len()-1{v(lead)}
        }
      })
      v(1fr)
    })
    pagebreak(weak:true)
    set page(numbering:"i",footer:page-no("i"),footer-descent:if sz==12pt{6pt}else{7pt})
    counter(page).update(3)
    set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
    let major(n,c,outlined:true)={
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if not meta.is_blind and get("publication_rights",d:"no")=="yes"{
      major([PUBLICATION RIGHTS],[
        No portion of this #lower(kind) may be reprinted or reproduced in any manner unacceptable to the usual copyright restrictions without the written permission of the author.
      ])
    }
    if not meta.is_blind and has(at("dedication")){major([DEDICATION],at("dedication"))}
    if not meta.is_blind and has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    if has(at("preface")){major([PREFACE],at("preface"))}
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      align(right,[PAGE])
      show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement==[Appendix]{[APPENDIX #numbering("A",counter(heading).at(e.element.location()).first())]}
        else if e.element.numbering==none{[]}
        else if e.level==1{[#numbering("I",counter(heading).at(e.element.location()).first()). ]}
        else{[]},
        [#if e.element.supplement!=[Appendix]{if e.level==1{upper(e.body())}else{e.body()}} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:3,indent:.5in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
      context{
        let target=figure.where(kind:k,outlined:true)
        if query(target).len()>0{
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            align(right,[PAGE])
            show outline.entry:e=>block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#numbering("1",..e.element.counter.at(e.element.location())). ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    if has(at("symbols")){major([LIST OF SYMBOLS],at("symbols"))}
    if has(at("abstract")){major([ABSTRACT],at("abstract"))}
    pagebreak(weak:true)
    set page(numbering:"1",footer:page-no("1"))
    counter(page).update(1)
    set heading(numbering:"I")
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead+2*step,sticky:true,align(center,{
      set par(first-line-indent:0pt,leading:lead)
      [CHAPTER #context counter(heading).display("I")]
      v(2*step)
      if it.body.has("text"){pyramid(upper(it.body.text),limit:3in)}else{block(width:3in,align(center,upper(it.body)))}
    }))
    show heading.where(level:2):it=>block(width:100%,above:lead,below:lead,sticky:true,align(center,{
      set par(first-line-indent:0pt,leading:single)
      if it.body.has("text"){pyramid(it.body.text,limit:3in)}else{block(width:3in,align(center,it.body))}
    }))
    show heading.where(level:3):it=>block(width:100%,above:lead,below:lead,sticky:true,align(left,{
      set par(first-line-indent:0pt,leading:single)
      underline(it.body)
    }))
    show heading.where(level:4):it=>[#underline(it.body). ]
    show heading.where(level:5):it=>[#h(.5in)#underline(it.body). ]
    show heading.where(level:6):it=>block(width:100%,above:lead,below:lead,sticky:true,underline(it.body))
    show quote.where(block:true):set block(inset:(left:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:lead+step,below:lead+step)
    show figure.caption:set block(width:100%,below:4pt,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    if has(at("body")){
      for node in seq(oni-run-in-headings(at("body"),levels:(4,5))){
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
    if has(at("bibliography")){
      let ref-title=if get("bibliography_heading")=="works-cited"{[WORKS CITED]}else{[REFERENCES]}
      major(ref-title,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)
      })
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      if app-count>1 {
        {
          show heading.where(level:1):it=>align(center+horizon,it.body)
          heading(level:1,numbering:none,[APPENDICES])
        }
        pagebreak(weak:true)
      }
      counter(heading).update(0)
      set heading(numbering:"A",supplement:[Appendix])
      show heading.where(level:1):set heading(supplement:[Appendix])
      show heading.where(level:1):it=>{
        align(center+horizon,[APPENDIX #context counter(heading).display("A")])
        pagebreak(weak:true)
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
      }
      if not app.any(is-top){heading(level:1,[Supplementary Material])}
      for node in app{
        if is-top(node){pagebreak(weak:true)}
        node
      }
    }
  }
}
