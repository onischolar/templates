#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("funding","funding-blind"), ("author-contributions","author-contributions-blind"), ("consent-to-participate","consent-to-participate-blind"), ("data-availability","data-availability-blind"), ("ethics-approval","ethics-approval-blind"),("ai-declaration","ai-declaration-blind"),("consent-to-publish","consent-to-publish-blind"),("competing-interests","competing-interests-blind"),("statistical-analysis","statistical-analysis-blind"),("code-availability","code-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "manuscript")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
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
    if val not in ("", none, []){block([#strong(title) #val])}
  }
  let abstract-parts = (("abstract-purpose", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusions"), ("abstract-trial-registration", "Trial registration"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: if meta.title==""{"Manuscript"}else{meta.title}, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 10pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 10pt, spacing: 13pt)
  set heading(numbering: none)
  show heading: set text(size: 10pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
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
  show table.cell: set par(first-line-indent: 0pt, leading: 13pt, spacing: 13pt, justify: false)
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
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
        if get("group_name",default:"")!=""{[; #get("group_name")]
          if has("group-members"){footnote([Collaborators are listed on page 2.])}
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in author-list.filter(a=>a.at("orcid",default:"") not in ("",none)){block([#a.name: #a.orcid])}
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
    }
    if get("article_type",default:"original") != "original"{block((review:[Review],"meta-analysis":[Meta-analysis],short:[Short communication],letter:[Correspondence],reply:[Authors’ reply],controversy:[Controversies],multimedia:[Multimedia]).at(get("article_type"),default:[]))}
    field("word_count", [Word count:])
    if details and named{field("twitter_handle",[Social media:])}
    if details and named{part("acknowledgements","Acknowledgments")}
    if details and named and has("group-members"){pagebreak(weak:true);part("group-members","Acknowledgments (collaborators)")}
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
        if has(k) { if get("article_type",default:"original")=="review"{slot(k)}else{[#strong(title + ":") #slot(k)]}; parbreak() }
      }
    }
  }
  let print-references(fresh: false, header: true, supplement: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has("bibliography") { render-bib(slot("bibliography"), size: 10pt, leading: 10pt, entry-spacing: 11pt) }
      else { slot("bib_manual") }
    }
  }
  let online=get("appendix_kind",default:"online")=="online"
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
  if mode=="graphical"{
    set page(width:92mm,height:auto,margin:0pt,numbering:none)
    show figure.where(kind:image):f=>f.body
    slot("graphical-abstract")
  }else if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode in ("supplement", "supplement-review") {
    if named { print-title(); [Techniques in Coloproctology]; parbreak() }
    else if meta.title != "" { block(below: 10pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("supplementary") or (online and has("appendix")) or has("reporting-checklist") { print-supplement();part("reporting-checklist","Reporting checklist") }
    else {
      if has("body") { slot("body"); parbreak() }
      part("tables", "Tables")
      part("figures", "Figures")
    }
    print-references(supplement: true)
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    let art=get("article_type",default:"original")
    if art in ("letter","reply","controversy") and is-main{
      if has-abstract{block([This article type does not include an abstract. View the complete proof to retain it.])}
    }else{print-abstract()}
    if art in ("short","letter","reply","controversy") and is-main{
      if meta.keywords_list.len()>0{block([This article type does not include keywords. View the complete proof to retain them.])}
    }else{print-keywords()}
    part("introduction", "Introduction")
    part("methods", "Methods")
    if has("methods"){part("ai-declaration","AI-assisted methods",level:2);part("statistical-analysis","Statistical analysis",level:2)}
    part("results", "Results")
    if has("body"){
      let body=slot("body")
      let nodes=body.at("children",default:(body,))
      let placed=has("methods")
      let stat-placed=has("methods")
      for e in nodes{
        if placed and not stat-placed and e.func()==heading and e.at("depth",default:0)==1 and e.body not in ([Methods],[Materials and Methods],[Methodology]){part("statistical-analysis","Statistical analysis",level:2);stat-placed=true}
        e
        if not placed and e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology]){
          part("ai-declaration","AI-assisted methods",level:2)
          placed=true
        }
      }
      if not placed{part("ai-declaration","AI-assisted methods",level:2)}
      if not stat-placed{part("statistical-analysis","Statistical analysis",level:2)}
      parbreak()
    }else if not has("methods"){part("ai-declaration","AI-assisted methods",level:2);part("statistical-analysis","Statistical analysis",level:2)}
    part("discussion", "Discussion")
    part("conclusions", "Conclusions")
    part("author-contributions", "Author Contribution")
    if not online{print-appendix()}
    {
      heading(numbering:none,[Statements and Declarations])
      part("funding","Funding",level:2)
      heading(numbering:none,level:2,[Competing Interests])
      if has("competing-interests"){slot("competing-interests")}else if named and get("conflict_status")=="none"{[The authors declare no competing interests.]}else if not named{[Withheld for anonymous review.]}
      parbreak()
      part("ethics-approval","Ethics approval",level:2)
      part("consent-to-participate","Consent to participate",level:2)
      part("consent-to-publish","Consent to publish",level:2)
      part("data-availability","Data availability",level:2)
      part("code-availability","Code availability",level:2)
    }
    print-references(fresh:false)
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures", "Figures")
    if not is-main{print-supplement();part("reporting-checklist","Reporting checklist");part("graphical-abstract","Graphical abstract")}else{
      if has("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if has("reporting-checklist"){block([The reporting checklist is supplied separately.])}
      if has("supplementary") or (online and has("appendix")){
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[Online supplementary material is supplied as a separate file.]))
      }
    }
  }
}
