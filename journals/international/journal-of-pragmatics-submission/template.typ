#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover", "manuscript")
  let authors = if named { g("authors",d:()) } else { () }
  let title = g("title")
  let aff(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else {u.at("name",default:"")}).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Arial Unicode MS",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading: set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt)
  show heading: set block(width:100%,above:20pt,below:8.7pt,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:8.7pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a).map(u=>numbering("a",units.position(v=>v==u)+1))
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {super(ids.join(","))}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
    for (i,u) in units.enumerate() {block([#super(numbering("a",i+1)) #u])}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(width:100%,above:8.7pt,[Keywords: #meta.keywords_list.join("; ")])}
  }
  let abstract-block() = {
    section("Abstract","abstract")
    keywords()
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Author contributions","author-contributions")
    section("Funding","funding")
    section("Declaration of competing interests","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Author note","author-note")
  }
  let public() = {
    section("Data availability","data-availability")
    section("Declaration of generative AI use","ai-declaration")
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  let notice(k,t) = if has(s(k)) {
    block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  }
  if mode=="title" {
    set par(spacing:8pt,leading:6pt)
    show heading: set block(above:12pt,below:6pt)
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    if named {private()}
  }
  else if mode=="cover" {front-title(t:[Cover letter]);front-title();if named {authors-block();s("cover-letter")}}
  else if mode=="supplement" {front-title(t:[Supplementary material]);front-title();s("supplement");refs()}
  else if mode=="highlights" {front-title(t:[Highlights]);s("highlights")}
  else if mode=="graphical" {front-title(t:[Graphical abstract]);s("graphical-abstract")}
  else {
    front-title()
    if named {authors-block()}
    if has(g("word_count")) {block([Word count: #g("word_count")])}
    abstract-block()
    s("body")
    if named {private()}
    public()
    appendix()

    if mode=="review-copy" {
      section("Supplementary material","supplement")
      if named {section("Cover letter","cover-letter")}
      section("Highlights","highlights")
      section("Graphical abstract","graphical-abstract")
    } else {
      notice("supplement",[Supplementary material is submitted separately. Select Supplementary material under Export file to export it.])
      notice("cover-letter",[The cover letter is a separate file. Select Cover letter under Export file to export it.])
      notice("highlights",[Highlights are a separate submission file. Select Highlights under Export file to export them.])
      notice("graphical-abstract",[The graphical abstract is a separate submission file. Select Graphical abstract under Export file to export it.])
    }
    refs()
  }
}
