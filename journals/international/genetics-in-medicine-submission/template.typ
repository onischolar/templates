#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")), ("ethics-declaration", meta.at("anonymous_ethics_declaration", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k=="ai-declaration" {"ai-declaration-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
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
  let abstract-parts = (("abstract-purpose", "Purpose"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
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
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      field("correspondence_phone", [Telephone:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
    }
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
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  let sections()={
    let body=slot("body")
    let nodes=if has("body"){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion])
    let matches(l,e)=e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods])) or (l in ([Results],[Discussion]) and e.body in ([Results and Discussion],[Results and discussion])))
    let idx=labels.map(l=>nodes.position(e=>matches(l,e)))
    let done=()
    let emit(i)=if has(keys.at(i)){heading(numbering:none,labels.at(i));slot(keys.at(i));parbreak()}
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let group=range(keys.len()).filter(i=>idx.at(i)==n and i not in done)
        if group.len()>0{
          for j in range(group.first()){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e
          for i in group{slot(keys.at(i));parbreak();done.push(i)}
        }else{e}
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();slot("tables");slot("figures")}
  set footnote.entry(separator:none) if mode in ("tables-file","figures-file")
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if not is-main{[is presented below.]}else if k==table{[is presented in the separate table file.]}else{[is submitted separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables-file","figures-file") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        counter("local-table-note").update(0)
        context {
          {show footnote:f=>{
            counter("local-table-note").step()
            context {
              let mark=numbering("a",counter("local-table-note").get().first())
              [#super(emph(mark))#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(emph(item.value.mark)) #item.value.body])}
        }
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let graphical()={
    set figure(numbering:none)
    show figure:f=>context {
      let p=oni-parts(f)
      if p==none{f.body}else{p.body;p.title;p.note;p.footnotes}
    }
    slot("graphical-abstract")
  }
  if mode in ("figures-file","tables-file"){
    capture(combined(),source-only:true)
    if mode=="figures-file"{replay(image);part("figure-legends","Additional figure legends")}
    else{replay(table)}
  }else if mode=="graphical"{graphical()}
  else if mode=="supplement"{
    if meta.title!=""{block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if has("appendix"){print-supplement()}else{combined();part("figure-legends","Figure legends")}
    print-references()
  }else if mode=="title-page"{print-title()}
  else{
    print-title()
    if has-abstract or has-main{pagebreak(weak:true)}
    print-abstract();print-keywords()
    if has-main{pagebreak(weak:true)}
    capture(combined())
    part("data-availability","Data availability")
    part("acknowledgements","Acknowledgments",allow:named)
    part("funding","Funding",allow:named)
    part("author-contributions","Author contributions",allow:named)
    part("ethics-declaration","Ethics declaration")
    if named and has("competing-interests"){part("competing-interests","Conflict of interest")}
    else if get("conflict_status")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare no conflicts of interest.];parbreak()}
    part("ai-declaration","Declaration of AI and AI-assisted technologies in the writing process")
    print-references()
    context if query(<art-item>).any(m=>m.value.kind==image) or has("figure-legends"){
      pagebreak(weak:true);heading(numbering:none,if is-main{[Figure legends]}else{[Figures]})
      if is-main{replay(image,legends:true)}else{replay(image)}
      part("figure-legends","Additional figure legends")
    }
    if not is-main{
      context if query(<art-item>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
      if has("graphical-abstract"){heading(numbering:none)[Graphical abstract];graphical()}
      print-supplement()
    }else{
      if has("graphical-abstract"){[Graphical abstract is submitted separately.];parbreak()}
      if has("appendix"){oni-export-notice("Appendix material is submitted separately.", "附录需另交。", "附錄須另行提交。")}
    }
  }
}
