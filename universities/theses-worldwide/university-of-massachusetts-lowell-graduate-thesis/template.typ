#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let present(c)=c not in (none,"",[],[ ],())
  let slot(k)=slots.at(k,default:[])
  let has(k)=present(slot(k))
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let person=authors.join(", ")
  let phd=val("degree_type",d:"doctoral")=="doctoral"
  let degree=if present(val("degree")){val("degree")}else if phd{"Doctor of Philosophy"}else{"Master of Science"}
  let college=val("college")
  let program=val("program")
  let date=val("submission_date")
  let yr=if present(val("copyright_year")){val("copyright_year")}else{date.split(" ").last()}
  let adviser=if meta.is_blind{""}else{val("advisor")}
  let members=if meta.is_blind{()}else{val("committee").split("\n").filter(present)}
  let main=("introduction","body","conclusion","bibliography","additional-references","appendix","vita").any(has)
  let full=main or ("abstract","dedication","acknowledgements","signature_page").any(has)
  let gap=15.6pt
  let single=1.8pt
  let plane=(left:1.25in,right:1.25in,top:1in,bottom:1in)
  let next()=pagebreak(weak:true)
  let sequence(c)=c.at("children",default:(c,))
  let heading1(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let folio-form=state("uml-folio","i")
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:plane,numbering:none,header:none,footer:none)
  let title-text()=text(size:14pt,meta.title)
  let cover-body()={
    set par(first-line-indent:0pt,leading:gap)
    align(center,{
      if full or present(college) or present(date){
        v(28pt)
        title-text()
        v(27.6pt)
        if phd{[A Dissertation Presented]}else{[A Thesis Presented]}
        parbreak()
        [By]
        if present(person){parbreak();person}
        v(55.2pt)
        if present(college){[Submitted to the #college,];parbreak()}
        [University of Massachusetts Lowell,]
        parbreak()
        [In partial fulfillment of the requirements for the degree of]
        v(27.6pt)
        upper(degree)
        if present(yr){parbreak();yr}
        v(1fr)
        if present(program){upper(program)}
      }else{if present(meta.title){title-text()}}
    })
  }
  cover-body()
  if full{
    next()
    {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      align(center,{
        v(1.1em)
        v(1fr)
        if present(person){
          [© #yr by #person]
          parbreak()
          [All Rights Reserved]
        }
        v(1fr)
      })
    }
    next()
    {
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      if has("signature_page"){
        set figure(numbering:none,outlined:false)
        slot("signature_page")
      }
      else{
        align(center,{
          v(24pt)
          title-text()
          v(27.6pt)
          [BY]
          if present(person){parbreak();person}
          if not meta.is_blind{
            for d in val("prior_degrees").split("\n").filter(present){parbreak();d}
          }
          v(27.6pt)
          [SUBMITTED IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]
          parbreak()
          [FOR THE DEGREE OF #upper(degree)]
          if present(program){parbreak();upper(program)}
          parbreak()
          [UNIVERSITY OF MASSACHUSETTS LOWELL]
        })
        if not meta.is_blind and (present(person) or present(adviser) or members.len()>0){
          v(18pt)
          set par(leading:single,spacing:single,first-line-indent:0pt)
          let sign(label,name,dated:false)=block(width:100%,breakable:false,above:10pt,{
            if dated{grid(columns:(auto,1fr,auto,72pt),column-gutter:8pt,align:left+bottom,label,line(length:100%,stroke:.6pt),[Date:],line(length:100%,stroke:.6pt))}
            else{grid(columns:(auto,1fr),column-gutter:8pt,align:(left+bottom,left+bottom),label,line(length:100%,stroke:.6pt))}
            if present(name){pad(left:18pt,name)}
          })
          sign([Author's signature],person,dated:true)
          sign(if phd{[Dissertation supervisor]}else{[Thesis supervisor]},adviser)
          for m in members{sign([Committee member],m)}
        }
      }
    }
    next()
    {
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      align(center,{
        v(24pt)
        title-text()
        v(27.6pt)
        [By]
        if present(person){parbreak();person}
        parbreak()
        if phd{[Abstract of a Dissertation Submitted to the Faculty of the]}else{[Abstract of a Thesis Submitted to the Faculty of the]}
        if present(college){parbreak();college}
        parbreak()
        [In Partial Fulfillment of the Requirements]
        v(27.6pt)
        [For the Degree of]
        parbreak()
        degree
        if present(program){parbreak();program}
        parbreak()
        [University of Massachusetts Lowell]
        if present(date){parbreak();date}
      })
      if present(adviser){
        v(1fr)
        if phd{[Dissertation Supervisor: #adviser]}else{[Thesis Supervisor: #adviser]}
        if present(val("advisor_title")){parbreak();val("advisor_title")}
      }
    }
    next()
    set page(numbering:"i",header:none,footer:context align(center,counter(page).display(folio-form.get())),footer-descent:15pt)
    counter(page).update(4)
    next()
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt)
    show heading:set block(above:gap,below:gap,sticky:true)
    show heading.where(level:1):set align(center)
    let front(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    front([ABSTRACT])
    if has("abstract"){slot("abstract")}
    next()
    if not meta.is_blind and has("dedication"){front([DEDICATION]);slot("dedication");next()}
    if not meta.is_blind and has("acknowledgements"){front([ACKNOWLEDGMENTS]);slot("acknowledgements");next()}
    let toc-entry(it)={
      let c=if it.element.func()==heading and it.level==1 and it.element.numbering!=none{upper(it.body())}else{it.body()}
      let p=it.prefix()
      block(width:100%,above:if it.level==1{gap+6.9pt}else{gap},below:gap,link(it.element.location(),it.indented(p,[#c #box(width:1fr,repeat[.]) #it.page()])))
    }
    if main{
      front([TABLE OF CONTENTS])
      {
        set par(first-line-indent:0pt,leading:gap,spacing:gap)
        align(right,[Page])
        show outline.entry:it=>toc-entry(it)
        outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
      }
      next()
    }
    let list-page(title,sel)={
      front(title,listed:true)
      set par(first-line-indent:0pt,leading:gap,spacing:gap)
      align(right,[Page])
      show outline.entry:it=>{
        let c=it.body()
        let short=if c.func()==text{c.text.split(".").first()}else{c}
        block(width:100%,above:gap+6.9pt,below:gap,link(it.element.location(),it.indented(it.prefix(),[#short #box(width:1fr,repeat[.]) #it.page()])))
      }
      outline(title:none,target:sel,indent:18pt)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true))}
    if main{
      folio-form.update("1")
      set page(numbering:"1")
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I",..n.pos())}else{numbering("I.1",..n.pos())},supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:2*gap,sticky:true,align(center,underline({
        if it.numbering!=none{context numbering(it.numbering,..counter(heading).at(it.location()));h(.5em)}
        upper(it.body)
      })))
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set text(weight:"bold")
      show heading.where(level:3):set align(left)
      show heading.where(level:3):set text(style:"italic")
      show heading.where(level:4):set align(left)
      show heading.where(level:4):set text(weight:"bold",style:"italic")
      show heading.where(level:5):set align(left)
      show heading.where(level:5):set text(style:"italic")
      show heading:set block(above:gap+13.8pt,below:gap,sticky:true)
      set figure(numbering:"1",gap:6pt)
      set math.equation(numbering:"(1)",number-align:right)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:gap,below:gap)
      show: oni-figures.with(layout:p=>{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        if p.above{
          p.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
          v(4pt)
          p.body
        }else{
          p.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(left,p.captions))
        }
        if p.note!=none{block(width:100%,above:4pt,p.note)}
        p.footnotes
      })
      set footnote(numbering:"a")
      set footnote.entry(indent:30pt,clearance:27.6pt,gap:single)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:30pt,right:30pt),above:gap,below:gap)
      let begun=state("uml-body",false)
      let start()=context{
        if begun.get(){next()}
        begun.update(true)
        v(72pt)
      }
      let content(c)=for x in sequence(c){
        if heading1(x){start()}
        x
      }
      for (k,title) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not sequence(slot(k)).any(heading1) and (k!="body" or not has("introduction")){start();heading(level:1,title)}
          content(slot(k))
        }
      }
      if has("bibliography"){
        next()
        v(72pt)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:gap,sticky:true,align(center,underline(upper(it.body))))
        front([LITERATURE CITED],listed:true)
        {
          show par.where(hanging-indent:36pt):it=>block(breakable:false,above:single,below:gap,it)
          render-bib(slot("bibliography"),size:12pt,leading:single,entry-spacing:gap,hanging-indent:36pt)
        }
      }
      if has("additional-references"){
        next()
        v(72pt)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:gap,sticky:true,align(center,underline(upper(it.body))))
        front([ADDITIONAL REFERENCES USED BUT NOT CITED],listed:true)
        set par(leading:single,spacing:gap,first-line-indent:0pt)
        slot("additional-references")
      }
      if has("appendix"){
        next()
        counter(heading).update(0)
        begun.update(false)
        set heading(numbering:(..n)=>if n.pos().len()==1{numbering("A",..n.pos())}else{numbering("A.1",..n.pos())})
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:gap,sticky:true,align(center,underline({
          [APPENDIX #context numbering(it.numbering,..counter(heading).at(it.location()))]
          parbreak()
          upper(it.body)
        })))
        if not sequence(slot("appendix")).any(heading1){start();heading(level:1)[Supplementary material]}
        content(slot("appendix"))
      }
      if not meta.is_blind and has("vita"){
        next()
        v(72pt)
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:gap,sticky:true,align(center,underline(upper(it.body))))
        front([BIOGRAPHICAL SKETCH OF AUTHOR],listed:true)
        slot("vita")
      }
    }
  }
}
