#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("consent-to-participate","consent-to-participate-blind"), ("data-availability","data-availability-blind"), ("ethics-approval","ethics-approval-blind"),("ai-declaration","ai-declaration-blind"),("consent-to-publish","consent-to-publish-blind"),("competing-interests","competing-interests-blind"),("code-availability","code-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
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
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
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
    let abstract-parts = (("abstract-purpose", "Purpose"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"), ("abstract-trial-registration", "Trial registration"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: if meta.title==""{"Manuscript"}else{meta.title}, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: ("Times New Roman",)+latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 20pt, below: 15.6pt, sticky: true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: it=>context {
    let mark=if it.numbering==none{[]}else{strong[#it.supplement #it.counter.display(it.numbering)]}
    block(width:100%, sticky:it.position==top, align(left,[#if mark!=[]{mark;h(.7em)}#it.body]))
  }
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  show footnote.entry:f=>context {if not query(<oi-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("oi-table-note").update(0)
    {
      show footnote:f=>{
        counter("oi-table-note").step()
        context{
          let n=counter("oi-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<oi-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<oi-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 10pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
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
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      part("acknowledgements","Acknowledgments")
      heading(numbering:none)[Statements and Declarations]
      let ds=(("funding","Funding"),("competing-interests","Competing interests"),("ethics-approval","Ethics approval"),("consent-to-participate","Consent to participate"),("consent-to-publish","Consent for publication"),("data-availability","Data availability"),("code-availability","Code availability"),("author-contributions","Author contributions"),("author-disclosures","Disclosures"))
      let na=str(get("not_applicable_declarations",default:"")).split(regex("\s*;\s*"))
      for (k,label) in ds {
        if has(k) or k in na or label in na {
          heading(level:2,numbering:none,label)
          if has(k){slot(k)}else{[Not applicable]}
          parbreak()
        }
      }
    }
  }
  let print-keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      (slot("abstract-purpose"),slot("abstract-methods"),slot("abstract-results"),slot("abstract-conclusion")).filter(x=>x not in (none,[],[ ])).join([ ])
      if has("abstract-trial-registration"){parbreak();[Trial registration: #slot("abstract-trial-registration")]}
    }
  }
  let print-references() = {
    if has("bibliography") or has("bib_manual") {
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt,hanging-indent:0.5in) }
      else { slot("bib_manual") }
    }
  }
  let online=get("appendix_kind",default:"print")=="online"
  let journal=[Research on Child and Adolescent Psychopathology]
  let print-appendix()={
    if has("appendix"){
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A",n.pos().first())+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
      part("appendix","Appendix")
    }
  }
  let print-supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>"SI"+str(n))
    if online{part("appendix","Supplementary material")}
    part("supplementary","Supplementary information")
  }
  if mode=="cover-letter"{
    if named {
      print-title(details:false)
      part("cover-letter","Cover letter")
      part("previous-data-presentation","Previous presentation of data")
      part("overlapping-sample","Overlapping samples and variables")
      part("public-dataset-publications","Prior publications using the dataset")
      part("novel-contribution","Added contribution of these results")
    }
  } else if mode in ("supplement", "supplement-review") {
    if named { print-title(); journal; parbreak() }
    else if meta.title != "" { block(below: 10pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("supplementary") or (online and has("appendix")) { print-supplement() }
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    print-abstract()
    print-keywords()
    part("introduction", "Introduction")
    part("methods", "Methods")
    let body=slot("body")
    let ai=slot("ai-declaration")
    if has("methods"){part("ai-declaration","AI-assisted methods");if has("body"){body;parbreak()}}
    else if has("body"){
      let done=false
      let nodes=body.at("children",default:(body,))
      for x in nodes{
        x
        if not done and x.func()==heading and x.at("depth",default:0)==1 and x.body in ([Methods],[Materials and Methods]){
          if has("ai-declaration"){block([*Use of generative AI:* #ai])}
          done=true
        }
      }
      if not done{part("ai-declaration","AI-assisted methods")}
    }else{part("ai-declaration","AI-assisted methods")}
    part("results", "Results")
    part("discussion", "Discussion")
    part("conclusions", "Conclusions")
    if not named{
      part("competing-interests","Competing interests")
      part("ethics-approval","Ethics approval")
      part("consent-to-participate","Consent to participate")
      part("consent-to-publish","Consent for publication")
      part("data-availability","Data availability")
      part("code-availability","Code availability")
    }
    if not online{print-appendix()}
    print-references()
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures","Figures")
    if named and ("cover-letter","previous-data-presentation","overlapping-sample","public-dataset-publications","novel-contribution").any(has){
      if is-main{block([Cover letter and prior-data disclosure are supplied separately.])}
      else{
        part("cover-letter","Cover letter")
        part("previous-data-presentation","Previous presentation of data")
        part("overlapping-sample","Overlapping samples and variables")
        part("public-dataset-publications","Prior publications using the dataset")
        part("novel-contribution","Added contribution of these results")
      }
    }
    if not is-main{print-supplement()}else{
      if has("supplementary") or (online and has("appendix")){
        block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice("Online supplementary material is supplied as a separate file.","在线补充材料另交。","線上補充材料另交。")))
      }
    }
  }
}
