#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","competing-interests","code-availability") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let present-units=authors.map(a=>a.at("present_address",default:"")).filter(filled).dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  if contacts.len() == 0 {
    let eligible = authors.filter(a => filled(a.at("email", default: "")))
    if eligible.len() > 0 { contacts = (eligible.first(),) }
  }
  let part(k, title, titled: true) = {
    if has(k) {
      let content = slot(k)
      let nodes = content.fields().at("children", default: (content,))
      if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let field(k,label)=if filled(get(k)){
    [#strong(label) #get(k)]
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:9pt) if mode in ("manuscript","review-copy") and meta.at("line_numbers",default:true)
  set text(font: ("Arial",)+latin-sans, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: 5.0pt, spacing: 8.0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 15pt, below: 5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  show footnote: note => [ (#note.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt, leading: 5.0pt, spacing: 5.0pt)
  show figure.caption: it => context {
    if mode=="manuscript"{
      let n=if it.numbering==none{none}else{it.counter.display(it.numbering)}
      let prefix=if n==none{[]}else{[#it.supplement #n]}
      pdf.artifact([#metadata((kind:it.kind,prefix:prefix,title:it.body,separator:it.separator))<commspsychol-legend>])
      if n!=none{block(width:100%,sticky:it.position==top,align(left,prefix))}
    }else{block(width:100%,sticky:it.position==top,align(left,it))}
  }
  let tail-legends()=context {
    let data=query(<commspsychol-legend>).map(x=>x.value)
    if data.len()>0 or has("figure-legends"){
      heading(numbering:none)[Legends]
      for kind in (table,image){
        for x in data.filter(x=>x.kind==kind){
          block(width:100%,above:8pt,below:8pt,[#x.prefix#if x.prefix!=[]{x.separator}#x.title])
        }
      }
      if has("figure-legends"){slot("figure-legends")}
    }
  }
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:16pt,weight:"bold",meta.title))
  }
  let author-line() = {
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          let current=a.at("present_address",default:"")
          if filled(current){markers.push(str(all-units.len()+present-units.position(x=>x==current)+1))}
          if markers.len() > 0 {super(markers.join(","))}
          if a in contacts {super("*")}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      for (i,u) in present-units.enumerate(){
        [#super(str(all-units.len()+i+1)) Present address: #u]
        parbreak()
      }
      for a in authors {
        if filled(a.at("note",default:"")){block(width:100%,[#a.name: #a.note])}
      }
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1 and not has("equal-contribution"){block(width:100%,[#equal.map(a=>a.name).join(", ") contributed equally.])}
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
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
      pdf.artifact({
        for k in ("abstract","introduction","methods","ethics-statement","preregistration-deviations","statistical-analysis","results","body","discussion","conclusion","tables","figures") {if has(k){slot(k)}}
      })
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
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      slot("appendix")
    }
    if (has("appendix") or has("supporting-information")) and has("bibliography") {
      heading(numbering: none)[Supplementary References]
      render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)
    }
  } else if mode=="cover-letter"{
    if named{title-line();author-line();part("cover-letter","Cover letter")}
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
    title-line()
    author-line()
    if named {
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence");parbreak()}
      part("equal-contribution", "Equal contributions", titled: false)
      part("joint-supervision", "Joint supervision", titled: false)
    }
      if has("abstract") or has("body") or has("introduction") {pagebreak(weak:true)}
      let reg=(get("clinical_registration"),get("clinical_registration_date")).filter(filled).join("; ")
      if has("abstract"){part("abstract","Abstract")}else if filled(reg){heading(numbering:none)[Abstract]}
      if filled(reg){[*Clinical trial registration:* #reg];parbreak()}
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      let method-extras()={
        field("clinical_registration","Clinical trial registration:")
        field("preregistration","Preregistration:")
        if has("preregistration-deviations"){heading(level:2,numbering:none)[Preregistration deviations];slot("preregistration-deviations")}
        if has("ethics-statement"){heading(level:2,numbering:none)[Ethics];slot("ethics-statement")}
        if has("statistical-analysis"){heading(level:2,numbering:none)[Statistical Analyses];slot("statistical-analysis")}
      }
      let extras=filled(get("clinical_registration")) or filled(get("preregistration")) or ("preregistration-deviations","ethics-statement","statistical-analysis").any(has)
      let doc=slot("body")
      let nodes=if has("body"){doc.at("children",default:(doc,))}else{()}
      let pos=nodes.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)).contains("method"))
      if pos==none{part("methods","Methods");if extras and not has("methods"){heading(numbering:none)[Methods]};method-extras()}
      part("results","Results")
      for (i,el) in nodes.enumerate(){
        el
        if i==pos{if has("methods"){slot("methods");parbreak()};method-extras()}
      }
      parbreak()
      part("discussion", "Discussion")
      part("conclusion", "Conclusions")
      part("tables", "Tables")
      part("figures", "Figures")
      part("data-availability", "Data Availability Statement")
      part("code-availability", "Code Availability")
      part("protocol-registration", "Protocol registration")
      if has("bibliography") or has("bib_manual") {
        heading(numbering:none)[References]
        if has("bibliography") {render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)}else{slot("bib_manual")}
      }
      if named and (has("acknowledgements") or has("funding")){
        if has("acknowledgements"){part("acknowledgements","Acknowledgements")}else{heading(numbering:none)[Acknowledgements]}
        part("funding","",titled:false)
      }
      if named {part("author-contributions", "Author Contributions")}
      part("competing-interests", "Competing interests")
      if mode=="manuscript"{tail-legends()}else{part("figure-legends","Figure legends")}
      if mode == "review-copy" and has("appendix") {
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:"A.1",supplement:[Appendix])
          show heading.where(level:1):h=>context {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            block(width:100%,above:15pt,below:5pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
          }
          let an(n)=[#numbering("A",counter(heading).get().first()).#n]
          set figure(numbering:an)
          set math.equation(numbering:n=>[(#an(n))])
          slot("appendix")
        }
      }
      if mode == "review-copy" {part("supporting-information", "Supporting Information");if named and has("cover-letter"){pagebreak(weak:true);part("cover-letter","Cover letter")}}
  }
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if mode=="manuscript" {
    if has("appendix") {omission-notice("Appendix material is supplied separately as supporting information.")}
    if has("supporting-information") {omission-notice("Supporting information is supplied separately.")}
  }
}
