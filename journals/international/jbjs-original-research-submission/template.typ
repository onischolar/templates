#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots=if meta.is_blind{
    let review-slots=slots
    let _=review-slots.remove("ethics-statement",default:none)
    if "anonymous-ethics-statement" in slots{review-slots.insert("ethics-statement",slots.at("anonymous-ethics-statement"))}
    review-slots
  }else{slots}
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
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
  let abstract-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"), ("abstract-level-of-evidence", "Level of Evidence"), ("abstract-clinical-relevance", "Clinical Relevance"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: (("Times New Roman",)+latin-serif), size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show selector(heading.where(level: 3)).or(heading.where(level: 5)): set text(weight: "regular", style: "italic")
  show selector(heading.where(level: 4)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show selector(raw).or(figure,footnote.entry): set par.line(numbering: none)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 12pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => str(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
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
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      part("institution-where-work-performed","Institution where work performed")
    }
  }
  let print-keywords()=if meta.keywords_list.len()>0{
    [*Keywords:* #meta.keywords_list.join("; ")]
    parbreak()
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
  let print-references(fresh:false)=if has("bibliography") or has("bib_manual"){
    if fresh {pagebreak(weak:true)}
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:16.6pt)}
    else{slot("bib_manual")}
  }
  let print-supplement()=if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let nodes=slot("appendix").at("children",default:(slot("appendix"),))
    let letter=0
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading[Appendix]}
    for x in nodes{
      if x.func()==heading and x.depth==1{
        letter+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      set figure(numbering:n=>numbering("A.1",calc.max(letter,1),n))
      set math.equation(numbering:n=>[(#numbering("A.1",calc.max(letter,1),n))])
      x
    }
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and methods]),("results",[Results]),("discussion",[Discussion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      if l in ("discussion and conclusions","discussion and conclusion"){return ("discussion",)}
      let alias=(background:"introduction",introduction:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion")
      let k=alias.at(l,default:none)
      if k==none{()}else{(k,)}
    }
    let body=slot("body")
    let (groups,group)=((),(head:none,items:()))
    for n in if has("body"){body.at("children",default:(body,))}else{()}{
      if n.func()==heading and n.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:n,items:())
      }else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for (gi,g) in groups.enumerate(){
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and has(k){heading(l);slot(k);parbreak();emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(k){slot(k);parbreak()}}
      g.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and has(k){heading(l);slot(k);parbreak();emitted.push(k)}}
  }
  let manuscript-body(include-slots:true)={
    sections()
    part("acknowledgements","Acknowledgments",allow:named)
    let ai-ack = if named {"ai-acknowledgments"}else{"ai-acknowledgments-blind"}
    if has(ai-ack) {
      if not named or not has("acknowledgements") {heading(numbering:none)[Acknowledgments]}
      slot(ai-ack);parbreak()
    }
    part("funding","Funding",allow:named)
    part("ethics-statement","Ethics statement")
    part("competing-interests","Conflict of interest",allow:named)
    if include-slots{for k in ("tables","figures"){if has(k){slot(k);parbreak()}}}
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<proof-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately.])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<proof-art>
      #if not source-only{block(width:100%,above:6pt,[Unnumbered table is supplied separately.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-source-note>])}
      content
    }else{content}
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<proof-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<proof-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if item.n!=none or item.title!=none{block(width:100%,sticky:kind==table,above:5pt,below:5pt,[#if item.n!=none{[#item.supplement #item.n. ]}#item.title])}
      if kind==table{cap}
      if not legends{if kind==image{align(center,item.body)}else{item.body}}
      if kind==image{cap}
      for c in (item.translated,item.note){if c!=none{block(width:100%,c)}}
      item.footnotes
      parbreak()
    }
  }
  if mode in ("figures-file","tables-file"){
    capture({print-abstract();manuscript-body()},source-only:true)
    replay(if mode=="tables-file"{table}else{image})
    if mode=="figures-file"{part("figure-legends","Figure legends")}
  }else if mode=="supplement"{
    if meta.title!=""{block(below:12pt,text(size:12pt,weight:"bold",meta.title))}
    print-supplement()
    print-references()
  }else if mode=="title-page"{print-title()}
  else{
    print-title(details: not is-main or named)
    if not is-main and (meta.title!="" or author-list.len()>0) and (has-abstract or has-main){pagebreak(weak:true)}
    if is-main{capture(print-abstract())}else{print-abstract()}
    print-keywords()
    if has-abstract and has-main{pagebreak(weak:true)}
    if is-main{capture(manuscript-body())}else{manuscript-body(include-slots:false)}
    print-references(fresh:true)
    if is-main{
      context if query(<proof-art>).any(m=>m.value.kind==image) or has("figure-legends"){
        pagebreak(weak:true)
        heading[Figure legends]
        replay(image,legends:true)
        if has("figure-legends"){slot("figure-legends")}
      }
      if has("appendix"){block(width:100%,above:8pt)[Appendix is supplied separately.]}
    }else{
      part("tables","Tables",fresh:true)
      part("figure-legends","Figure legends",fresh:true)
      part("figures","Figures",fresh:true)
      print-supplement()
    }
  }
}
