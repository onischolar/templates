#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let value(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let slot(k)=slots.at(k,default:[])
  let useful(x)=x not in ("",none,[],[ ])
  let filled(k)=useful(slot(k))
  let named=not meta.is_blind
  let people=if named{meta.authors.map(x=>x.name)}else{()}
  let name=people.join(", ")
  let phd=value("degree_type",default:"doctoral")=="doctoral"
  let degree=value("degree",default:if phd{"Doctor of Philosophy"}else{"Master of Science"})
  let year=value("year")
  let program=value("program")
  let chair=if named{value("chair")}else{""}
  let dept=if named{value("chair_department")}else{""}
  let members=if named{value("committee").split("\n").map(str.trim).filter(useful).filter(x=>x!=chair)}else{()}
  let bib=filled("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","dedication","acknowledgements","preface","abbreviations","introduction","body","appendix","biography").any(filled) or bib
  let next()=pagebreak(weak:true)
  let db=15.6pt
  let single=1.8pt
  let baseline=27.6pt
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:people,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  let cover-page()=page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:16.7pt,spacing:16.7pt,first-line-indent:0pt,justify:false)
      v(27.6pt)
      block(width:100%,meta.title)
      v(1fr)
      if useful(name){name;v(1fr)}
      if phd{[A dissertation]}else{[A thesis]}
      linebreak()
      [submitted in partial fulfillment of the]
      linebreak()
      [requirements for the degree of]
      v(1fr)
      degree
      v(1fr)
      [University of Washington]
      if useful(year){linebreak();year}
      if useful(chair) or members.len()>0{
        v(1fr)
        if phd{[Reading Committee:]}else{[Committee:]}
        if useful(chair){
          linebreak()
          if phd{[#chair, Chair]}else{chair}
        }
        for m in members{linebreak();m}
      }
      if useful(program){
        v(1fr)
        [Program Authorized to Offer Degree:]
        linebreak()
        program
      }
      v(34.4pt)
    })
  })
  let copyright-page()=page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:10.9pt,spacing:10.9pt,first-line-indent:0pt,justify:false)
      [©Copyright #year]
      if useful(name){linebreak();name}
    })
  })
  if substantial{
    if value("cover_order",default:"title-first")=="copyright-first"{copyright-page();cover-page()}else{cover-page();copyright-page()}
    page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
      align(center,{
        set par(leading:10.9pt,spacing:10.9pt,first-line-indent:0pt,justify:false)
        [University of Washington]
        v(22.9pt)
        strong([Abstract])
        v(22.9pt)
        meta.title
        if useful(name){v(22.9pt);name}
        if useful(chair) or useful(dept){
          v(22.9pt)
          [Chair of the Supervisory Committee:]
          if useful(chair){linebreak();chair}
          if useful(dept){linebreak();dept}
        }
      })
      v(db)
      slot("abstract")
    })
  }else{cover-page()}
  let section(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  show heading:it=>block(width:100%,above:if it.level==1{db}else{db+12pt},below:db,sticky:true,{
    set text(weight:"bold")
    set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let front(k,t)=if filled(k){section(t);slot(k);next()}
  let list-page(t,sel)=context if query(sel).len()>0{
    section(t)
    outline(title:none,target:sel)
    next()
  }
  if ("dedication","acknowledgements","preface","abbreviations","introduction","body","appendix","biography").any(filled) or bib{
    set page(numbering:"i",footer:auto,header:none,number-align:bottom+center,footer-descent:5pt,margin:(left:1in,right:1in,top:1in,bottom:1.14in))
    counter(page).update(4)
    next()
    if named{
      front("dedication",[Dedication])
      front("acknowledgements",[Acknowledgments])
    }
    front("preface",[Preface])
    section([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),depth:5,indent:15pt)
    next()
    list-page([List of Tables],figure.where(kind:table,outlined:true))
    list-page([List of Figures],figure.where(kind:image,outlined:true))
    front("abbreviations",[List of Abbreviations])
    if filled("introduction") or filled("body") or filled("appendix") or bib or filled("biography"){
      set page(numbering:"1")
      counter(page).update(1)
      next()
      set par(spacing:db+12pt)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):it=>compact(it)
      show footnote.entry:it=>compact(it)
      set figure(gap:7pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(it)))
      let flow(c)={
        for x in seq(c){
          if major(x){next()}
          x
        }
      }
      if filled("introduction"){
        set heading(numbering:none)
        if not seq(slot("introduction")).any(major){section([Introduction])}
        slot("introduction")
        next()
      }
      if filled("body"){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        flow(slot("body"))
      }
      if filled("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
        if not seq(slot("appendix")).any(major){heading(level:1)[Supplementary Material]}
        flow(slot("appendix"))
      }
      if bib{
        next()
        section([Bibliography])
        render-bib(slot("bibliography"),size:12pt,leading:single,entry-spacing:db,hanging-indent:36pt)
      }
      if named and filled("biography"){next();section([Vita]);slot("biography")}
    }
  }
}
