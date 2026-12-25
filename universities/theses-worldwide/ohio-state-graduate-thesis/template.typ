#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left, continued:(page,last)=>if page>0 {
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display(): Continued]))
  })
  let get(k,fallback:"") = {
    let x=meta.at(k,default:fallback)
    if x in (none,"") { fallback } else { x }
  }
  let src(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let present(k)=has(src(k))
  let names=if meta.is_blind { () } else { meta.authors.map(a=>a.name) }
  let author=names.join(", ")
  let prior=if meta.is_blind { "" } else { get("prior_degrees") }
  let work=get("degree_type",fallback:"doctoral")
  let type-name=if work=="masters"{"Thesis"}else if work=="dma"{"DMA Document"}else{"Dissertation"}
  let degree=get("degree",fallback:if work=="masters"{"Master of Science"}else if work=="dma"{"Doctor of Musical Arts"}else{"Doctor of Philosophy"})
  let program=get("program")
  let year=get("year")
  let advisor=if meta.is_blind{""}else{get("advisor")}
  let committee=if meta.is_blind{()}else{get("committee").split("\n").map(str.trim).filter(has)}
  let timeline=if meta.is_blind{()}else{get("vita_timeline").split("\n").map(str.trim).filter(has)}
  let db=if get("spacing",fallback:"double")=="onehalf"{6pt}else{12pt}
  let single=1.8pt
  let line-height=12pt+db
  let next()=pagebreak(weak:true)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let centerline(c,gap:0pt)=block(width:100%,above:0pt,below:gap,sticky:true,{
    set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
    align(center,c)
  })
  let has-bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=present("abstract") or present("introduction") or present("body") or present("appendix") or has-bib
  let margins=(left:1in,right:1in,top:1in,bottom:1.3in)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  if not meta.is_blind and present("frontispiece"){
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      show figure:set figure(outlined:false,numbering:none)
      v(1fr)
      align(center,src("frontispiece"))
      v(1fr)
    })
  }
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    v(60pt)
    centerline(meta.title,gap:line-height)
    centerline(strong(type-name),gap:line-height)
    centerline([Presented in Partial Fulfillment of the Requirements for the Degree #degree in the Graduate School of The Ohio State University],gap:line-height)
    centerline([By],gap:db)
    if has(author) {centerline(strong([#author#if has(prior){[, #prior]}]),gap:db)}
    if has(program){centerline([Graduate Program in #program],gap:db)}
    centerline([The Ohio State University],gap:db)
    if has(year){centerline(year,gap:line-height)}
    if has(advisor) or committee.len()>0 {
      centerline(strong([#type-name Committee]),gap:db)
      if has(advisor){centerline([#advisor, Advisor],gap:db)}
      for n in committee{centerline(n,gap:db)}
    }
  })
  if substantial or has(author){
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      if has(author){
        v(1fr)
        centerline([Copyright by #author#if has(year){[ #year]}])
        v(1fr)
      }
    })
  }
  let section(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading:it=>block(width:100%,above:db,below:db,sticky:true,{
    set text(size:12pt,weight:if it.level==1{"regular"}else{"bold"})
    set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let top-title(t,listed:true)={
    v(72pt)
    section(t,listed:listed)
    v(line-height)
  }
  let prelim(k,t)=if present(k){top-title(t);src(k);next()}
  let list-page(t,selector)=context{
    if query(selector).len()>0{
      top-title(t)
      compact(outline(title:none,target:selector))
      next()
    }
  }
  if substantial{
    set page(numbering:"i",footer:auto,number-align:bottom+center,footer-descent:4pt)
    counter(page).update(if get("abstract_folio",fallback:"ii")=="i"{1}else{2})
    prelim("abstract",[Abstract])
    if not meta.is_blind{
      if present("dedication"){top-title([Dedication]);centerline(src("dedication"));next()}
      prelim("acknowledgements",[Acknowledgments])
      if present("biography") or present("vita-publications") or has(program) or timeline.len()>0{
        top-title([Vita])
        if present("biography"){src("biography")}
        for record in timeline{
          let fields=record.split("|").map(str.trim)
          block(width:100%,{
            set par(first-line-indent:0pt,justify:false)
            if fields.len()==2{
              grid(columns:(1fr,auto),gutter:0.4em,align:(left + bottom, right + bottom),[#fields.first() #box(width:1fr,repeat[.])],box(fields.last()))
            }else{record}
          })
        }
        if present("vita-publications"){
          v(db)
          centerline([Publications],gap:db)
          src("vita-publications")
        }
        if has(program){
          v(db)
          centerline([Fields of Study],gap:line-height)
          align(left,compact([Major Field: #program]))
          if has(get("specialization")){align(left,compact(get("specialization")))}
        }
        next()
      }
    }
    context if query(heading.where(outlined:true)).len()>0{
      top-title([Table of Contents],listed:false)
      compact(outline(title:none,target:heading.where(outlined:true),depth:4,indent:18pt))
      next()
    }
    list-page([List of Tables],figure.where(kind:table,outlined:true))
    list-page([List of Figures],figure.where(kind:image,outlined:true))
    prelim("illustrations",[List of Illustrations])
    if present("body") or present("introduction") or present("appendix") or has-bib {
      set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:4pt)
      counter(page).update(1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry: it=>compact(it)
      set figure(gap:7pt)
      show figure:set block(above:36pt,below:36pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,compact(it))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major(it)=it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1))
      let flow(c)={
        for it in seq(c){
          if major(it){next();v(72pt)}
          it
        }
      }
      if present("introduction"){
        set heading(numbering:none)
        v(72pt)
        if not seq(src("introduction")).any(major){section([Introduction])}
        src("introduction")
        next()
      }
      if present("body"){
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1{[Chapter #ns.first():]}else{numbering("1.1",..ns)}
        },supplement:[Chapter])
        flow(src("body"))
      }
      if has-bib{
        next()
        top-title([References])
        render-bib(src("bibliography"),size:12pt,leading:single,entry-spacing:db,hanging-indent:36pt)
      }
      if present("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1{[Appendix #numbering("A",ns.first()):]}else{numbering("A.1",..ns)}
        },supplement:[Appendix])
        flow(src("appendix"))
      }
    }
  }
}
