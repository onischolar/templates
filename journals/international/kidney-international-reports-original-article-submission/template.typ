#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure","ethics-statement","consent","trial-registration","competing-interests") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees=str(get("author_degrees")).split(";")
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
  let lead = 15.6pt
  let space = 28pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: space, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level:4).or(heading.where(level:6)): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular")
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading: 15.6pt, spacing: 15.6pt)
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
        let degree=degrees.at(i,default:"")
        if filled(degree){[, #degree]}
        let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
        if markers.len() > 0 {super(markers.join(","))}
        if a in contacts {super("*")}
        if filled(a.at("note",default:"")) or filled(a.at("present_address",default:"")) or a in contacts {
          footnote({
            if a in contacts{[Correspondence: #a.name#if filled(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}]}
            if filled(a.at("note",default:"")){[ #a.note]}
            if filled(a.at("present_address",default:"")){[ Present address: #a.present_address]}
          })
        }
        if a.at("equal_contribution",default:false){super("†")}
      }
    })
    for (i,u) in all-units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors.filter(a=>filled(a.at("address",default:"")) and a not in contacts and a.address not in units(a)){block(width:100%,[#a.name: #a.address])}
    if authors.any(a=>a.at("equal_contribution",default:false)){
      block(width:100%,[† These authors contributed equally.])
    }
    for a in authors{
      if filled(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}
    }
    for a in contacts{
      if filled(a.at("address",default:"")) and a.address not in units(a){block(width:100%,[#a.name: #a.address])}
    }
  }
  let refs-list()=if has("bibliography") or has("bib_manual"){
    pagebreak(weak:true)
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
          block(width:100%,emph([#f.supplement #if n!=none{n} #if f.kind==table{locale-notice("appears at the end of the manuscript.","见稿件末尾。","見稿件末尾。")}else{locale-notice("is supplied separately.","另行提交。","另行提交。")}]))
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]
        if inline-cues{emph(locale-notice("Table appears at the end of the manuscript.","表格见稿件末尾。","表格見稿件末尾。"))}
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
          let mark=numbering("a",counter("export-table-note").get().first())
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
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(7pt,weak:true)}
    table-body(p.body)
    if not p.above{v(7pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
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
  let front()={
    title-line()
    author-line()
    if named{
      field("correspondence_address","Correspondence address:")
      field("telephone","Telephone:")
      field("fax","Fax:")
      field("short_title","Running title:")
      if has("sources-of-support"){[*Sources of support:* #slot("sources-of-support")];parbreak()}
      if has("correspondence"){slot("correspondence");parbreak()}
    }
  }
  let support()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    set math.equation(numbering:"(S1)")
    if has("appendix"){
      {counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);slot("appendix")}
    }
    part("supporting-information","Supplementary information")
    part("supplementary-references","Supplementary References")
    part("supplement-readme","Supplementary file summary")
  }
  let abstract()={
    let pieces=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has("abstract") or pieces.any(x=>has(x.first())){
      heading(numbering:none)[Abstract]
      if has("abstract"){slot("abstract");parbreak()}
      for (k,label) in pieces{if has(k){block(width:100%,[#strong(label): #slot(k)])}}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let body-content()={abstract();slot("body");parbreak()}
  let supplement-list()=if ("appendix","supporting-information","supplementary-material-list","supplementary-references","supplement-readme").any(has){
    heading(numbering:none)[Supplementary Material]
    [Supplementary File (PDF)];parbreak()
    if has("supplementary-material-list"){slot("supplementary-material-list");parbreak()}
    if has("appendix"){[Appendices];parbreak()}
    if has("supporting-information"){[Supplementary information];parbreak()}
    if has("supplementary-references"){[Supplementary References];parbreak()}
    if has("supplement-readme"){[Supplementary file summary];parbreak()}
    [Supplementary information is available at KI Reports' website.];parbreak()
  }
  if mode=="title-page"{front()}
  else if mode=="cover-letter"{if named{front();part("cover-letter","Cover letter")}}
  else if mode=="supplement"{
    title-line()
    if named{authors.map(a=>a.name).join(", ");parbreak()}
    heading(numbering:none)[Supplementary Material]
    support()
    if has("bibliography") or has("bib_manual"){refs-list()}
  }
  else if mode in ("figures-file","tables-file","legends-file"){
    set footnote.entry(separator:none)
    source-art(body-content())
    source-art(("tables","figures").map(k=>slot(k)).filter(filled).join())
    if mode=="legends-file"{heading(numbering:none)[Figure legends];slot("figure-legends")}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  }
  else{
    front()
    pagebreak(weak:true)
    {
      show: if mode=="manuscript"{body=>source-art(body,inline-cues:true)}else{body=>body}
      body-content()
    }
    for (k,label) in (("ethics-statement","Ethics statement"),("consent","Patient consent"),("trial-registration","Trial registration")){
      part(k,label)
    }
    part("competing-interests","Disclosure")
    if named and (has("acknowledgements") or has("funding")){
      heading(numbering:none)[Acknowledgements]
      if has("acknowledgements"){slot("acknowledgements");parbreak()}
      if has("funding"){slot("funding");parbreak()}
    }
    if named{part("author-contributions","Author contributions")}
    for (k,label) in (("data-availability","Data sharing statement"),("ai-disclosure","Declaration of generative AI use")){part(k,label)}
    supplement-list()
    refs-list()
    if mode=="manuscript"{
      source-art(("tables","figures").map(k=>slot(k)).filter(filled).join())
      context {
        if has("figure-legends") or query(<export-art>).any(m=>m.value.kind==image){
          pagebreak(weak:true)
          heading(numbering:none)[Figure legends]
          slot("figure-legends");parbreak()
          separate-art(image,legends:true)
        }
        if query(<export-art>).any(m=>m.value.kind==table){
          pagebreak(weak:true)
          separate-art(table)
        }
      }
    }else{
      if has("figure-legends"){pagebreak(weak:true);part("figure-legends","Figure legends")}
      if has("tables"){pagebreak(weak:true);part("tables","Tables")}
      if has("figures"){pagebreak(weak:true);part("figures","Figures")}
      if ("appendix","supporting-information","supplementary-references","supplement-readme").any(has){pagebreak(weak:true);heading(numbering:none)[Supplementary Material];support()}
      if named and has("cover-letter"){pagebreak(weak:true);part("cover-letter","Cover letter")}
    }
  }
}
