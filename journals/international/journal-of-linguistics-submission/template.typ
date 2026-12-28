#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  show regex("[\u{0250}-\u{02AF}\u{1D00}-\u{1D7F}]"): set text(font:("Doulos SIL",)+latin-serif)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:"1.1.")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show heading: set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:15.6pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a).map(u=>str(units.position(v=>v==u)+1))
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {super(ids.join(","))}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
    for (i,u) in units.enumerate() {block([#super(str(i+1)) #u])}
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(width:100%,above:15.6pt,[Keywords: #meta.keywords_list.sorted(key: lower).join(", ")])}
  }
  let abstract-block() = {
    keywords()
    section("Abstract","abstract")
  }
  let private() = {
    section("Acknowledgements","acknowledgements")
    section("Author note","author-note")
    section("Funding","funding")
    section("Competing interests","conflicts")
  }
  let public() = {

  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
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
    let appendix-number(n)=[#numbering("A",counter(heading).get().first())#n]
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
    front-title()
    if named {authors-block();private()}
    abstract-block()

  }
  else if mode=="cover" {front-title(t:[Cover letter]);front-title();if named {authors-block();s("cover-letter")}}
  else if mode=="supplement" {front-title(t:[Supplementary material]);front-title();s("supplement");refs()}

  else {
    front-title()
    if named {authors-block()}

    abstract-block()
    s("body")
    if named {private()}
    public()
    appendix()
    refs()
    section("Endnotes","endnotes")
    if mode=="review-copy" {
      section("Supplementary material","supplement")
      if named {section("Cover letter","cover-letter")}

    } else {
      notice("supplement",[Supplementary material is submitted separately. Select Supplementary material under Export file to export it.])
      notice("cover-letter",[The cover letter is a separate file. Select Cover letter under Export file to export it.])

    }
  }
}
