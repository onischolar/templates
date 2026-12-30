#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("disclosure", "disclosure-blind"), ("declaration-of-generative-ai", "declaration-of-generative-ai-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let approved-supplement=get("journal_profile",default:"ki")=="supplements"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let aff-mark(n) = str(n)
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let title-parts = (("sources-of-support", "Sources of support"),)
  let abstract-parts=(("abstract-introduction", "Introduction"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  show footnote.entry:e=>context if not query(<ki-hidden-note>).any(x=>x.value==e.note.location()) and not query(<ki-table-note>).any(x=>x.value.loc==e.note.location()){e}
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 7pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ki-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows the references.]}else if is-main{[supplied separately.]}else{[follows the references.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ki-art> #if not only and markers{[Unnumbered table follows the references.]}])
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ki-hidden-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ki-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ki-note").update(0)
      {
        show footnote:f=>{counter("ki-note").step();context{let mark=numbering("a",counter("ki-note").get().first());[#super(mark)#metadata((loc:f.location(),table:i,mark:mark,body:f.body))<ki-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ki-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      if kind!=table{p.footnotes}
    }
  }
  let capture-part(k,title,only:false)={
    if has(k){
      if not only and not slot(k).fields().at("children",default:(slot(k),)).any(el=>el.func()==heading and el.fields().at("depth",default:0)==1){heading(numbering:none,title)}
      capture(slot(k),only:only);if not only{parbreak()}
    }
  }
  let body-content(only:false)={
    for (k,title) in (("introduction",[Introduction]),("methods",[Methods]),("results",[Results])){capture-part(k,title,only:only)}
    if has("body"){capture(slot("body"),only:only);if not only{parbreak()}}
    capture-part("discussion",[Discussion],only:only)
    for k in ("tables","figures"){if has(k){capture(slot(k),only:only,markers:false)}}
  }
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      for a in author-list{let addr=a.at("present_address",default:"");if addr not in (none,""){[#a.name: Present address: #addr];parbreak()}}
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      field("correspondence_phone", [Telephone:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
      part("appendix", "Supplementary material")
    }
  }
  let print-ga()={set figure(numbering:none,supplement:none);part("graphical-abstract","Graphical abstract")}
  if mode == "figures-file" {
    body-content(only:true)
    heading(numbering:none)[Figures]
    replay(image,graphics:true,art-only:true)
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
      part("introduction", "Introduction")
      part("methods", "Methods")
      part("results", "Results")
      if has("body") { slot("body"); parbreak() }
      part("discussion", "Discussion")
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "message-file" {
    print-ga()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    print-abstract()
    print-keywords()
    part("translational-statement", "Translational Statement")
    part("lay-summary", "Lay Summary")
    body-content()
    part("disclosure", "Disclosure")
    if approved-supplement or (named and (has("supplement-sponsor") or has("medical-writing-support"))) or (not named and (has("supplement-sponsor-blind") or has("medical-writing-support-blind"))){part(if named{"supplement-sponsor"}else{"supplement-sponsor-blind"},"Supplement sponsorship and funding");part(if named{"medical-writing-support"}else{"medical-writing-support-blind"},"Medical writing and editorial support")}
    part("data-availability", "Data statement")
    part("funding", "Funding statement", allow: named)
    part("author-contributions", "Author contributions", allow: named)
    part("declaration-of-generative-ai", "Declaration of generative AI")
    part("supplementary-material-list", "Supplementary material")
    part("acknowledgements", "Acknowledgments", allow: named)
    print-references(fresh: true)
    context if query(<ki-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];replay(table)}
    context if query(<ki-art>).any(x=>x.value.kind==image) or has("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image);if has("figure-legends"){slot("figure-legends")}}
    if not is-main{context if query(<ki-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];replay(image,graphics:true,art-only:true)}}
    if not is-main { print-ga() } else if has("graphical-abstract"){[Graphical abstract is supplied separately.];parbreak()}
    if not is-main { print-supplement() } else {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix is supplied as separate supplementary material.", "附录作为独立补充材料提交。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
    }
  }
}
