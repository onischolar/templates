#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","data-sheet")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"a4",margin:3cm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=if g("line_spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:2*lead,below:lead,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let placement-marker(it) = context {
    let n=counter(figure.where(kind:it.kind)).at(it.location()).first()
    block(width:100%,above:12pt,below:12pt,align(center,[Insert #it.supplement #numbering(it.numbering,n) here]))
  }
  let manuscript-body(material) = {
    show ref: r => context {
      let f=r.element
      if mode=="manuscript" and f!=none and f.func()==figure and f.kind in (image,table) {
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        [#f.supplement #numbering(f.numbering,n)]
      } else {r}
    }
    if mode=="manuscript" {
      show figure.where(kind:image): set figure(alt:"Figure placement; artwork supplied separately.")
      show figure.where(kind:image): placement-marker
      show figure.where(kind:table): set figure(alt:"Table placement; data supplied separately.")
      show figure.where(kind:table): placement-marker
      material
    } else {material}
  }
  let appendix() = {if available("appendix"){pagebreak(weak:true);manuscript-body(s("appendix"))}}

  if mode=="title" {first-title();if named{ident();private(); }}
  else if mode=="supplement" {suppl()}
  else if mode=="abstract" {first-title();abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else if mode=="figures" {first-title(t:[Figures]);s("figures")}
  else if mode=="tables" {first-title(t:[Tables]);s("tables")}
  else {
    first-title()
    if named{ident()}
    abstract()
    manuscript-body(s("body"))
    if named{private()}
    refs()
    appendix()
    if mode=="review-copy"{section("Additional figure files","figures");section("Additional table files","tables")}
    if mode=="review-copy"{section("Supplementary material","supplement")}
  }
}
