#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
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
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "biography", "manuscript",)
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
    section("Translated abstract","translated-abstract")
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    section("Translated keywords","translated-keywords")
    section("Lay summary","lay-summary")
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Present address details","present-address")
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
    heading(numbering:none)[Author contributions]
    if available("author-contributions"){s("author-contributions")}else{[Author contribution statement not provided.]}
    parbreak()
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    heading(numbering:none)[Conflicts of interest]
    let disclosures=("conflicts","competing-interests").map(s).filter(has).dedup()
    if disclosures.len()>0{disclosures.join(parbreak())}else if g("conflict_status")=="none"{[None declared.]}else{[Conflicts of interest statement not provided.]}
    parbreak()
    heading(numbering:none)[Funding]
    if available("funding"){s("funding")}else if g("funding_status")=="none"{[None declared.]}else{[Funding statement not provided.]}
    parbreak()
    heading(numbering:none)[Data availability]
    if available("data-availability"){s("data-availability")}else{[Data availability statement not provided.]}
    parbreak()
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement");s("supplementary")
    section("Supplementary captions","supplementary-caption")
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
    if c.func()==image { return (c.at("alt",default:none),) }
    let result=()
    if "children" in c.fields() { for child in c.children {result += alt-list(child)} }
    if "body" in c.fields() { result += alt-list(c.body) }
    result
  }
  let mark(f) = context {
    let p = oni-parts(f)
    let n=fnum(f)
    let body=if p==none{f.body}else{p.body}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,lab:if f.numbering==none{none}else{numbering(f.numbering,n)},body:body,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:alt-list(body)))<submission-deferred>])
  }
  let deferred(k) = context {
    for item in query(<submission-deferred>).map(x=>x.value).filter(x => x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt)
      if item.n!=none{[#metadata(none)#dest(k,item.n)]}
      let caption() = {
        if item.title!=none {
          if item.lab!=none{block(width:100%,above:0pt,below:8pt,sticky:k==table,strong([#item.supplement #item.lab]))}
          block(width:100%,below:8pt,sticky:k==table,item.title)
        }
        if item.kind==image {alt-required(item.alt,item.title)}
      }
      caption()
      item.body
      if item.translated!=none {block(above:6pt,item.translated)}
      if item.note!=none {block(above:5pt,item.note)}
      if item.footnotes!=none{item.footnotes}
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

  if mode=="title" {first-title();if named{ident();private()}}
  else if mode=="supplement" {suppl();appendix();if ("supplement","supplementary","appendix").any(available){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}

  else {
    first-title()
    if named{ident()}
    if available("abstract") or meta.keywords_list.len()>0 {pagebreak(weak:true);abstract()}
    if available("body") and (has(title) or available("abstract")) {pagebreak(weak:true)}
    let doc=s("body")
    let bits=if has(doc) and doc.has("children"){doc.children}else{(doc,)}
    let heading-first=bits.find(v=>v!=none and v.func()==heading)
    let intro=heading-first!=none and heading-first.body in ([Introduction],[INTRODUCTION])
    if not intro and available("body"){first-title()}
    {
      show figure.where(kind:image): mark
      show figure.where(kind:table): mark
      show table:t=>pdf.artifact([#metadata((origin:none,kind:table,n:none,lab:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:()))<submission-deferred>])
      show heading.where(level:1): it=>if intro and it.body in ([Introduction],[INTRODUCTION]) {first-title()}else{it}
      flow(s("introduction"),levels:(4,5));flow(s("body"),levels:(4,5));s("tables");s("figures")
    }

    if named{private()}else{section("Ethical considerations","ethics-blind");section("Consent to participate","consent-blind");section("Data availability","data-availability-blind");section("AI use statement","anonymous-ai-declaration")}
    refs()
    deferred(table)
    deferred(image)
    section("Additional figure captions","figure-legends")
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement");section("Supplementary material","supplementary");section("Supplementary captions","supplementary-caption")} else if mode == "manuscript" {
      if ("supplement","supplementary","supplementary-caption").any(available) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately.", "补充材料需另交。", "補充材料須另行提交。")))
    }
    }

  }
}
