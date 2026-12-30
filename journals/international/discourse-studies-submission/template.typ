#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]} else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]} else{[Not applicable]}
    }else{[Not applicable]}
  }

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
  let named = not meta.is_blind and mode in ("manuscript","title","review-copy","cover","biography")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    section("Abstract","abstract")
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    if available("writing-assistance"){heading(numbering:none)[Acknowledgments];s("acknowledgements");parbreak();s("writing-assistance");parbreak()}else{section("Acknowledgments","acknowledgements")}
    section("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      let value=if available(k){s(k)} else{decl-empty(k)}
      if value not in (none,[],[ ],""){heading(level:2,numbering:none,label);value;parbreak()}
    }
    section("AI use statement","ai-declaration")
  }
  let anonymous-declarations()={
    let items=(("anonymous-ethics",[Ethical considerations]),("anonymous-consent",[Consent to participate]),("anonymous-consent-publication",[Consent for publication]),("anonymous-data-availability",[Data availability]),("anonymous-ai-declaration",[AI use declaration]))
    if items.any(x=>has(s(x.first()))) {
      heading(level:1,numbering:none)[Statements and Declarations]
      for (key,label) in items {
        if has(s(key)){heading(level:2,numbering:none,label);s(key);parbreak()}
      }
    }
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {if available("appendix"){pagebreak(weak:true);flow(s("appendix"),levels:())}}

  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter");section("Writing assistance","writing-assistance")}}

  else {
    first-title()
    if named{ident()}
    abstract()
      flow(s("body"),levels:())

    if named{private()}else{anonymous-declarations()}
    refs()
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement");if named{section("Cover letter","cover-letter");section("Writing assistance","writing-assistance")}} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
    }

  }
}
