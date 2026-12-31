#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "biography", "manuscript",)
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:false) {"1"} else {none})
  set heading(numbering:"1.1",supplement:[Section])
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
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
    section("Group authorship","group-authorship")
    section("Present address","present-address")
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
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {
    if available("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set figure(numbering:n => [#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level:1): it => {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);it}
      flow(s("appendix"),levels:())
    }
  }

  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {suppl();if available("supplement"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else if mode=="highlights" {first-title(t:[Highlights]);s("highlights")}

  else {
    first-title()
    if named{ident()}
    abstract()
      flow(s("body"),levels:())

    if named {
      if mode=="review-copy" {private()} else {
        section("Author contributions","author-contributions")
        section("Ethical considerations","ethics")
        section("Consent to participate","consent-participate")
        section("Consent for publication","consent-publication")
        section("Funding","funding")
        section("Data availability","data-availability")
      }
    }
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-declaration")
    refs()
    appendix()
    if mode=="review-copy" {section("Highlights","highlights");section("Supplementary material","supplement");if named{section("Cover letter","cover-letter")}} else if s("supplement") not in (none, [], [ ]) {
      block(width:100%,above:4pt,below:4pt,oni-export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。"))
    }

  }
}
