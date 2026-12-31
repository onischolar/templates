#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("funding","funding-blind"), ("author-contributions","author-contributions-blind"), ("consent-to-participate","consent-to-participate-blind"), ("data-availability","data-availability-blind"), ("ethics-approval","ethics-approval-blind"),("ai-declaration","ai-declaration-blind"),("consent-to-publish","consent-to-publish-blind"),("competing-interests","competing-interests-blind"),("reporting-guidelines","reporting-guidelines-blind"),("search-strategy","search-strategy-blind"),("data-software","data-software-blind"),) {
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
    if val not in ("",none,[]){block([#strong(title) #val])}
  }
  let abstract-parts = (("abstract-purpose", "Objective"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"), ("abstract-trial-registration", "Trial registration"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: if meta.title==""{"Manuscript"}else{meta.title}, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: it=>context {
    let mark=if it.numbering==none{[]}else{strong[#it.supplement #it.counter.display(it.numbering)]}
    block(width:100%, sticky:it.position==top, align(left,[#if mark!=[]{mark;h(.7em)}#it.body]))
  }
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt),stroke:none)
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
          let marks=("*","†","‡","§","‖","¶")
          let mark=marks.at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1)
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
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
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
      let contacts=author-list.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=author-list.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,author-list.filter(a=>a.at("email",default:"")!="").len()))}
      for a in author-list.filter(a=>a.at("email",default:"") not in ("",none)){block([#a.name: #a.email])}
      for a in author-list.filter(a=>a.at("present_address",default:"") not in ("",none)){block([#a.name — Present address: #a.present_address])}
      for a in author-list.filter(a=>a.at("note",default:"") not in ("",none)){block([#a.name: #a.note])}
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
    if details{field("running_title",[Running title:])}
    if details{field("trial_registration",[Clinical trial registration:])}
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
        if has(k) { if get("article_type",default:"research") in ("research","protocol"){[#strong(title + ":") #slot(k)]}else{slot(k)}; parbreak() }
      }
      field("review_registration",[Systematic review registration:])
    }
  }
  let print-references(fresh: false, header: true, supplement: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { slot("bib_manual") }
    }
  }
  let online=get("appendix_kind",default:"print")=="online"
  let journal=[Cardiovascular Innovations and Applications]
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
    set page(width:112.4mm,height:auto,margin:0pt,numbering:none)
    show figure.where(kind:image):f=>f.body
    show image:set image(width:100%,height:45mm,fit:"contain")
    slot("graphical-abstract")
  }else if mode=="abstract-zh"{
    text(lang:"zh",font:zh-serif,slot("abstract-zh"))
  }else if mode=="cover-letter"{
    if named{part("cover-letter","Cover letter")}
  }else if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode in ("supplement", "supplement-review") {
    if named { print-title(); journal; parbreak() }
    else if meta.title != "" { block(below: 10pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("supplementary") or (online and has("appendix")) { print-supplement() }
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
    let art=get("article_type",default:"research")
    if art=="research-letter"{part("scientific-question","What is the scientific question being addressed?");part("novel-finding","What is the main novel finding?")}
    if has-abstract or meta.keywords_list.len()>0{pagebreak(weak:true);print-title(details:false)}
    if art in ("editorial","image") and is-main{
      if has-abstract{block([This article type does not include an abstract. The complete proof retains the abstract.])}
    }else{print-abstract()}
    print-keywords()
    if art=="state-of-art" or has("highlights"){part("highlights","Highlights")}
    if art=="state-of-art" or has("in-brief"){part("in-brief","In Brief")}
    if art!="research-letter"{part("scientific-question","Scientific question");part("novel-finding","Main finding")}
    if has("abstract-zh"){if is-main{block([Chinese abstract translation is supplied separately.])}else{text(lang:"zh",font:zh-serif,slot("abstract-zh"))}}
    if has("graphical-abstract"){if is-main{block([Graphical abstract is supplied separately.])}else{part("graphical-abstract","Graphical Abstract")}}
    part("introduction", "Introduction")
    part("methods", "Methods")
    if has("methods"){part("ai-declaration","AI-assisted methods",level:2);part("search-strategy","Search strategy",level:2)}
    part("results", "Results")
    if has("body"){
      let body=slot("body")
      let nodes=body.at("children",default:(body,))
      let placed=has("methods")
      for e in nodes{
        e
        if not placed and e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Materials and Methods],[Methodology]){
          part("ai-declaration","AI-assisted methods",level:2)
          part("search-strategy","Search strategy",level:2)
          placed=true
        }
      }
      if not placed{part("ai-declaration","AI-assisted methods",level:2);part("search-strategy","Search strategy",level:2)}
      parbreak()
    }else if not has("methods"){part("ai-declaration","AI-assisted methods",level:2);part("search-strategy","Search strategy",level:2)}
    part("discussion", "Discussion")
    part("conclusions", "Conclusions")
    if not online{print-appendix()}
    if art=="protocol"{part("data-software","Data and Software Availability");part("reporting-guidelines","Reporting Guidelines");part("author-contributions","Author Contributions")}
    if art!="protocol" and named{part("acknowledgements","Acknowledgements")}
    heading(numbering:none,if art=="protocol"{[Competing Interests]}else{[Conflict of Interest]})
    if has("competing-interests"){slot("competing-interests")}else if named and get("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    heading(numbering:none,if art=="protocol"{[Grant Information]}else{[Funding]})
    if has("funding"){slot("funding")}else if named and get("no_funding",default:false){[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}
    if art=="protocol" and named{part("acknowledgements","Acknowledgments")}
    if art!="protocol"{part("data-software","Data and Software Availability");part("reporting-guidelines","Reporting Guidelines");part("author-contributions","Author Contributions")}
    part("ethics-approval","Ethics approval")
    part("consent-to-participate","Informed consent")
    part("consent-to-publish","Consent to publication")
    part("data-availability","Data accessibility statement")
    print-references(fresh:false)
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures", "Figures")
    if not is-main{print-supplement();if named{part("cover-letter","Cover letter")}}else{
      if named and has("cover-letter"){block([Cover letter is supplied separately.])}
      if has("supplementary") or (online and has("appendix")){
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[Online supplementary material is supplied as a separate file.]))
      }
    }
  }
}
