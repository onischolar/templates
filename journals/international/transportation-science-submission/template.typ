#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom,header:context {
    if counter(page).get().first()>1 and has(g("short_title")){align(right,text(size:9pt,g("short_title")))}
  })
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:false),leading:8.4pt,spacing:8.4pt,justify:false)
  set heading(numbering:"1.1.")
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:8.4pt,sticky:true)
  show heading: set text(font:latin-sans,size:13pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure: set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry: it => []
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:8.4pt,sticky:true,align(left,text(font:latin-sans,size:20pt,weight:"bold",t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if meta.keywords_list.len()>0 { block([#strong[Key words:] #meta.keywords_list.join("; ")]) }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if mode in ("title","cover") and has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:8.4pt,entry-spacing:8.4pt)
      } else if available("bib_manual"){s("bib_manual")}
    }
  }

  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    if (available("ethics") or available("consent-participate") or available("consent-publication") or available("conflicts") or available("conflicts-blind") or available("funding") or available("data-availability")) {
      heading(numbering:none)[Statements and Declarations]
    }
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest",if available("conflicts"){"conflicts"}else{"conflicts-blind"})
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Electronic companion])
    first-title()
    s("supplement")
  }

  let appendix() = {
    if not available("appendix") {return}
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }

  if mode=="title" {first-title(); if named {ident();private()}}
  else if mode=="supplement" {suppl();if available("supplement"){refs()}}
  else if mode=="cover" {
    first-title(t:[Cover letter])
    first-title()
    if named {
      ident()
      if available("cover-letter") {s("cover-letter");parbreak()}
      section("Contribution to research","contribution-literature")
      section("Contribution to practice, policy or society","contribution-practice")
      section("Funding","funding")
      section("Competing interests","conflicts")
    }
  }
  else {
    block(width:100%,below:12pt,[#text(font:latin-sans,size:10pt,weight:"bold")[Submitted to Transportation Science] #h(1fr) #text(size:10pt,g("manuscript_no"))])
    first-title()
    if named{ident()}
    abstract()
    s("body")
    appendix()
    if named{private()}else{section("Declaration of competing interests","conflicts-blind")}
    refs()
    if mode=="manuscript" and not meta.is_blind and (available("cover-letter") or available("contribution-literature") or available("contribution-practice")) {block(text(style:"italic",export-notice("Cover letter and contribution statements are supplied separately.","投稿信及贡献说明另行提交。","投稿信及貢獻說明另行提交。")))}
    if mode=="review-copy" {section("Electronic companion","supplement");section("Cover letter","cover-letter");section("Contribution to research","contribution-literature");section("Contribution to practice, policy or society","contribution-practice")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Electronic companion is supplied separately.", "电子补充材料另行提交。", "電子補充材料另行提交。")))
    }
    }
  }
}
