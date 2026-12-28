#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","cover","biography", "manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:top)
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
    if keyword-values.len()>0 { block([#emph[Keywords:] #keyword-values.join("; ")]) }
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
    section("AI Use Disclosure Statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote: it => context {
    endnote-counter.step()
    context {
      let i = endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true) = context {
    let entries = query(<submission-endnote>).map(e => e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      if include-manual {pagebreak(weak:true)}
      heading(numbering:none)[Notes]
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }

  let appendix() = {
    let material=s("appendix")
    if has(material) {
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count) {
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  if mode=="title" {first-title();if named{ident();section("Translated abstract","abstract-other");private()}}
  else if mode=="supplement" {suppl();appendix()}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}

  else {
    first-title()
    if named{ident()}
    if mode=="review-copy" {abstract();section("Translated abstract","abstract-other")}
    if mode=="manuscript" and (available("abstract") or keyword-values.len()>0) {keyword-notice("Abstract and keywords: Select “Separate abstract” to export them separately.","摘要和关键词需另交。请选择“独立摘要”导出。","摘要與關鍵詞須另行提交。請選擇「獨立摘要」匯出。")}
    if mode=="manuscript" and available("abstract-other") {
      keyword-notice("The translated abstract belongs on the separate named title page. Select “Named title page” to export it.","译文摘要排在独立具名题名页。请选择“具名题名页”导出。","譯文摘要排在獨立具名題名頁。請選擇「具名題名頁」匯出。")
    }
      flow(s("body"),levels:(4,5))
    endnotes()
    section("AI Use Disclosure Statement","ai-declaration-blind")
    section("Data and Materials Availability Statement","data-availability-blind")
    if named{private()}
    refs()
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement")}

  }
  if mode not in ("manuscript","review-copy") {endnotes(include-manual:false)}
  if mode=="supplement" and (available("supplement") or available("appendix")){refs()}

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Supplementary material to view or export it.")}
  }
}
