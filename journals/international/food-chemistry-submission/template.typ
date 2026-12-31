#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let abstract-parts = (("abstract-background", [Background]), ("abstract-scope-approach", [Scope and approach]), ("abstract-key-findings-conclusions", [Key findings and conclusions]))
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  if contacts.len() == 0 {
    let eligible = authors.filter(a => filled(a.at("email", default: "")))
    if eligible.len() > 0 { contacts = (eligible.first(),) }
  }
  let nodes(c)=c.fields().at("children",default:(c,))
  let is-top-heading(h)=h.func()==heading and (h.at("level",default:auto)==1 or (h.at("level",default:auto)==auto and h.at("depth",default:1)==1))
  let fields=(("introduction","Introduction"),("methods","Materials and Methods"),("results","Results"),("discussion","Discussion"),("conclusion","Conclusion"))
  let part(k, title) = if has(k) {
      let content = slot(k)
      if not nodes(content).any(is-top-heading) {
        if k in fields.map(f=>f.first()) {heading(title)} else {heading(numbering: none, title)}
      }
      content
      parbreak()
  }
  let body-keys(h)=if is-top-heading(h){
    let title=lower(h.body.at("text",default:""))
    if title in ("materials and methods","materials & methods","methods","methodology","experimental","experimental methods"){("methods",)}
    else if title in ("results and discussion","results & discussion"){("results","discussion")}
    else if title in ("conclusion","conclusions"){("conclusion",)}
    else if title in fields.map(f=>f.first()){(title,)}else{()}
  }else{()}
  let body-content()={
    let content=if has("body"){nodes(slot("body"))}else{()}
    let keys=fields.map(f=>f.first())
    let seen=content.map(body-keys).flatten()
    let cursor=if seen.len()==0{3}else{0}
    let missing(start,stop)=for pair in fields.slice(start,stop){if pair.first() not in seen{part(..pair)}}
    missing(0,cursor)
    let merged=()
    for n in content{
      let matched=body-keys(n)
      if matched.len()>0{
        let stop=keys.position(k=>k==matched.first())
        if stop>=cursor{missing(cursor,stop);cursor=keys.position(k=>k==matched.last())+1}
      }
      n
      for k in matched.filter(k=>k not in merged){if has(k){parbreak();nodes(slot(k)).filter(h=>not (body-keys(h)==(k,) and not h.has("label"))).join();parbreak()}}
      merged+=matched
    }
    if content.len()>0{parbreak()}
    missing(cursor,fields.len())
  }
  let double = get("double_spacing", default: true)
  let one-half = get("one_half_spacing", default:false) and not double
  let lead = if double {15.6pt}else if one-half {8.7pt}else{5pt}
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: if one-half {("Times New Roman",) + latin-serif} else {latin-serif}, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: if double {18.6pt}else if one-half {8.7pt}else{8pt}, justify: false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true) and mode in ("review-copy","manuscript")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: if double {24.6pt}else{15pt}, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: if one-half {"regular"}else{"bold"}, style: if one-half {"italic"}else{"normal"})
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt, leading: lead, spacing: lead)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){
    block(width:100%,below:12pt,sticky:authors.len()>0,[#text(size:14pt,weight:"bold",meta.title)#if mode in ("review-copy","manuscript") and has("abbreviations"){footnote([*Abbreviations:* #slot("abbreviations")])}])
  }
  let author-line() = {
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
          if a in contacts {super("*")}
          if filled(a.at("note",default:"")) or filled(a.at("present_address",default:"")) {
            footnote([#a.at("note",default:"")#if filled(a.at("present_address",default:"")){[ Present address: #a.present_address]}])
          }
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(numbering("a", i+1)) #u]
        parbreak()
      }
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
      show figure.where(kind:image).or(figure.where(kind:table)): f=>context{
        let p=oni-parts(f)
        if p!=none{
          pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,
            separator:if f.caption==none{[. ]}else{f.caption.at("separator",default:[. ])}))<independent-object>])
        }
      }
      show table:t=>pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,separator:[]))<independent-object>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<independent-note>])}
      show selector(list).or(enum).or(parbreak):none
      pdf.artifact({
        for k in (("abstract",) + abstract-parts.map(p=>p.first())) {if has(k){slot(k)}}
        body-content()
        slot("tables")
        slot("figures")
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
    if has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: lead, entry-spacing: lead+1pt)
    } else if has("bib_manual") {
      heading(numbering: none)[References]
      slot("bib_manual")
    }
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
  } else if mode == "highlights" {
    part("highlights", "Highlights")
  } else if mode == "graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    slot("graphical-abstract")
  } else {
    title-line()
    author-line()
    if named {
      if filled(get("correspondence_address")){block([*Correspondence address:* #get("correspondence_address")])}
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if mode != "title-page" {
      if not filled(meta.title) and has("abbreviations") {footnote([*Abbreviations:* #slot("abbreviations")])}
      if has("abstract") or abstract-parts.any(p=>has(p.first())) {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract");parbreak()}
        for (k, label) in abstract-parts {
          if has(k) {
            block(width: 100%, above: 5pt, below: 2pt, sticky: true, strong(label))
            slot(k)
            parbreak()
          }
        }
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      body-content()
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author Contributions")}
      if named {part("competing-interests", "Conflict of Interest")}
      part("data-availability", "Data Availability Statement")
      part("ai-disclosure", "Disclosure of AI Use")
      if named {part("acknowledgements", "Acknowledgments")}
      if has("bibliography") {
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: lead, entry-spacing: lead+1pt)
      }
      part("tables", "Tables")
      part("figure-legends", "Figure Legends")
      part("figures", "Figures")
      if has("appendix") {
        set heading(numbering: "A.1", supplement: [Appendix])
        counter(heading).update(0)
        show heading.where(level:1): h => {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          context {
            let n=counter(heading).at(h.location()).first()
            block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix] {[. #h.body]}])
          }
        }
        let appendix-number(n) = [#numbering("A",counter(heading).get().first()).#n]
        set figure(numbering: appendix-number)
        set math.equation(numbering: n => [(#appendix-number(n))])
        let content = slot("appendix")
        if not nodes(content).any(is-top-heading) {
          heading[Appendix]
        }
        content
      }
      if mode=="review-copy"{
        part("highlights","Highlights")
        {show figure: f=>f.body;part("graphical-abstract","Graphical abstract")}
        part("supporting-information","Supporting Information")
      }else if mode=="manuscript"{
        let notices=(
          ("highlights","Highlights are supplied separately.","研究亮点另行提交。","研究亮點另行提交。"),
          ("graphical-abstract","The graphical abstract is supplied separately.","图文摘要另行提交。","圖文摘要另行提交。"),
          ("supporting-information","Supporting information is supplied separately.","支持材料另行提交。","支援材料另行提交。"),
        )
        for (k,en,cn,tw) in notices{if has(k){block(width:100%,above:6pt,below:6pt,text(style:"italic",export-notice(en,cn,tw)))}}
      }
    }
  }
}
