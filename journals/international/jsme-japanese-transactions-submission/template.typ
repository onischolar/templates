#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("conflicts", "conflicts-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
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
  let enname(x) = x.at("name_en", default: "")
  let en-authors = a.filter(x => has(enname(x)))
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
      for x in a {
        if has(x.at("email", default:"")) {
          block(width:100%,x.email)
        }
      }
    }
  }

  set page(paper:"a4",margin:(top:25mm,bottom:25mm,x:20mm),numbering:none)
  set text(font:zh-serif,size:10pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-strong,weight:"bold",size:10pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:3pt)
  show heading: set block(sticky:true,above:10pt,below:5pt)

  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:15pt,below:10pt)
  show heading.where(level:2):set block(above:8pt,below:4pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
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

  {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  if has(meta.title) {block(width:100%,align(center,text(font:zh-strong,size:14pt,weight:"bold",meta.title)))}
  if a.len()>0 {
    block(width:100%,above:12pt,below:12pt,align(right,text(size:12pt,a.map(x=>[#x.name#if has(marks(x)){super("*"+marks(x))}]).join([，]))))
  }
  if has(g("title_en")) {block(width:100%,above:10pt,below:10pt,align(center,text(size:12pt,weight:"bold",g("title_en"))))}
  if en-authors.len()>0 {
    block(width:100%,above:6pt,below:6pt,align(center,text(size:12pt,en-authors.map(x=>[#enname(x)#if has(marks(x)){super("*"+marks(x))}]).join(", "))))
  }
  // Affiliation information must stay visible even when no English author name has been entered.
  if orgs.len()>0 {
    for (i,u) in orgs.enumerate() {block(width:100%,align(center,text(size:8pt,[#super("*"+str(i+1)) #enunit(u)])))}
  }
  if not meta.is_blind and (has(g("correspondence")) or has(s("contact-details"))) {
    block(width:100%,align(left,text(size:9pt,contact())))
  }
  let dates = (("Received",g("received")),("Revised",g("revised")),("Accepted",g("accepted"))).filter(x=>has(x.at(1)))
  if dates.len()>0 {block(width:100%,above:10pt,below:10pt,align(center,strong(dates.map(x=>x.at(0)+": "+x.at(1)).join("; "))))}
  if has(s("abstract-en")) {
    block(above:14pt,below:8pt,{
      strong[Abstract]
      parbreak()
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
    })
  }
  if has(s("abstract")) {
    block(above:14pt,below:8pt,{
      strong[概要]
      parbreak()
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0 {
    let label = if has(s("abstract-en")) {[Keywords:]} else {[キーワード：]}
    block(above:5pt,below:10pt,[#emph(strong(label)) #meta.keywords_list.join(", ")])
  }

  }
  s("body")
  sec("acknowledgements",[謝辞])
  sec("conflicts",[利益相反])
  bib(if has(s("reference-translations")) {[文献]} else {[References]},10pt,3pt)
  sec("reference-translations",[References])
  if has(s("appendix")) {s("appendix")}
}
