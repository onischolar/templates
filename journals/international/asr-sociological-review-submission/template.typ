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
  let named = not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: if has(title) {title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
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
    if keyword-values.len()>0 { block([#emph[Keywords:] #keyword-values.join("; ")]) }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")) {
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
      heading(numbering:none)[REFERENCES]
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
    if false and (available("ethics") or available("consent-participate") or available("consent-publication") or available("conflicts") or available("funding") or available("data-availability")) {
      heading(numbering:none)[Statements and Declarations]
    }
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
      heading(numbering:none)[NOTES]
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }

  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("submission-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r => context {
    let f = r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<submission-deferred>).any(x => x.value.origin==f.location()) {
      let name = if r.supplement==auto { f.supplement } else {r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    } else {r}
  }
  let alt-list(c) = {
    if c==none {return ()}
    if c.func()==image { return if has(c.at("alt",default:none)) {(c.alt,)}else{()} }
    let result=()
    if "children" in c.fields() { for child in c.children {result += alt-list(child)} }
    if "body" in c.fields() { result += alt-list(c.body) }
    result
  }
  let mark(f) = context {
    let p = oni-parts(f)
    if p==none { return f }
    let n=fnum(f)
    block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #numbering(f.numbering,n) about here])))
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement,alt:alt-list(p.body)))<submission-deferred>]
  }
  let deferred(k) = context {
    for item in query(<submission-deferred>).map(x=>x.value).filter(x => x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt)
      [#metadata(none)#dest(k,item.n)]
      let caption() = {
        if item.title!=none {
          block(width:100%,above:0pt,below:8pt,sticky:k==table,strong([#item.supplement #item.lab]))
          block(width:100%,below:8pt,sticky:k==table,item.title)
        }
        if item.kind==image and false and item.alt.len()>0 {
          block(width:100%,below:8pt,[#strong[Alt text:] #item.alt.join("; ")])
        }
      }
      if k==table {caption()}
      item.body
      if k==image {v(8pt); caption()}
      if item.translated!=none {block(above:6pt,item.translated)}
      if item.note!=none {block(above:5pt,item.note)}
    }
  }

  let appendix() = {
    if available("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1): h => block(width:100%,above:24pt,below:15.6pt,sticky:true,context strong([Appendix #counter(heading).display("A")#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
      let material=s("appendix")
      let pieces=if material.has("children"){material.children}else{(material,)}
      if not pieces.any(x=>x.func()==heading and x.at("depth",default:1)==1) {heading(level:1,[Appendix])}
      material
    }
  }


  if mode=="title" {
    first-title()
    if named {
      ident()
      if keyword-values.len()>0 {block([Keywords: #keyword-values.join("; ")])}
      private()
    }
  } else if mode=="abstract" {
    abstract()
  } else if mode=="cover" {
    first-title(t:[Cover letter])
    first-title()
    if named {ident(); if available("cover-letter") {s("cover-letter");parbreak()}}
  } else if mode=="supplement" {suppl()}
  else {
    first-title()
    if named { ident(); abstract() }
    if mode=="manuscript" and (available("abstract") or keyword-values.len()>0) {keyword-notice("Abstract and keywords: Select “Abstract” to export them separately.","摘要和关键词需另交。请选择“独立摘要”导出。","摘要與關鍵詞須另行提交。請選擇「獨立摘要」匯出。")}
    {
      show figure.where(kind:image): mark
      show figure.where(kind:table): mark
      flow(s("body"))
    }
    if named {private()}
    endnotes()
    refs()
    deferred(table)
    deferred(image)
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement")}
  }
  if mode not in ("manuscript","review-copy") {endnotes(include-manual:false)}
  if mode=="supplement" and (available("supplement")){refs()}

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Supplementary material to view or export it.")}
  }
}
