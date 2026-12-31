#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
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
  if part=="title-page" {
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind {
      contact()
      sec("funding",[Funding])
      sec("author-contributions",[CRediT authorship contribution statement])
      sec("competing-interests",[Declaration of competing interest])
    }
  }
  let main-content() = {
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind{contact()}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    let b=s("body")
    let nodes=b.fields().at("children",default:(b,))
    let plain(c) = if c.func()==text {c.text} else if c.has("children"){c.children.map(plain).join("")}else{""}
    let method-index=nodes.position(x=>x.func()==heading and x.fields().at("depth",default:0)==1 and (
      lower(plain(x.body)).contains("method") or lower(plain(x.body)).contains("experimental")
    ))
    let result-index=nodes.position(x=>x.func()==heading and x.fields().at("depth",default:0)==1 and lower(plain(x.body)).starts-with("results"))
    let next-heading=if method-index!=none {
      nodes.enumerate().find(((i,x))=>i>method-index and x.func()==heading and x.fields().at("depth",default:0)==1)
    }else{none}
    let insertion=if next-heading!=none{next-heading.first()}else if method-index!=none{nodes.len()}else{result-index}
    let statistical()=if has(s("statistical-methods")) {
      heading(level:if method-index==none{1}else{2},[Statistical methods])
      s("statistical-methods")
      parbreak()
    }
    if insertion==none {
      b
      statistical()
    } else {
      nodes.slice(0,insertion).join()
      statistical()
      nodes.slice(insertion).join()
    }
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
    bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})
  }
  if part in ("preview","main") { main-content() }
  if part == "main" {
    if has(s("statement-of-significance")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Statement of significance: Not included in this submission — export Document output → Statement of significance.]))
    }
    if has(s("supplementary")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Document output → Supplementary material.]))
    }
    if has(s("figure-legends")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Separate figure captions: Not included in this submission — export Document output → Separate figure captions.]))
    }
    if has(s("graphical-abstract")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Graphical abstract: Not included in this submission — export Document output → Graphical abstract.]))
    }
  }
  if part=="significance" or (part=="preview" and has(s("statement-of-significance"))) {
    if part=="preview" { pagebreak(weak:true) }
    sec("statement-of-significance",[Statement of significance])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")){bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})}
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
