#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,fallback:"")={
    let x=meta.at(k,default:fallback)
    if x in (none,""){fallback}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let work=get("work_type",fallback:"dissertation")
  let kind=if work=="thesis"{"Thesis"}else if work=="record"{"Record of Study"}else{"Dissertation"}
  let degree=get("degree",fallback:if work=="thesis"{"Master of Science"}else if work=="record"{"Doctor of Education"}else{"Doctor of Philosophy"})
  let major=get("major")
  let year=get("year")
  let month=get("month",fallback:"May")
  let chair=if named{get("chair")}else{""}
  let cochair=if named{get("cochair")}else{""}
  let committee=if named{get("committee").split("\n").map(str.trim).filter(has)}else{()}
  let head=if named{get("department_head")}else{""}
  let db=15.6pt
  let sg=1.8pt
  let next()=pagebreak(weak:true)
  let has-bib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=present("body") or present("introduction") or present("abstract") or present("appendix") or has-bib
  let tight(c)={
    set par(leading:sg,spacing:sg,first-line-indent:0pt,justify:false)
    c
  }
  let centerline(c,gap:0pt)=block(width:100%,above:0pt,below:gap,sticky:true,align(center,tight(c)))
  let appendix-mode=state("tamu-appendix",false)
  let object-number(n)={
    let c=calc.max(1,counter(heading).get().first())
    if appendix-mode.get(){[#numbering("A",c).#n]}else{[#c.#n]}
  }
  let plain-text(c)={
    if c.func()==text {c.text}
    else if c.has("children"){c.children.map(plain-text).join()}
    else if c.has("body"){plain-text(c.body)}
    else{""}
  }
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  let font-set=if get("font",fallback:"arial")=="garamond"{("EB Garamond",)+latin-serif}else{("Arial",)+latin-sans}
  set text(font:font-set,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US",fill:black)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:false),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)

  // Recreated from the publicly indexed official May 2026 Word example page 1.
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    let slack=calc.max(12pt, 32pt-calc.max(0,committee.len()-3)*4pt)
    centerline(upper(meta.title),gap:42pt)
    centerline([A #kind],gap:14pt)
    centerline([by],gap:14pt)
    if has(author){centerline(upper(author),gap:slack+10pt)}
    centerline([Submitted to the Graduate and Professional School of\ Texas A&M University\ in partial fulfillment of the requirements for the degree of],gap:28pt)
    centerline(upper(degree),gap:slack+8pt)
    let cells=()
    if has(chair){cells+=( [Chair of Committee,], [#chair] )}
    if has(cochair){cells+=( [Co-Chair,], [#cochair] )}
    for (i,n) in committee.enumerate(){cells+=(if i==0{[Committee Members,]}else{[]},[ #n ])}
    if has(head){cells+=([Head of Department,],[#head])}
    if cells.len()>0{
      block(width:100%,below:slack,{
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        grid(columns:(if has(cochair){145pt}else{122pt},1fr),gutter:2pt,align:left+top,..cells)
      })
    }
    if has(year){centerline([#month #year],gap:slack+7pt)}
    if has(major){centerline([Major Subject: #major],gap:slack+7pt)}
    if has(author){centerline([Copyright #year #author])}
  })
  let section(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading:it=>block(width:100%,above:db,below:db,sticky:true,{
    set text(size:12pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:db,spacing:db)
    align(center,if it.level==1{upper(it)}else{it})
  })
  let prelim(k,t)=if present(k){section(t);src(k);next()}
  let outline-entries(c)={
    set text(size:12pt,weight:"regular")
    set par(leading:sg,spacing:sg,first-line-indent:0pt)
    show outline.entry:e=>{
      let title=if e.level==1{upper(e.body())}else{e.body()}
      let gap=if e.level==1{12pt}else{0pt}
      block(width:100%,above:gap,below:gap,link(e.element.location(),grid(columns:(1fr,auto),gutter:4pt,align:(left+top,right+bottom),block(inset:(left:(e.level - 1)*18pt),[#e.prefix() #title #box(width:1fr,repeat[.])]),e.page())))
    }
    c
  }
  let list-page(t,selector)=context{
    if query(selector).len()>0{
      section(t)
      tight(align(right,[Page]))
      set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show outline.entry:e=>{
        let words=plain-text(e.body())
        let first=words.split(regex("[.!?;:,]")).first(default:words)
        let desc=if first==""{e.body()}else{first}
        block(width:100%,above:12pt,below:12pt,link(e.element.location(),grid(columns:(1fr,auto),gutter:4pt,align:(left+top,right+bottom),[#e.prefix(). #desc #box(width:1fr,repeat[.])],e.page())))
      }
      outline(title:none,target:selector)
      next()
    }
  }

  if substantial{
    set page(numbering:"i",footer:auto,number-align:bottom+center,footer-descent:4pt)
    counter(page).update(2)
    prelim("abstract",[ABSTRACT])
    if named{
      prelim("dedication",[DEDICATION])
      prelim("acknowledgements",[ACKNOWLEDGMENTS])
      section([CONTRIBUTORS AND FUNDING SOURCES])
      align(center,strong([Contributors]))
      if present("contributors"){src("contributors")}else if has(get("contributors_note")){get("contributors_note")}
      v(db)
      align(center,strong([Funding Sources]))
      if present("funding"){src("funding")}else if has(get("funding_note")){get("funding_note")}
      next()
    }
    prelim("nomenclature",[NOMENCLATURE])
    context if query(heading.where(outlined:true)).len()>0{
      section([TABLE OF CONTENTS])
      tight(align(right,[Page]))
      outline-entries(outline(title:none,target:heading.where(outlined:true),depth:6,indent:18pt))
      next()
    }
    list-page([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))
    if present("body") or present("introduction") or present("appendix") or has-bib{
      set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:4pt)
      counter(page).update(1)
      show footnote.entry:it=>tight(it)
      show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
      set table(align:left+top)
      show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      set figure(gap:7pt)
      show figure.where(kind:table):set figure(numbering:object-number)
      show figure.where(kind:image):set figure(numbering:object-number)
      set math.equation(numbering:n=>[(#object-number(n))],supplement:[Eq.])
      set figure.caption(separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,tight(it)))
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
      let reset-counts()={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      let flow(c,app:false)={
        let appendix-index=0
        if app and not seq(c).any(major){
          appendix-index=1
          counter(heading).update(1)
          heading(level:1,numbering:none,supplement:[Appendix],[APPENDIX A])
        }
        for it in seq(c){
          if major(it){
            next()
            reset-counts()
            if app{
              appendix-index+=1
              counter(heading).update(appendix-index)
              let h=heading(level:1,numbering:none,supplement:[Appendix],[APPENDIX #numbering("A",appendix-index)])
              let tag=it.at("label",default:none)
              if tag==none{h}else{[#h#tag]}
              // The official appendices have only their auto-lettered heading; retain authored title as ordinary content.
              let raw=plain-text(it.body)
              if has(raw) and not (lower(raw)=="appendix" or lower(raw).match(regex("^appendix [a-z]$"))!=none){it.body}
            }else{it}
          }else{it}
        }
      }
      counter(heading).update(0)
      set heading(numbering:"1.1.",supplement:[Chapter])
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[INTRODUCTION]}
        flow(src("introduction"))
        next()
      }
      if present("body"){flow(src("body"))}
      if has-bib{
        next()
        section([REFERENCES])
        render-bib(src("bibliography"),size:12pt,leading:sg,entry-spacing:db,hanging-indent:36pt)
      }
      if present("appendix"){
        next()
        appendix-mode.update(true)
        counter(heading).update(0)
        show figure.where(kind:table):set figure(outlined:false,supplement:[Appendix Table])
        show figure.where(kind:image):set figure(outlined:false,supplement:[Appendix Figure])
        set heading(numbering:"A.1.",supplement:[Appendix])
        flow(src("appendix"),app:true)
      }
    }
  }
}
