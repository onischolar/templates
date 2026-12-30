#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let separate-appendix = true
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let designated=authors.filter(a=>a.at("corresponding",default:false))
  let contacts=if designated.len()>0{designated}else{authors.filter(a=>filled(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>filled(a.at("email",default:""))).len()))}
  let part(k, title, titled: true) = if has(k) {
    let nodes = slot(k).fields().at("children", default: (slot(k),))
    if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
      if k.starts-with("abstract-") {block(sticky:true,strong(title))} else {heading(numbering: none, title)}
    }
    slot(k)
    parbreak()
  }
  let field(k,label)=if filled(get(k)){block(width:100%,[#strong(label) #get(k)])}
  let lead = 8.7pt
  let space = 10pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: space, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level: 2).or(heading.where(level: 3)): set text(size: 12pt, weight:"regular",style: "italic")
  show heading.where(level:4).or(heading.where(level:6)): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and mode in ("manuscript","review-copy")
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading: lead, spacing: lead)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above: space, below: space)
  set table(align: left + top, inset: (x: 4pt, y: 7.8pt))
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:12pt,weight:"bold",meta.title))}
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
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead+1pt)}
    else{slot("bib_manual")}
  }
  let source-art(content, inline-cues:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,emph([Insert #f.supplement #n here.]))}
          else{block(width:100%,emph([#f.supplement #n is supplied separately.]))}
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]
        if inline-cues{emph(locale-notice("Table is placed at the end of the manuscript.","表格已排在文末。","表格已排在文末。"))}
      })
    }
    if inline-cues{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      show footnote.entry: _=>none
      content
    }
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
  }else{oni-figure-layout(p)})}
  let separate-art(kind, legends:false)=context {
    for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix() = if has("appendix") {
    set heading(numbering:"S1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>context {
      block(width:100%,sticky:true,strong([Appendix #numbering("S1",counter(heading).at(h.location()).first())#if h.body != [Appendix]{[. #h.body]}]))
    }
    let content=slot("appendix")
    if not content.fields().at("children",default:(content,)).any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading(level:1)[Appendix]
    }
    content
  }
  if mode == "supplement" {
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    if has("appendix"){appendix()}
    slot("supporting-information")
    if has("supporting-information") or (separate-appendix and has("appendix")){refs-list()}
  } else if mode in ("figures-file","tables-file","legends-file") {
    set footnote.entry(separator:none)
    set par.line(numbering:none)
    source-art(("abstract","body").map(k=>slots.at(k,default:[])).join())
    source-art(("tables","figures").map(k=>slots.at(k,default:[])).join())
    if mode=="legends-file"{part("figure-legends","Figure legends")}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  } else if mode=="cover-letter" {
    if named{title-line();author-line();field("article_type","Article type:");part("cover-letter","Cover letter")}
  } else if mode == "graphical-abstract" {
    set page(width: 13cm, height: auto, margin: 0pt, numbering: none, header: none, footer: none)
    set par.line(numbering: none)
    set par(leading: 0pt, spacing: 0pt)
    show figure: set block(above: 0pt, below: 0pt)
    show figure: it => it.body
    if has("graphical-abstract") {slot("graphical-abstract")}
  } else {
    {
      set par.line(numbering:none)
      title-line()
      author-line()
      if named {
        field("correspondence_address", "Correspondence address:")
        field("word_count", "Word count:")
        if has("correspondence") {slot("correspondence");parbreak()}
      }
    }
    if mode!="title-page"{pagebreak(weak:true)}
    {
      show: if mode=="manuscript"{body=>source-art(body,inline-cues:true)}else{body=>body}
    if mode != "title-page" {
      part("abstract","Abstract")
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      {
        show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]); [ (#f.body)]}
        slot("body")
      }
      parbreak()
    }
      if mode=="manuscript" {
        if has("tables"){slot("tables");parbreak()}
        if has("figures"){slot("figures");parbreak()}
      }
    }
    if named{for (k,label) in (("funding","Funding"),("author-contributions","Author Contributions")){part(k,label)}
      if mode!="title-page"{part("competing-interests","Conflict of Interest")}}
    if mode!="title-page"{for (k,label) in (("data-availability","Data Availability Statement"),("ai-disclosure","Disclosure of AI Use")){part(k,label)}}
    if named and mode!="title-page"{part("acknowledgements","Acknowledgments")}
    if mode!="title-page"{
      refs-list()
      if mode=="manuscript" {
        context if query(<export-art>).any(m=>m.value.kind==table) {pagebreak(weak:true);separate-art(table)}
      }else{
        part("tables", "Tables")
        part("figures", "Figures")
      }
      if mode=="manuscript" {
        context if query(<export-art>).any(m=>m.value.kind==image) {pagebreak(weak:true);heading(numbering:none)[Figure Captions];separate-art(image,legends:true)}
      }
      part("figure-legends","Figure Legends")
      if mode=="review-copy"{
        if has("appendix"){
          pagebreak(weak:true)
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          set figure(numbering:"S1")
          set math.equation(numbering:"(S1)")
          appendix()
        }
        if named and has("cover-letter"){pagebreak(weak:true);part("cover-letter","Cover letter")}
      }else{
        if has("appendix"){block(width:100%,above:6pt,below:6pt,text(style:"italic",locale-notice("The appendices are supplied separately as supporting information.","附录作为补充材料另行提交。","附錄作為補充材料另行提交。")))}
        if named and has("cover-letter"){block(width:100%,[The cover letter is submitted separately.])}
      }
      for (key,label,msg) in (("graphical-abstract","Graphical abstract","Graphical abstract is supplied separately."),("supporting-information","Supporting Information","Supporting information is supplied separately.")){
        if mode=="review-copy"{part(key,label)}
        else if mode=="manuscript" and has(key){block(width:100%,above:6pt,below:6pt,text(style:"italic",msg))}
      }
    }
  }
}