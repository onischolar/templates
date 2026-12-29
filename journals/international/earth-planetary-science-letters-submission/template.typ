#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let separate-appendix = get("appendix_placement",default:"main")=="separate"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let designated=authors.filter(a=>a.at("corresponding",default:false))
  let contacts=if designated.len()>0{designated}else{authors.filter(a=>filled(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>filled(a.at("email",default:""))).len()))}
  let part(k, title, titled: true) = if has(k) {
    let nodes = slot(k).fields().at("children", default: (slot(k),))
    if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
      if k in ("introduction","methods","results","discussion","conclusion") {heading(title)} else if k.starts-with("abstract-") {block(sticky:true,strong(title))} else {heading(numbering: none, title)}
    }
    if k=="abstract-stereochemistry"{show figure.where(kind:image):set figure(numbering:none);slot(k)}else{slot(k)}
    parbreak()
  }
  let structured-abstract = (("abstract-context-objective","Context and Objective"),("abstract-methods","Methods"),("abstract-results-conclusions","Results and Conclusions"),("abstract-significance","Significance"),("abstract-stereochemistry","Stereochemistry abstract"))
  let field(k,label)=if filled(get(k)){block(width:100%,[#strong(label) #get(k)])}
  let spacing-style = get("spacing_style", default: "double")
  let lead = if spacing-style == "normal" {5pt} else if spacing-style=="fixed-24pt" {12pt} else {15.6pt}
  let space = if spacing-style == "normal" {8pt} else if spacing-style=="fixed-24pt" {12pt} else {18.6pt}
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: space, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level:4).or(heading.where(level:6)): set text(size:if spacing-style=="fixed-24pt"{12pt}else{11pt},weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:if spacing-style=="fixed-24pt"{12pt}else{11pt},weight:"regular")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and mode!="notation-file"
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  show footnote.entry: set text(size: if spacing-style=="fixed-24pt"{12pt}else{10pt}) if spacing-style in ("double-all","fixed-24pt")
  show footnote.entry: set par(leading: if spacing-style=="fixed-24pt"{12pt}else{13pt}, spacing: if spacing-style=="fixed-24pt"{12pt}else{13pt}) if spacing-style in ("double-all","fixed-24pt")
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind:table):set figure.caption(position:if get("table_caption_position",default:"above")=="below"{bottom}else{top})
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above: space, below: space)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: if spacing-style in ("double-all","fixed-24pt") {lead} else {4pt}, spacing: if spacing-style in ("double-all","fixed-24pt") {lead} else {4pt}, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold")[#meta.title#if mode in ("review-copy","manuscript") and has("abbreviations"){footnote([Abbreviations: #slot("abbreviations")])}])}
  let author-line() = if authors.len() > 0 {
    block(width: 100%, below: 8pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
        a.name
        let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
        if markers.len() > 0 {super(markers.join(","))}
        if a in contacts {super("*")}
        if filled(a.at("note",default:"")) or filled(a.at("present_address",default:"")){footnote([#a.at("note",default:"")#if filled(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}
      }
    })
    for (i,u) in all-units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors.filter(a=>filled(a.at("address",default:"")) and a not in contacts and a.address not in units(a)){block(width:100%,[#a.name: #a.address])}
    for a in contacts {
      [*Corresponding author:* #a.name]
      let e = a.at("email", default: "")
      if filled(e){[, #link("mailto:" + e, e)]}
      if filled(a.at("address",default:"")){[, #a.address]}
      parbreak()
    }
  }
  let refs-list()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:if spacing-style=="fixed-24pt"{lead}else{lead+1pt})}
    else{slot("bib_manual")}
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering(if get("table_note_style",default:"number")=="letter"{"a"}else{"1"},counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: if get("line_numbers",default:true){body=>body}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(7pt,weak:true)}
    table-body(p.body)
    if not p.above{v(7pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else if spacing-style=="fixed-24pt"{oni-figure-layout(p+(note:none,footnotes:none));if p.note!=none{block(above:0.35em,align(left,p.note))};p.footnotes}else{oni-figure-layout(p)})}
  let separate-art(kind, legends:false)=context {
    for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none and get("table_caption_position",default:"above")=="above"{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if (kind!=table or get("table_caption_position",default:"above")=="below") and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix() = if has("appendix") {
    set heading(numbering: "A.1", supplement: [Appendix])
    counter(heading).update(0)
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body != [Appendix] {[. #h.body]}])
      }
    }
    let appendix-number(n) = [#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering: appendix-number)
    set math.equation(numbering: n => [(#appendix-number(n))])
    let content = slot("appendix")
    if not content.fields().at("children",default:(content,)).any(h => h.func() == heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    content
  }
  if mode == "supplement" {
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    if separate-appendix and has("appendix"){appendix();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    if has("supporting-information") or (separate-appendix and has("appendix")){refs-list()}
  } else if mode in ("figures-file","tables-file","legends-file") {
    set footnote.entry(separator:none)
    set par.line(numbering:none)
    source-art((("abstract",)+structured-abstract.map(p=>p.first()).filter(k=>k!="abstract-stereochemistry")+("introduction","methods","results","body","discussion","conclusion")).map(k=>slots.at(k,default:[])).join())
    source-art(("tables","figures").map(k=>slots.at(k,default:[])).join())
    source-art(appendix())
    if mode=="legends-file"{part("figure-legends","Figure legends")}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  } else if mode in ("highlights","biographies-file","notation-file","cover-letter"){
    if mode=="highlights"{part("highlights","Highlights")}
    else if mode=="notation-file"{part("notation","Nomenclature")}
    else if named and mode=="cover-letter"{title-line();author-line();part("cover-letter","Cover letter");part("cover-publications","Recent relevant publications")}
    else if named{part("author-biographies","Author biographies")}
  } else if mode == "graphical-abstract" {
    set page(width: 13cm, height: auto, margin: 0pt, numbering: none, header: none, footer: none)
    set par.line(numbering: none)
    set par(leading: 0pt, spacing: 0pt)
    show figure: set block(above: 0pt, below: 0pt)
    show figure: it => it.body
    if has("graphical-abstract") {slot("graphical-abstract")}
  } else {
    title-line()
    author-line()
    if named {
      field("correspondence_address", "Correspondence address:")
      field("word_count", "Word count:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if mode != "title-page" {
      if not has("abstract") and structured-abstract.any(p=>has(p.first())) {heading(numbering:none)[Abstract]}
      part("abstract","Abstract")
      for (key,title) in structured-abstract {part(key,title)}
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      if not filled(meta.title) and has("abbreviations"){[Abbreviations#footnote(slot("abbreviations"))];parbreak()}
      field("inspec_codes","INSPEC classification codes:")
      if mode=="manuscript" and has("notation"){block(width:100%,above:6pt,below:6pt,text(style:"italic",locale-notice("Nomenclature is supplied separately.","符号表另行提交。","符號表另行提交。")))}
      let sections=(("introduction","Introduction"),("methods","Materials and Methods"),("results","Results"),("discussion","Discussion"),("conclusion","Conclusion"))
      let aliases=(introduction:("introduction","background"),methods:("methods","method","materials and methods","materials & methods","experimental","experimental methods","experimental section"),results:("results","result","results and discussion","results & discussion"),discussion:("discussion",),conclusion:("conclusion","conclusions"))
      let key(h)=aliases.keys().find(k=>lower(number-text(h.body)) in aliases.at(k))
      let body = slot("body")
      let nodes = if filled(body) {body.fields().at("children", default: (body,))} else {()}
      let headings = nodes.enumerate().filter(((i, h)) => h.func() == heading and h.fields().at("depth", default: 0) == 1 and key(h) != none)
      let keys = headings.map(((i, h)) => key(h))
      if headings.len() == 0 {
        for (k,label) in sections.slice(0,3){part(k,label)}
        if filled(body) {body; parbreak()}
        for (k,label) in sections.slice(3){part(k,label)}
      } else {
        let placements = sections.enumerate().filter(((r, pair)) => pair.first() not in keys).map(((r, pair)) => {
          let next = headings.find(((i, h)) => sections.position(s => s.first() == key(h)) > r)
          (if next == none {nodes.len()} else {next.first()}, pair)
        })
        show heading.where(level: 1): h => context {
          h
          let k = key(h)
          if k != none and k in keys and has(k) {
            let seen = counter("epsl-named-" + k)
            if seen.get().first() == 0 {
              seen.step()
              slot(k)
              parbreak()
            }
          }
        }
        for (i, x) in nodes.enumerate() {
          for (_, pair) in placements.filter(((j, pair)) => j == i) {
            part(pair.first(), pair.last())
          }
          x
        }
        for (_, pair) in placements.filter(((j, pair)) => j == nodes.len()) {
          part(pair.first(), pair.last())
        }
        parbreak()
      }
    }
    if named{for (k,label) in (("funding","Funding"),("author-contributions","Author Contributions"),("competing-interests","Conflict of Interest")){part(k,label)}}
    if mode!="title-page"{for (k,label) in (("data-availability","Data Availability Statement"),("ai-disclosure","Disclosure of AI Use")){part(k,label)}}
    if named {part("acknowledgements", "Acknowledgments")}
    if mode!="title-page"{
      refs-list()
      part("tables", "Tables")
      part("figure-legends", "Figure Legends")
      part("figures", "Figures")
      if not separate-appendix or mode=="review-copy"{appendix()}
      else if has("appendix"){block(width:100%,above:6pt,below:6pt,text(style:"italic",locale-notice("The appendices are supplied separately as supporting information.","附录作为补充材料另行提交。","附錄作為補充材料另行提交。")))}
      if named and (has("cover-letter") or has("cover-publications")){if mode=="review-copy"{pagebreak(weak:true);part("cover-letter","Cover letter");part("cover-publications","Recent relevant publications")}else{block(width:100%,[The cover letter and recent relevant publications are submitted separately.])}}
      if mode=="review-copy" and has("notation"){pagebreak(weak:true);part("notation","Nomenclature")}
      for (key,label,msg) in (("highlights","Highlights",locale-notice("Highlights are supplied separately.","研究亮点另行提交。","研究亮點另行提交。")),("graphical-abstract","Graphical abstract",locale-notice("Graphical abstract is supplied separately.","图形摘要另行提交。","圖形摘要另行提交。")),("supporting-information","Supporting Information",locale-notice("Supporting information is supplied separately.","补充材料另行提交。","補充材料另行提交。")),("author-biographies","Author biographies",locale-notice("Author biographies are supplied separately.","作者简介另行提交。","作者簡介另行提交。"))){
        if mode=="review-copy" and (named or key!="author-biographies"){part(key,label)}
        else if mode=="manuscript" and has(key) and (named or key!="author-biographies"){
          block(width:100%,above:6pt,below:6pt,text(style:"italic",msg))
        }
      }
    }
  }
}