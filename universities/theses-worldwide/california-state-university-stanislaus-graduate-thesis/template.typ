#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let name=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=if get("document_kind",d:"thesis")=="dissertation"{"Dissertation"}else if get("document_kind")=="project"{"Project"}else{"Thesis"}
  let part=get("export_part",d:"complete")
  let cover=part!="body"
  let main=part!="front"
  let sz=12pt
  let lead=15.6pt
  let single=1.8pt
  let title=upper(meta.title)
  let members=if meta.is_blind{()}else{get("committee").split("\n\n").filter(x=>x!="")}
  let copyrights=not meta.is_blind and has(name) and has(get("copyright_year"))
  let front-count=2 + if copyrights{1}else{0} + if has(at("dedication")) and not meta.is_blind{1}else{0} + if has(at("acknowledgements")) and not meta.is_blind{1}else{0}
  let full= (
    has(at("body")) or has(at("abstract")) or has(at("bibliography")) or has(at("appendix"))
    or (not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))))
  )
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let app=if has(at("appendix")){seq(oni-run-in-headings(at("appendix"),levels:(5,6)))}else{()}
  let app-count=calc.max(1,app.filter(is-top).len())
  let footer(fmt)=context align(center,counter(page).display(fmt))
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  show:oni-academic-defaults
  set page(paper:"us-letter",margin:(top:1in,left:1in,right:1in,bottom:1.25in),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  if cover{
    align(center,{
      title
      v(1fr)
      [A #kind Presented to the Faculty of]
      linebreak()
      [California State University, Stanislaus]
      v(1fr)
      [In Partial Fulfillment]
      linebreak()
      [of the Requirements for the]
      if has(get("degree_name")){linebreak();[Degree of #get("degree_name")]}
      v(1fr)
      [By]
      if has(name){linebreak();name}
      if has(get("graduation")){linebreak();get("graduation")}
    })
  }
  if full or part!="complete" {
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
    if cover{
      pagebreak(weak:true)
      align(center,{
        [Committee Members]
        v(1fr)
        title
        v(1fr)
        [by]
        if has(name){linebreak();name}
        v(1fr)
        for member in members{
          for (j,l) in member.split("\n").filter(x=>x!="").enumerate(){if j>0{linebreak()};l}
          v(1fr)
        }
      })
      if copyrights{
        pagebreak(weak:true)
        align(center+horizon,{
          [© #get("copyright_year")]
          linebreak()
          name
          linebreak()
          [ALL RIGHTS RESERVED]
        })
      }
      if not meta.is_blind and (has(at("dedication")) or has(at("acknowledgements"))){
        pagebreak(weak:true)
        {
          set page(numbering:"i",footer:footer("i"),footer-descent:6pt)
          counter(page).update(if copyrights{4}else{3})
          set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead)
          if has(at("dedication")){major([DEDICATION],at("dedication"))}
          if has(at("acknowledgements")){major([ACKNOWLEDGEMENTS],at("acknowledgements"))}
        }
      }
    }
    if main {
      if cover{pagebreak(weak:true)}
      set page(numbering:"i",footer:footer("i"),footer-descent:6pt)
      if part=="body"{
        let raw=get("front_pages")
        let n=if raw.match(regex("^[0-9]+$"))!=none and int(raw)>0{int(raw)+1}else{front-count+1}
        counter(page).update(n)
      }
      set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
      major([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        align(right,[PAGE])
        if part=="body" {
          let pos=2+if copyrights{1}else{0}
          for (k,n) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
            if not meta.is_blind and has(at(k)){
              pos+=1
              let raw=get("acknowledgements_page")
              if k=="acknowledgements" and raw.match(regex("^[0-9]+$"))!=none and int(raw)>0{pos=int(raw)}
              [#n #box(width:1fr,repeat([.],gap:.07em)) #numbering("i",pos)]
              parbreak()
            }
          }
        }
        show outline.entry:e=>block(above:if e.level==1{lead}else{single},below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
          if e.element.supplement==[Appendix] and e.element.numbering!=none{[#numbering("A",counter(heading).at(e.element.location()).first()). ]}else{[]},
          [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
        )))
        outline(title:none,depth:3,indent:.5in)
      },outlined:false)
      if has(at("abstract")){major([ABSTRACT],at("abstract"))}
      pagebreak(weak:true)
      set page(numbering:"1",footer:footer("1"))
      counter(page).update(1)
      set heading(numbering:none)
      show heading:set text(size:sz,weight:"bold")
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,text(weight:"regular",upper(it.body))))
      show heading.where(level:2):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(center,it.body))
      show heading.where(level:3):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(left,it.body))
      show heading.where(level:4):it=>block(width:100%,above:lead+4pt,below:lead,sticky:true,align(left,emph(it.body)))
      show heading.where(level:5):it=>strong[#it.body. ]
      show heading.where(level:6):it=>strong(emph[#it.body. ])
      show heading.where(level:1):set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading.where(level:2):set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading.where(level:3):set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading.where(level:4):set par(first-line-indent:0pt,leading:lead,spacing:lead)
      set figure(numbering:"1",gap:6pt)
      show figure:set block(above:lead+4pt,below:lead)
      show figure.caption:set block(width:100%,below:4pt)
      show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show figure.caption:set align(left)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      set math.equation(numbering:"(1)")
      set table(inset:(x:4pt,y:4pt),align:left+top)
      show table:set par(first-line-indent:0pt,leading:single,spacing:lead)
      show footnote.entry:set text(size:sz)
      show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show quote.where(block:true):set block(inset:(left:.5in))
      show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
      counter(heading).update(0)
      if has(at("body")){
        for node in seq(oni-run-in-headings(at("body"),levels:(5,6))){
          if is-top(node){pagebreak(weak:true)}
          node
        }
      }
      if has(at("bibliography")){
        pagebreak(weak:true)
        {
          show heading.where(level:1):it=>align(center+horizon,it.body)
          heading(level:1,numbering:none,[REFERENCES])
        }
        pagebreak(weak:true)
        major([REFERENCES],{
          set par(first-line-indent:0pt,leading:lead,spacing:lead)
          render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)
        },outlined:false)
      }
      if has(at("appendix")){
        pagebreak(weak:true)
        {
          show heading.where(level:1):it=>align(center+horizon,it.body)
          heading(level:1,numbering:none,if app-count>1{[APPENDICES]}else{[APPENDIX]})
        }
        pagebreak(weak:true)
        counter(heading).update(0)
        set heading(numbering:if app-count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,{
          [APPENDIX#if app-count>1{[ #context counter(heading).display("A")]}]
          linebreak()
          upper(it.body)
        }))
        if not app.any(is-top){heading(level:1,[Supplementary Material])}
        for node in app{
          if is-top(node){pagebreak(weak:true)}
          node
        }
      }
    }
  }
}
