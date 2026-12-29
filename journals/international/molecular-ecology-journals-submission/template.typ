#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let priv(k)=if named{k}else{k+"-blind"}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let children = content.fields().at("children", default: (content,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let refs()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:9.7pt)}else{slot("bib_manual")}
      parbreak()
    }
  }
  let declarations()={
    if named{part("funding","Funding")}
    part(priv("competing-interests"),"Conflict of interest")
    for (k,t) in (("ethics-approval","Ethics approval"),("patient-consent","Patient consent"),("permission","Permission to reproduce material"),("trial-registration","Clinical trial registration")){
      part(priv(k),t)
    }
  }
  let accessibility()={
    if has(priv("data-accessibility")) or has(priv("benefit-sharing")) or has("body"){
      heading(numbering:none)[Data Accessibility and Benefit-Sharing]
      heading(level:2,numbering:none)[Data Accessibility Statement]
      if has(priv("data-accessibility")){slot(priv("data-accessibility"));parbreak()}
      if has(priv("benefit-sharing")){
        heading(level:2,numbering:none)[Benefit-Sharing Statement]
        slot(priv("benefit-sharing"));parbreak()
      }
    }
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 8.7pt, spacing: 11.7pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17.7pt, below: 8.7pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 8pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 11.7pt, below: 11.7pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let has-note(v)=v.func()==footnote or v.fields().at("children",default:()).any(has-note) or (v.has("body") and has-note(v.body))
  show table:t=>if has-note(t){context{
    let first=counter(footnote).get().first()
    set footnote(numbering:n=>{
      let local=calc.max(1,n - first)
      ("†","‡","§","¶").at(calc.rem(local - 1,4))+if local>4{str(calc.floor((local - 1)/4)+1)}else{""}
    })
    t
    counter(footnote).update(first)
  }}else{t}
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  show footnote.entry:e=>context if not query(<independent-note>).any(m=>m.value==e.note.location()){e}
  set footnote.entry(separator:if mode in ("figures-file","tables-file","legends-file"){none}else{line(length:30%,stroke:.5pt)})
  let heading-key(h)={
    let n=lower(h.body.at("text",default:""))
    if n in ("introduction","background"){"introduction"}
    else if n in ("methods","materials and methods","experimental procedures"){"methods"}
    else if n in ("results","findings"){"results"}
    else if n=="discussion"{"discussion"}
    else if n in ("conclusion","conclusions"){"conclusion"}
  }
  let body-flow()={
    let body=slot("body")
    let nodes=if has("body"){body.at("children",default:(body,))}else{()}
    let body-has(k)=nodes.any(n=>n.func()==heading and n.depth==1 and heading-key(n)==k)
    for (k,t) in (("introduction","Introduction"),("methods","Materials and Methods"),("results","Results")){
      if not body-has(k){part(k,t)}
    }
    if has("body"){
      show heading.where(level:1):h=>context{
        h
        let k=heading-key(h)
        if k!=none and has(k){
          let seen=counter("mec-section-"+k)
          if seen.get().first()==0{seen.step();text(weight:"regular",style:"normal",slot(k));parbreak()}
        }
      }
      body;parbreak()
    }
    for (k,t) in (("discussion","Discussion"),("conclusion","Conclusion")){
      if not body-has(k){part(k,t)}
    }
  }
  let supplements()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("supporting-information","Supporting information")
    if has("appendix"){
      set heading(numbering:"A.1",supplement:[Appendix])
      part("appendix","Appendix")
    }
  }
  let separate(kind, legends:false) = {
    {
      show figure: f => context {
        if f.kind in (image,table) {
          let p=oni-parts(f)
          if p!=none {
            pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,
              separator:if f.caption==none{[. ]}else{f.caption.at("separator",default:[. ])}))<independent-object>])
          }
        }
      }
      show table:t=>pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,separator:[]))<independent-object>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<independent-note>])}
      show selector(list).or(enum).or(parbreak):none
      for k in ("abstract","introduction","methods","results","body","discussion","conclusion","tables","figures"){
        if has(k){slot(k)}
      }
    }
    context {
      for p in query(<independent-object>).map(x=>x.value).filter(p=>p.kind==kind) {
        let cap=if p.number!=none or p.title!=none {[#p.number#if p.number!=none and p.title!=none{p.separator}#p.title]}else{none}
        if legends {
          if cap!=none{block(width:100%,above:8pt,below:8pt,cap)}
        }else if p.kind==table {
          if cap!=none{block(width:100%,sticky:true,above:8pt,below:5pt,cap)}
          p.body
        }else{figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)}
        if p.translated!=none{parbreak();p.translated}
        if p.note!=none{parbreak();p.note}
      }
    }
  }
  if mode == "supplement" {
    if filled(meta.title){block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and authors.len()>0{block(below:12pt,authors.map(a=>a.name).join(", "))}
    supplements()
    if has("supporting-information") or has("appendix"){refs()}
  } else if mode=="translated-abstract"{
    if filled(meta.title){block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("translated-abstract","Translated abstract")
  } else if mode=="cover-letter"{
    if filled(meta.title){block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named{part("cover-letter","Cover letter")}
  } else if mode == "figures-file" {
    heading(numbering:none)[Figures]
    separate(image)
  } else if mode == "tables-file" {
    heading(numbering:none)[Tables]
    separate(table)
  } else if mode == "legends-file" {
    heading(numbering:none)[Figure legends]
    separate(image,legends:true)
    if has("figure-legends"){parbreak();slot("figure-legends")}
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 14pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      for a in authors{
        let e=a.at("email",default:"")
        let oid=a.at("orcid",default:"")
        if filled(e) or filled(oid){
          [#a.name: #if filled(e){link("mailto:"+e,e)}#if filled(e) and filled(oid){[; ]}#if filled(oid){oid}]
          parbreak()
        }
        if filled(a.at("present_address",default:"")){[#a.name#footnote([Present address: #a.present_address])];parbreak()}
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => filled(a.at("email", default: "")))
        contacts = if eligible.len() > 0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        parbreak()
      }
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("short_title", "Running title:")
      field("correspondence_address", "Correspondence address:")
      field("correspondence_phone", "Correspondence telephone:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    declarations()
    if mode == "title-page" {
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      accessibility()
    } else {
      part("abstract","Abstract")
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      body-flow()
      if named {part("acknowledgements", "Acknowledgments")}
      refs()
      accessibility()
      if named {part("author-contributions", "Author contributions")}
      part("tables", "Tables")
      part("figures", "Figures")
      part("figure-legends", "Figure legends")
      if mode=="review-copy"{
        supplements()
        part("translated-abstract","Translated abstract")
        if named{part("cover-letter","Cover letter")}
      }
    }
  }
}
