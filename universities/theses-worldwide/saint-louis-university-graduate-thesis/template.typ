#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let field(k,d:"")=meta.at(k,default:d)
  let filled(x)=x not in (none,"",[],[ ],())
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let persons=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=persons.join(", ")
  let dt=field("degree_type",d:"doctoral")
  let label=if dt=="doctoral"{[Dissertation]}else if dt=="project"{[Project]}else{[Thesis]}
  let degree=if filled(field("degree")){field("degree")}else if dt=="doctoral"{"Doctor of Philosophy"}else{"Master of Science"}
  let fmt=if field("font")=="arial"{("Arial",)+latin-sans}else{latin-serif}
  let is-abstract=field("document_part")=="abstract"
  let g=15.6pt
  let sg=1.8pt
  let full=("dedication","acknowledgements","abbreviations","introduction","body","conclusion","appendix","notes","bibliography","vita").any(has) or has("abstract")
  let body-present=("introduction","body","conclusion","appendix","notes","bibliography","vita").any(has)
  let next()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let folio-form=state("slu-folio","i")
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display(). Continued]))
  })
  set document(title:meta.title,author:persons)
  set text(font:fmt,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:g,spacing:g,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  if is-abstract{
    set par(first-line-indent:0pt)
    block(width:100%,sticky:true,below:g,align(center,strong[Abstract]))
    if filled(meta.title){block(width:100%,below:g,align(center,meta.title))}
    if has("abstract"){set par(first-line-indent:(amount:36pt,all:true));slot("abstract")}
  }else{
    let pyramid(s)=context{
      set text(weight:"bold")
      let words=upper(s).split(" ").filter(w=>w!="")
      let maxw=468pt
      let current=""
      let limit=maxw
      for w in words{
        let candidate=if current==""{w}else{current+" "+w}
        let width=measure(text(candidate)).width
        if width>limit and current!=""{
          current
          linebreak()
          limit=calc.max(100pt,measure(text(current)).width*.92)
          current=w
        }else{current=candidate}
      }
      current
    }
    {
      set par(first-line-indent:0pt,leading:g,spacing:g)
      align(center,{
        if full or filled(field("year")) or filled(author){
          v(23.7pt)
          if filled(meta.title){pyramid(meta.title);parbreak()}
          v(1fr)
          if filled(author){
            [#author#if filled(field("prior_degrees")){[, #field("prior_degrees")]}]
            parbreak()
          }
          v(1fr)
          {
            set par(leading:sg,spacing:sg)
            [A #label Presented to the Graduate Faculty of]
            parbreak()
            [Saint Louis University in Partial Fulfillment]
            parbreak()
            [of the Requirements for the Degree of]
            parbreak()
            degree
            if filled(field("year")){v(13.8pt);field("year")}
          }
          v(27.3pt)
        }else{if filled(meta.title){pyramid(meta.title)}}
      })
    }
    if full{
      next()
      set page(numbering:"i",footer:context align(center,text(size:10pt,counter(page).display(folio-form.get()))),footer-descent:12pt)
      counter(page).update(1)
      next()
      {
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        align(center,{
          v(1fr)
          if filled(author){
            [© Copyright by]
            parbreak()
            author
            parbreak()
            [ALL RIGHTS RESERVED]
            if filled(field("year")){v(13.8pt);field("year")}
          }
          v(16.6pt)
        })
      }
      next()
      {
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        let chair=if meta.is_blind{""}else{field("chair")}
        let members=if meta.is_blind{()}else{field("committee").split("\n").filter(filled)}
        v(268pt)
        if filled(chair) or members.len()>0{
          pad(left:36pt,{
            block(width:100%,underline[COMMITTEE IN CHARGE OF CANDIDACY:])
            if filled(chair){
              v(13.8pt)
              chair
              linebreak()
              h(36pt)
              underline[Chairperson and Advisor]
            }
            for m in members{v(13.8pt);m;parbreak()}
          })
        }
      }
      next()
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:g,spacing:g)
      show heading:set block(sticky:true,above:g+13.8pt,below:g)
      show heading.where(level:1):set align(center)
      let front(title,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,title)
      if not meta.is_blind and has("dedication"){
        front([DEDICATION],listed:false)
        slot("dedication")
        next()
      }
      if not meta.is_blind and has("acknowledgements"){
        front([ACKNOWLEDGMENTS],listed:false)
        slot("acknowledgements")
        next()
      }
      if has("abstract"){
        block(width:100%,above:8pt,below:8pt,{
          set par(first-line-indent:0pt,leading:sg,spacing:sg)
          [The abstract is not included in this PDF. Select the separate Abstract output to create it.]
        })
      }
      let listings(title,sel)={
        front(title)
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        show outline.entry:it=>block(width:100%,above:g,below:sg,link(it.element.location(),grid(columns:(72pt,1fr,28pt),align:(left+top,left+top,right+bottom),column-gutter:4pt,[#it.prefix():],[#it.body() #box(width:1fr,repeat[.])],it.page())))
        outline(title:none,target:sel,indent:18pt)
        next()
      }
      if body-present{
        front([TABLE OF CONTENTS],listed:false)
        {
          set par(first-line-indent:0pt,leading:sg,spacing:sg)
          show outline.entry:it=>{
            let e=it.element
            let terminal=it.level==1 and e.numbering!=none and e.supplement==[Chapter]
            let is-app=it.level==1 and e.supplement==[Appendix]
            let c=if terminal{upper(it.prefix()+[: ]+it.body())}else if is-app{[Appendix#if e.numbering!=none{[ #it.prefix()]}]}else{it.body()}
            let prefix=if terminal or is-app{[]}else if it.level>1{it.prefix()}else{[]}
            block(width:100%,above:if it.level==1{g}else{sg},below:sg,link(e.location(),it.indented(prefix,[#c #box(width:1fr,repeat[.]) #it.page()])))
          }
          outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
        }
        next()
      }
      context if query(figure.where(kind:table,outlined:true)).len()>0{listings([LIST OF TABLES],figure.where(kind:table,outlined:true))}
      context if query(figure.where(kind:image,outlined:true)).len()>0{listings([LIST OF FIGURES],figure.where(kind:image,outlined:true))}
      if has("abbreviations"){front([LIST OF ABBREVIATIONS]);slot("abbreviations");next()}
      if body-present{
        folio-form.update("1")
        set page(numbering:"1")
        counter(page).update(1)
        next()
        counter(heading).update(0)
        set heading(numbering:(..n)=>if n.pos().len()==1{[CHAPTER #n.pos().first()]}else{numbering("1.1",..n.pos())},supplement:[Section])
        show heading.where(level:1):set heading(supplement:[Chapter])
        show ref:r=>context{
          let e=r.element
          if e!=none and e.func()==heading and e.supplement==[Appendix] and e.numbering==none and e.at("depth",default:e.at("level",default:1))==1{link(e.location(),[Appendix])}
          else{r}
        }
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:g,sticky:true,align(center,{
          if it.numbering!=none{context numbering(it.numbering,..counter(heading).at(it.location()));[: ]}
          upper(it.body)
        }))
        show heading.where(level:2):set align(center)
        show heading.where(level:3):set align(left)
        show heading.where(level:3):set text(style:"italic")
        show heading.where(level:4):set align(left)
        show heading.where(level:4):set text(style:"italic")
        show heading.where(level:5):set align(left)
        show heading.where(level:5):set text(weight:"regular",style:"italic")
        set figure(numbering:"1",gap:6pt)
        set figure.caption(separator:[: ])
        set math.equation(numbering:"(1)")
        set table(align:left+top)
        show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
        show figure.where(kind:table):set figure.caption(position:top)
        show figure.where(kind:image):set figure.caption(position:bottom)
        show figure:set block(above:g,below:g)
        show: oni-figures.with(layout:p=>{
          set par(first-line-indent:0pt,leading:sg,spacing:sg)
          if p.above{
            p.words
            block(width:100%,sticky:true,above:0pt,below:0pt,align(center,p.captions))
            v(4pt)
            p.body
          }else{
            p.body
            v(4pt)
            block(width:100%,above:0pt,below:0pt,align(center,p.captions))
          }
          if p.note!=none{block(width:100%,above:4pt,text(size:10pt,p.note))}
          p.footnotes
        })
        set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
        show footnote.entry:set text(size:10pt)
        show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
        show quote.where(block:true):set block(inset:(left:.5in,right:.5in),above:g,below:g)
        show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
        let started=state("slu-start",false)
        let chapter()=context{
          if started.get(){next()}
          started.update(true)
        }
        let content(c)=for x in seq(c){
          if major(x){chapter()}
          x
        }
        for (k,title) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
          if has(k){
            if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,title)}
            content(slot(k))
          }
        }
        if has("appendix"){
          next()
          counter(heading).update(0)
          started.update(false)
          let count=seq(slot("appendix")).filter(major).len()
          set heading(numbering:if count>1{"A.1"}else{none})
          show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
          show heading.where(level:1):it=>block(width:100%,above:0pt,below:g,sticky:true,align(center,{
            [Appendix#if count>1{[ #context numbering(it.numbering,..counter(heading).at(it.location()))]}]
            parbreak()
            it.body
          }))
          if count==0{heading(level:1)[Supplementary material]}
          content(slot("appendix"))
          next()
        }
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:g,sticky:true,align(center,it.body))
        if has("notes"){next();front([Notes]);set par(leading:sg,spacing:g,first-line-indent:0pt);slot("notes");next()}
        if has("bibliography"){
          next()
          front(field("reference_title",d:"References"))
          let bg=if field("reference_spacing")=="double"{g}else{sg}
          render-bib(slot("bibliography"),size:12pt,leading:bg,entry-spacing:g,hanging-indent:36pt)
          next()
        }
        if not meta.is_blind and has("vita"){
          front(if persons.len()>1{[Vitae Auctorum]}else{[Vita Auctoris]})
          slot("vita")
        }
      }
    }
  }
}
