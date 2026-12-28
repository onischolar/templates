#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"review-copy")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:if meta.title=="" {"Untitled manuscript"} else {meta.title}, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align: bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show heading.where(level:1): it => block(width:100%,sticky:true,upper(it.body))
  show heading.where(level:4): it => [#text(weight:"bold",style:"italic",it.body). #h(.3em)]
  show heading.where(level:5): it => [#text(weight:"regular",style:"italic",it.body). #h(.3em)]
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18.6pt,below:18.6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:14pt,gap:5pt)

  show figure.where(kind:image): set figure(alt:"Legend for separately supplied figure; image omitted in this export.") if is-main
  show figure.where(kind:image): it => context {
    if not is-main { it } else {
      let p=oni-parts(it)
      if p == none { if it.caption!=none { it.caption } }
      else {
        block(width:100%,above:8pt,below:8pt,sticky:p.body.func()==grid or p.note!=none or p.translated!=none,align(left,{
          if p.number!=none {p.number}
          if p.title!=none {if p.number!=none {[. ]};p.title}
        }))
        if p.body.func()==grid {
          show image: none
          show figure.where(kind:"oni-subfigure"): set figure(alt:"Legend for separately supplied panel; image omitted.")
          p.body
        }
        if p.translated!=none {block(width:100%,sticky:p.note!=none,above:4pt,p.translated)}
        if p.note!=none {block(width:100%,above:4pt,text(size:.85em,p.note))}
        p.footnotes
      }
    }
  }
  show figure.where(kind:table): set figure(alt:"Table content is supplied in the separate table document.") if is-main
  show figure.where(kind:table): it => context {
    if not is-main {it} else {
      let p=oni-parts(it)
      if p!=none {
        block(width:100%,above:8pt,below:8pt,[#p.number. #p.title (table supplied separately)])
        if p.note!=none {p.note}
        p.footnotes
      } else if it.caption!=none {it.caption}
    }
  }
  show table:t=>if is-main{pdf.artifact([Unnumbered table — see Separate tables for the complete table.])}else{t}
  let art-kind = if mode == "tables-file" { table } else { image }
  set footnote.entry(separator: none) if mode in ("figures-file", "tables-file")
  show footnote.entry: e => context if mode not in ("figures-file", "tables-file") or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let art-proof() = {
    {
      show figure.where(kind: image).or(figure.where(kind: table)): f => context {
        let p = oni-parts(f)
        if f.kind == art-kind {
          pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-art>])
        }
      }
      show image: it => if art-kind == image { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show table: it => if art-kind == table { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact(for k in ("abstract", "introduction", "methods", "results", "body", "discussion", "conclusion", "acknowledgements", "funding", "data-availability", "competing-interests", "figure-legends", "tables", "figures") { if has(k) and (not meta.is_blind or k not in ("acknowledgements", "author-contributions", "competing-interests", "correspondence", "data-availability", "funding", "prior-presentations")) { slot(k) } })
    }
    context {
      let items = query(<proof-art>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none, if art-kind == image { [Figures] } else { [Tables] }) }
      for item in items {
        let cap = if item.n != none or item.title != none { block(width: 100%, sticky: art-kind == table, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        if art-kind == table { cap }
        if art-kind == image { align(center,item.body) } else { item.body }
        if art-kind == image { cap }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and (art-kind == table or not has("figure-legends")) { [No #if art-kind == table { [tables] } else { [figures] } are present in the main manuscript.] }
    }
    if art-kind == image { {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")} }
    if has("appendix") { [Appendix material remains in the complete checking copy or supplementary material export, as applicable.] }
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:18pt,weight:"regular",meta.title))}
    if has("supporting-information") {part("supporting-information","Supporting information")}
    else {part("appendix","Appendix")}
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References Cited]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    }
  } else if mode == "figures-file" {
    art-proof()
  } else if mode == "tables-file" {
    art-proof()
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:18pt,weight:"regular",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          strong(a.name)
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
        }
      })
      for (i,u) in all-units.enumerate() {
        emph([#super(str(i+1)) #u]);parbreak()
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {
        let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none))
        contacts=if eligible.len()>0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none) {[, #link("mailto:"+email,email)]}
        parbreak()
      }
      field("journal_name","Journal:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {

  if has("abstract") {
    heading(numbering:none)[Abstract]
    if has("abstract") {slot("abstract");parbreak()}
  }
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}

  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    oni-run-in-headings(slot("body"))
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if has("appendix") {
    heading(numbering:none)[Appendix]
    slot("appendix")
    parbreak()
  }
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("funding", "Funding")}
  part("data-availability", "Data availability statement")
  if named {part("competing-interests", "Conflicts of interest")}
  if has("bibliography") {
    heading(numbering:none)[References Cited]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  part("figure-legends", "Figure legends")
  part("tables", "Tables")
  part("figures", "Figures")
  if mode == "review-copy" {
    part("supporting-information", "Supporting information")
  } else if mode == "manuscript" and has("supporting-information") {
    block(above: 6pt, below: 6pt, text(style: "italic", oni-export-notice("Supporting information: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
  }
  }
  }
}
