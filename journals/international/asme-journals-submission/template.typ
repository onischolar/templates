#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],(),[ ])
  let part=meta.at("document_part",default:"main")
  let wiley = get("submission_profile")=="wiley"
  let authors=if meta.is_blind{()}else{meta.authors}
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("corresponding",default:false))}
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let journal=get("journal_name")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(x:90pt,y:72pt),header-ascent:21pt,footer-descent:22pt,numbering:none,
    header:if journal!=""{align(center,text(journal,font:("Calibri",)+latin-sans,size:12pt))}else{none},
    footer:context align(center,text(font:("Calibri",)+latin-sans,size:12pt,str(counter(page).get().first()))))
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:36pt,leading:14.5pt,spacing:14.5pt,justify:false)
  set par.line(numbering:if meta.at("line_numbers",default:false){n=>text(font:latin-serif,size:7pt,str(n))}else{none},number-align:right,
    number-margin:left,number-clearance:9pt,numbering-scope:"document")
  set heading(numbering:none)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading:set text(font:("Calibri",)+latin-sans,size:12pt,weight:"regular")
  show heading.where(level:1):e=>block(width:100%,sticky:true,upper(e.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set par.line(numbering:none)
  set table(stroke:.35pt,inset:3pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:e=>context{
    if not wiley or not query(<amr-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let symbol-notes(body)=context{
    let start=here()
    counter("amr-table-note").update(0)
    {
      show footnote:f=>{
        counter("amr-table-note").step()
        context{
          let i=counter("amr-table-note").get().first()-1
          let marks=("†","‡","§","¶")
          let mark=marks.at(calc.rem(i,4))* (calc.quo(i,4)+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<amr-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<amr-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,text(size:9pt)[#super(m.value.mark) #m.value.body])
    }
  }
  show: if wiley{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    symbol-notes(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}else{body=>body}
  let section(k, title, legacy: none) = if has(s(k)) or has(legacy) {
    heading(numbering: none, title)
    if has(legacy) { legacy; parbreak() }
    if has(s(k)) and s(k) != legacy { s(k) }
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")) {
      render-bib(s("bibliography"),size:12pt,leading:14.5pt,entry-spacing:14.5pt)
    } else {s("bib_manual")}
  }
  let supporting() = {
    if has(get("supplemental")) { get("supplemental"); parbreak() }
    if has(s("supporting-information")) { s("supporting-information"); parbreak() }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
  }
  let has-support = has(get("supplemental")) or has(s("supporting-information")) or has(s("supplementary"))
  let appendix() = if has(s("appendix")) { context {
    let saved = (counter(heading), counter(figure.where(kind: table)), counter(figure.where(kind: image)), counter(math.equation)).map(c => (c,c.get()))
    let ap = s("appendix")
    let parts = ap.fields().at("children", default: (ap,))
    let starts = range(parts.len()).filter(i => parts.at(i).func() == heading and parts.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let start = if i == 0 {0} else {starts.at(i)}
      let stop = starts.at(i + 1, default: parts.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 {letter} else {letter + "." + n.pos().slice(1).map(str).join(".")})
        show heading.where(level: 1): h => block(width: 100%, above: 12pt, below: 12pt, sticky: true, upper([Appendix #letter.#if h.body != [Appendix] { [ #h.body] }]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 {heading(level: 1)[Appendix]}
        parts.slice(start, stop).join()
      }
    }
    for (c,n) in saved { c.update(n) }
  } }
  if part=="graphical-abstract"{section("graphical-abstract",[Graphical Abstract]);return}
  if part=="supplement"{
    if wiley{appendix()}
    heading[Supporting Material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    supporting()
    refs()
    return
  }
  block(width:100%,below:20pt,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    align(center,text(meta.title,size:24pt))
  })
  for a in authors{
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      let same=primary!=none and a.name==primary.name
      [#a.name#if same{super("*")}]
      let aff=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
      if aff not in ("",none){linebreak();aff}
      let addr=a.at("address",default:"")
      if addr!=""{linebreak();addr}
      let email=a.at("email",default:"")
      if email!=""{linebreak();link("mailto:"+email,email)}
      let orcid=a.at("orcid",default:"")
      if wiley and has(orcid) and orcid!=get("submitting_orcid"){linebreak();[ORCID: #orcid]}
      let member=a.at("membership",default:"")
      if member!=""{linebreak();member}
    })
  }
  if primary!=none{
    block(width:100%,above:8pt,below:12pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      text([#text("*") #primary.name, Corresponding author],size:10pt)
    })
  }

  if not meta.is_blind {
    if wiley and has(get("submitting_orcid")){block[Submitting author ORCID: #get("submitting_orcid")]}
    section("acknowledgements",[Acknowledgments])
    if wiley and not has(s("funding")) and not has(get("funding")){heading[Funding];if get("no_funding")==true{[The authors received no specific funding for this work.]}}else{section("funding",[Funding],legacy:get("funding"))}
    if wiley and not has(s("competing-interests")) and not has(get("disclosures")){heading[Conflict of Interest];if get("no_conflicts")==true{[The authors declare no conflicts of interest.]}}else{section("competing-interests",[Conflict of Interest],legacy:get("disclosures"))}
    if wiley and not has(s("data-availability")) and not has(get("data_availability")){heading[Data Availability Statement]}else{section("data-availability",[Data Availability Statement],legacy:get("data_availability"))}
    section("permission-to-reproduce",[Permission to reproduce material])
    section("author-contributions",[Author Contributions])
  }else{
    if has(get("anonymous_disclosures")){heading[Conflict of Interest];get("anonymous_disclosures");parbreak()}
    if has(get("anonymous_data_availability")){heading[Data Availability Statement];get("anonymous_data_availability");parbreak()}
    section("permission-to-reproduce-blind",[Permission to reproduce material])
  }
  if wiley and has(meta.title) and (has(s("abstract")) or has(s("body"))){pagebreak(weak:true)}
  if has(s("abstract")){
    heading[Abstract]
    block(width:100%,{set text(size:10pt);set par(first-line-indent:0pt,leading:12.8pt,spacing:12.8pt);s("abstract")})
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  section("nomenclature",[Nomenclature],legacy:get("nomenclature"))
  s("body")
  if not meta.is_blind{section("ethics-statement",[Ethics])}
  section("ai-declaration",[Declaration of AI Use])
  refs()
  section("tables",[Tables])
  section("figures",[Figures])
  section("figure-legends",[Figure Captions])
  if not wiley or part=="preview"{appendix()}else if has(s("appendix")){block[Appendices are supplied as separate supporting material.]}
  if meta.at("caption_list",default:false){context{
    for (kind,title) in ((image,[Figure Captions List]),(table,[Table Caption List])){
      let items=query(figure.where(kind:kind)).filter(f=>f.caption!=none and f.numbering!=none)
      if items.len()>0{
        block(width:100%,above:18pt,below:12pt,sticky:true,align(center,title))
        for f in items{
          let n=counter(figure.where(kind:kind)).at(f.location()).first()
          block(width:100%,above:5pt,[#link(f.location(),[#f.supplement #numbering(f.numbering,n).]) #f.caption.body])
        }
      }
    }
  }}
  if part=="preview"{section("graphical-abstract",[Graphical Abstract])}else if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
  if part=="main" and has-support{
    block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic")[Supporting material: Supplied separately.])
  }
  if part=="preview" and has-support{
    pagebreak(weak:true)
    heading[Supporting Material]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    supporting()
  }
}
