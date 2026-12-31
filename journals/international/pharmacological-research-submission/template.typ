#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) {
      heading(numbering:none,outlined:false,level:1,label)
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      if has(g("present_address")) { block(width:100%,[Present address: #g("present_address")]) }
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
        if g("include_orcid",d:false) and has(x.at("orcid",default:"")) {
          block(width:100%,text(size:11pt,[#x.name: #x.orcid]))
        }
      }
    }
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if g("double_spacing",d:false){15.6pt}else{9pt},spacing:if g("double_spacing",d:false){15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"preview")
  let kind=g("article_type",d:"Original Article")
  if part=="title-page" {
    if has(kind) {block(width:100%,below:8pt,strong(kind))}
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind {
      contact()
    }
  }
  let main-content() = {
    if has(kind) {block(width:100%,below:8pt,strong(kind))}
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind{contact()}
    sec("abstract",[Abstract])
    if has(g("trial_registration")) {block(width:100%,[Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("abbreviations",[Abbreviations])
    s("body")
    parbreak()
    if not meta.is_blind {sec("ethics-statement",[Ethics statement])}
    if has(s("tables")) {sec("tables",[Tables])}
    if has(s("figures")) {sec("figures",[Figures])}
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("appendix")) {
      let ap=s("appendix")
      let pieces=if ap.has("children"){ap.children}else{(ap,)}
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())) {
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1): h=>block(width:100%,above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
    if not meta.is_blind {sec("acknowledgements",[Acknowledgements])}
    bib([References],11pt,4pt)
  }
  if part in ("preview","main") { main-content() }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview" {pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="supplement" or (part=="preview" and (has(s("supplementary")) or has(s("western-blots")))) {
    if part=="preview" {pagebreak(weak:true)}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    {
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      sec("supplementary",[Supplementary material])
      if has(s("western-blots")) {sec("western-blots",[Uncropped western blots])}
      if part=="supplement" and has(s("bibliography")) {bib([References],11pt,4pt)}
    }
  }
  if part=="main" {
    if has(s("supplementary")) or has(s("western-blots")) {
      block(width: 100%, above: 5pt, [Supplementary materials are not included in the main manuscript. Choose Document output → Supplementary material or Uncropped western blots to export them separately.])
    }
    if has(s("highlights")) {block(width: 100%, above: 5pt, [Highlights are separate. Choose Document output → Highlights.])}
    if has(s("graphical-abstract")) {block(width: 100%, above: 5pt, [The graphical abstract is separate. Choose Document output → Graphical abstract.])}
    if has(s("figure-legends")) {block(width: 100%, above: 5pt, [Figure captions are separate. Choose Document output → Separate figure captions.])}
  }
  if part=="western-blots" {
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    sec("western-blots",[Uncropped western blots])
  }
  let caption-record(f) = context {
    let p = oni-parts(f)
    if p == none and f.caption == none { return }
    let number = if f.numbering == none { none } else { numbering(f.numbering, f.counter.at(f.location()).first()) }
    let title = if p == none { f.caption.body } else { p.title }
    let translation = if p == none { none } else { p.translated }
    let note = if p == none { none } else { p.note }
    let notes = if p == none { none } else { p.footnotes }
    pdf.artifact([#metadata((number:number,supplement:f.supplement,title:title,translation:translation,note:note,notes:notes))<separate-caption>])
  }
  if part == "captions" {
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
    {
      show figure:f=>if f.kind==image{caption-record(f)}
      show table:none
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(main-content())
    }
    context {
      let items = query(<separate-caption>).map(m=>m.value)
      if items.len()>0 or has(s("figure-legends")) {
        heading(numbering:none,outlined:false)[Figure captions]
        for item in items {
          block(width:100%,above:6pt,below:6pt,{
            if item.number!=none { [#item.supplement #item.number. ] }
            if item.title!=none { item.title }
            if item.translation!=none { parbreak(); item.translation }
            if item.note!=none { parbreak(); item.note }
            if item.notes!=none { item.notes }
          })
        }
        s("figure-legends")
      }
    }
  } else if part=="preview" and has(s("figure-legends")) {
    pagebreak(weak:true)
    sec("figure-legends",[Figure captions])
  }
}
