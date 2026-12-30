#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("disclosure", "disclosure-blind"), ("ethics", "ethics-blind"), ("consent", "consent-blind"), ("declaration-of-generative-ai", "declaration-of-generative-ai-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let es=meta.at("lang_code",default:"en")=="es"
  let tr(en,sp)=if es{sp}else{en}
  let local-title=meta.title
  let translated-title=if es{get("title_en",default:"")}else{get("title_es",default:"")}
  let title-en=if es{translated-title}else{local-title}
  let title-es=if es{local-title}else{translated-title}
  let is-main = mode == "manuscript"

  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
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
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let title-parts = (("disclosure",tr("Conflicts of interest","Conflictos de intereses")),("funding",tr("Funding","Financiación")),("prior-presentation",tr("Prior presentation and awards","Presentación previa y premios")))
  let abstract-parts=(("abstract-objective",tr("Objective","Objetivo")),("abstract-methods",tr("Methods","Método")),("abstract-results",tr("Results","Resultados")),("abstract-conclusions",tr("Conclusions","Conclusiones")))
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  show footnote.entry:e=>context if not query(<emg-hidden-note>).any(x=>x.value==e.note.location()) and not query(<emg-table-note>).any(x=>x.value.loc==e.note.location()){e}
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: top+right)
  set text(font: latin-serif, size: 12pt, lang: tr("en","es"), region: tr("US","ES"), top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(numbering: "1", supplement: tr([Table],[Tabla]))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: tr([Figure],[Figura]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 7pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<emg-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #tr([follows the references.],[se incluye después de la bibliografía.])])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:tr([Table],[Tabla]),n:none,body:t,title:none,translated:none,note:none,footnotes:none))<emg-art> #if not only and markers{tr([Unnumbered table follows the references.],[Tabla sin número después de la bibliografía.])}])
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<emg-hidden-note>])}
      doc
    }else{doc}
  }
  let replay(kind:none,graphics:true,art-only:false)=context for (i,p) in query(<emg-art>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    let kind=p.kind
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      set text(size:12pt)
      set par(leading:15.6pt,spacing:12pt)
      show table.cell:set par(leading:15.6pt,spacing:6pt)
      if label!=none{block(width:100%,sticky:true,label)}
      counter("emg-note").update(0)
      {
        show footnote:f=>{counter("emg-note").step();context{let mark=numbering("a",counter("emg-note").get().first());[#super(mark)#metadata((loc:f.location(),table:i,mark:mark,body:f.body))<emg-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<emg-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      if kind!=table{p.footnotes}
    }
  }
  let capture-part(k,title,only:false)={
    if has(k){
      if not only and not slot(k).fields().at("children",default:(slot(k),)).any(el=>el.func()==heading and el.fields().at("depth",default:0)==1){heading(numbering:none,title)}
      capture(slot(k),only:only);if not only{parbreak()}
    }
  }
  let methods-declarations()={
    for (k,label) in (("ethics",tr("Ethics","Ética")),("consent",tr("Consent","Consentimiento")),("declaration-of-generative-ai",tr("Use of generative AI","Uso de inteligencia artificial"))){
      if has(k){[#strong(label + ":") #slot(k)];parbreak()}
    }
  }
  let body-content(only:false)={
    if has("body"){
      let body=slot("body")
      let children=body.fields().at("children",default:(body,))
      let is-method(h)=h.func()==heading and h.fields().at("depth",default:0)==1 and (lower(repr(h.body)).contains("method") or lower(repr(h.body)).contains("método"))
      let pos=children.position(is-method)
      if only{capture(body,only:true)}
      else if pos!=none{
        capture(children.slice(0,pos+1).join());methods-declarations();capture(children.slice(pos+1).join());parbreak()
      }else{capture(body);parbreak();if has("ethics") or has("consent") or has("declaration-of-generative-ai"){heading(numbering:none,tr([Methods declarations],[Declaraciones de métodos]));methods-declarations()}}
    }
    for k in ("tables","figures"){if has(k){capture(slot(k),only:only,markers:false)}}
    if only and has("appendix"){capture(slot("appendix"),only:true)}
  }
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", local-title))
      if translated-title!=""{block(width:100%,below:12pt,text(size:14pt,translated-title))}
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      for a in author-list{let addr=a.at("present_address",default:"");if addr not in (none,""){[#a.name: #tr("Present address:","Dirección actual:") #addr];parbreak()}}
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [#strong(tr("Corresponding author:","Autor para correspondencia:")) #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", tr([Correspondence address:],[Dirección postal:]))
      field("correspondence_phone", tr([Telephone:],[Teléfono:]))
      field("correspondence_fax", tr([Fax:],[Fax:]))
      field("word_count",tr([Main text word count:],[Palabras del texto:]))
      field("author_degrees", tr([Author degrees and designations:],[Titulaciones de autores:]))
      if has("correspondence") { slot("correspondence"); parbreak() }


      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-abstract(translation:false)={
    let p-es=if translation{not es}else{es}
    let title=if p-es{title-es}else{title-en}
    set text(lang:if p-es{"es"}else{"en"},region:if p-es{"ES"}else{"US"})
    if translation and title!=""{block(width:100%,below:12pt,text(size:14pt,weight:"bold",title))}
    let segments=if translation{
      (("translated-abstract-objective",if p-es{"Objetivo"}else{"Objective"}),("translated-abstract-methods",if p-es{"Método"}else{"Methods"}),("translated-abstract-results",if p-es{"Resultados"}else{"Results"}),("translated-abstract-conclusions",if p-es{"Conclusiones"}else{"Conclusions"}))
    }else{abstract-parts}
    let k=if translation{"translated-abstract"}else{"abstract"}
    if has(k) or segments.any(x=>has(x.first())) {
      heading(numbering:none,if p-es{[Resumen]}else{[Abstract]})
      if has(k){slot(k);parbreak()}
      for (key,label) in segments{if has(key){[#strong(label+":") #slot(key)];parbreak()}}
    }
    let kw=if translation{get("translated_keywords",default:"")}else{meta.keywords_list.join("; ")}
    if kw!=""{[#strong(if p-es{"Palabras clave:"}else{"Keywords:"}) #kw];parbreak()}
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none,tr([References],[Bibliografía]))
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  if mode in ("figures-file","tables-file") {
    body-content(only:true)
    replay(kind:if mode=="figures-file"{image}else{table})
  } else if mode == "title-page" {print-title()}
  else {
    print-title();pagebreak(weak:true)
    print-abstract();pagebreak(weak:true)
    print-abstract(translation:true);pagebreak(weak:true)
    body-content()
    if named and (has("acknowledgements") or has("ai-writing")){pagebreak(weak:true);heading(numbering:none,tr([Acknowledgments],[Agradecimientos]));if has("acknowledgements"){slot("acknowledgements");parbreak()};if has("ai-writing"){slot("ai-writing");parbreak()}}
    part("disclosure",tr("Conflicts of interest","Conflictos de intereses"))
    part("funding-detail",tr("Funding","Financiación"),allow:named)
    part("redundant-publication",tr("Overlapping publication","Publicación redundante"),allow:named)
    part("collective-contributors",tr("Collective contributors","Anexo de colaboradores"),allow:named)
    if has("appendix"){pagebreak(weak:true);capture(slot("appendix"))}
    print-references(fresh:true)
    if has("figure-legends"){pagebreak(weak:true);part("figure-legends",tr("Figure legends","Pies de figura"))}
    context if query(<emg-art>).len()>0{pagebreak(weak:true);replay()}
  }
}
