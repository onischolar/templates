#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure","competing-interests","ethics") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let jzser=get("format_profile",default:"standard")=="jzser"
  let bpr=get("format_profile",default:"standard")=="bpr"
  let revision=mode=="revision"
  let initial=mode=="manuscript"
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
  let lead = 7pt
  let space = 7pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin:(left:1.25in,right:1.25in,top:1in,bottom:1in), numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: space, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 14pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level: 3): set text(size:14pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:6)): set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5): set text(size:12pt,weight:"regular")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and mode in ("manuscript","revision","review-copy")
  show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading:lead,spacing:lead)
  set figure(numbering: "1", gap: 7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator: [. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above: space, below: space)
  set table(align:left+top,inset:(x:4pt,y:2pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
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
    heading[References]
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
          if f.kind==table{block(width:100%,emph([Table #n is supplied separately.]))}
          else{block(width:100%,{
            if n!=none or p.title!=none{[#f.supplement #n. #if p.title!=none{p.title}];linebreak()}
            if p.translated!=none{p.translated;parbreak()}
            if p.note!=none{p.note;parbreak()}
            emph(locale-notice("Figure supplied in the separate figures file.","图件另见独立图件文件。","圖件另見獨立圖件文件。"))
          })}
        }
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>
        #if inline-cues{emph(locale-notice("Table is supplied separately.","表格另行提交。","表格另行提交。"))}])
    }
    if inline-cues{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let saved-notes=counter(footnote).get()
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
    counter(footnote).update(saved-notes)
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
  let supplementary()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    if has("appendix"){heading(numbering:none)[Appendices];slot("appendix")}
    if has("supporting-information"){slot("supporting-information")}
  }
  let body-text()={
    let b=slot("body")
    let nodes=if filled(b){b.fields().at("children",default:(b,))}else{()}
    let h1(x)=x.func()==heading and x.fields().at("depth",default:0)==1
    let methods=nodes.position(x=>h1(x) and lower(x.body.at("text",default:"")) in ("methods","materials and methods","methodology"))
    let finish=if methods==none{nodes.len()}else{range(methods+1,nodes.len()).find(i=>h1(nodes.at(i)))}
    let existing=nodes.position(x=>x.func()==heading and x.fields().at("depth",default:0)==2 and lower(x.body.at("text",default:""))=="statistical analysis")
    let boundary=if existing==none{finish}else{range(existing+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:9)<=2)}
    let at=if boundary==none{nodes.len()}else{boundary}
    if not has("statistical-analysis"){b}else{
      nodes.slice(0,at).join()
      if methods==none{heading[Materials and methods]}
      if existing==none{heading(level:2)[Statistical analysis]}
      slot("statistical-analysis")
      nodes.slice(at).join()
    }
  }
  if mode=="supplement"{
    title-line()
    if named and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    heading(numbering:none)[Supplementary materials]
    supplementary()
    if has("appendix") or has("supporting-information"){refs-list()}
  }else if mode in ("figures-file","tables-file","legends-file"){
    set footnote.entry(separator:none)
    set par.line(numbering:none)
    source-art({slot("abstract");body-text();slot("tables");slot("figures")})
    if mode=="legends-file"{part("figure-legends","Figure legends")}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  }else if mode in ("cover-letter","rebuttal-letter"){
    if named{
      title-line();author-line()
      field("correspondence_address","Correspondence address:")
      if mode=="cover-letter"{part("cover-letter","Cover letter");part("highlights","Highlights")}
      else{part("rebuttal-letter","Response to reviewers")}
    }
  }else{
    title-line()
    author-line()
    if jzser{field("running_head","Running head:")}
    if named{field("correspondence_address","Correspondence address:");slot("correspondence");parbreak()}
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    {
      show: if revision{body=>source-art(body,inline-cues:true)}else{body=>body}
      body-text()
      slot("tables")
      slot("figures")
    }
    if not bpr and has("supplement-description"){heading[Supplementary Materials];slot("supplement-description")}
    if named{
      if has("author-contributions"){heading[Author contributions];slot("author-contributions")}
      heading[Acknowledgments]
      if has("acknowledgements"){slot("acknowledgements")}
      else if jzser and get("acknowledgements_status",default:"unspecified")=="none"{[No acknowledgments are applicable for this work.]}
      if not jzser{
        if has("funding"){slot("funding")}
        else if get("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
      }
    }
    if not jzser and not named and has("funding-blind"){heading[Acknowledgments];slot("funding-blind")}
    if jzser or has("ethics"){heading[Ethical statement];slot("ethics")}
    if jzser{
      heading[Funding]
      if named and has("funding"){slot("funding")}
      else if not named and has("funding-blind"){slot("funding-blind")}
      else if get("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
    }
    heading[Conflict of interest]
    if has("competing-interests"){slot("competing-interests")}
    else if named and get("conflict_status")=="none"{[The authors declare that they have no conflict of interest.]}
    if has("ai-disclosure"){heading[AI disclosure];slot("ai-disclosure")}
    heading[Data availability]
    slot("data-availability")
    if bpr and has("supplement-description"){heading(numbering:none)[Supplementary Information];slot("supplement-description")}
    if (has("appendix") or has("supporting-information")) and not has("supplement-description"){heading(numbering:none)[Supplementary Information];if revision{[Supplementary materials are provided separately.]}else{[Supplementary materials follow the references.]}}
    refs-list()
    part("figure-legends","Figure legends")
    if not revision and (has("appendix") or has("supporting-information")){pagebreak(weak:true);heading(numbering:none)[Supplementary materials];supplementary()}
    else if revision and (has("appendix") or has("supporting-information")){source-art(supplementary())}
    if (named and (has("cover-letter") or has("rebuttal-letter"))) or has("highlights"){
      if mode=="review-copy"{pagebreak(weak:true);if named{part("cover-letter","Cover letter");part("rebuttal-letter","Response to reviewers")};part("highlights","Highlights")}
      else{block(width:100%,[The correspondence and associated statements are supplied separately.])}
    }
  }
}
