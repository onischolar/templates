#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])

  let mode = get("document_mode", default: "review-copy")
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let article-appendix = get("appendix_usage",default:"supplement")=="article"
  let lead=if get("line_spacing",default:"one-and-half")=="double"{15.6pt}else{8.7pt}

  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = ()
  let abs-parts = ()
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:if meta.title=="" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:lead,spacing:lead)
  set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if mode=="manuscript" and get("line_numbers",default:true)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.]) if article-appendix
  set math.equation(supplement:[Eqn]) if article-appendix
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:if article-appendix{"1"}else{"(1)"})
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  let save-art(f,where)=context{
    let p=oni-parts(f)
    if p!=none {
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<cob-artwork>])
      if where=="main" {block(width:100%,above:4pt,below:4pt,text(style:"italic",[#if article-appendix{[Fig.]}else{[Figure]} #n artwork is supplied separately. The legend appears at the end of the manuscript.]))}
    }
  }
  let artwork-body(x,where)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>save-art(f,where)
    x
  }
  let capture(body)={
    show figure.where(kind:image):f=>save-art(f,"capture")
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<cob-hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<cob-artwork>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none {block(width:100%,above:6pt,sticky:true,[#strong[#x.supplement #x.n. #if x.title!=none{x.title}]])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let numbered-piece(k,prefix,title) = if has(k) {
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>prefix+str(n))
    set math.equation(numbering:n=>prefix+str(n))
    set heading(numbering:none)
    part(k,title)
  }
  let app()=numbered-piece("appendix","A","Appendix")
  let supp()=if article-appendix{numbered-piece("supplementary-material","S","Supplementary material")}else{
    part("appendix","Supplementary material")
    part("supplementary-material","Supplementary material")
  }
  if mode=="figures" {
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<cob-hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    capture({slot("introduction");slot("results");slot("body");slot("discussion");slot("methods");slot("tables");slot("figures")})
    if article-appendix{capture(app())}
    artwork()
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    supp()
    let has-supp=if article-appendix{has("supplementary-material")}else{has("appendix") or has("supplementary-material")}
    if has-supp and has("bibliography") {
      heading(numbering:none)[Supplementary References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)
    } else if has-supp and has("bib_manual") {
      heading(numbering:none)[Supplementary References]
      slots.at("bib_manual",default:none)
    }
  } else {
  if not is-main or not false {
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=degrees.at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
            if a.at("corresponding",default:false) { super("*") }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        for a in authors{let adr=a.at("present_address",default:"");if adr not in ("",none){[*Present address (#a.name):* #adr];parbreak()}}
        let equal=authors.filter(a=>a.at("equal_contribution",default:false))
        if equal.len()>1{[*Equal contribution:* #equal.map(a=>a.name).join(", ",last:" and ") contributed equally to the work.];parbreak()}
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
      }
      field("short_title",[Short title:])
      field("word_count",[Text word count:])
      field("abstract_word_count",[Abstract word count:])
      if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if not is-title or false {
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  part("additional-language-abstract","Additional language abstract")
  part("summary-statement","Summary statement")
  part("symbols-abbreviations","List of Symbols and Abbreviations")
  let main-body()={
    part("introduction","Introduction")
    part("results","Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion","Discussion")
    part("methods","Materials and Methods")
  }
  if is-main{artwork-body(main-body(),"main")}else{main-body()}
  part("acknowledgements","Acknowledgments",allow:named)
  if named{
    if has("competing-interests"){part("competing-interests","Competing interests")}else if get("conflict_status",default:"statement")=="none"{heading(numbering:none)[Competing interests];[No competing interests declared.];parbreak()}
  }
  part("author-contributions","Author contributions",allow:named)
  if named{
    if has("funding"){part("funding","Funding")}else if get("funding_status",default:"statement")=="none"{heading(numbering:none)[Funding];[This research received no specific grant from any funding agency in the public, commercial or not-for-profit sectors.];parbreak()}
  }
  part(if named{"data-resource-availability"}else{"data-resource-availability-blind"},"Data and resource availability")
  part(if named{"ai-declaration"}else{"ai-declaration-blind"},"Use of AI tools")
  part(if named{"diversity-inclusion"}else{"diversity-inclusion-blind"},"Diversity and inclusion statement")
  if has("bibliography") {

    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)
  }
  if is-main{
    artwork-body({part("tables","Tables");slot("figures");if article-appendix{app()}},"main")
    if has("figure-legends"){part("figure-legends","Figure legends")}else{context{if query(<cob-artwork>).len()>0{heading(numbering:none)[Figure legends]}}}
    artwork(legends:true)
  }else{
    part("tables","Tables")
    part("figure-legends","Figure legends")
    part("figures","Figures")
    if article-appendix{app()}
  }
  if not is-main { supp() } else if mode == "manuscript" {
    if has("supplementary-material") or (not article-appendix and has("appendix")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied as a separate file.", "补充材料作为独立文件提交。", "補充材料須另行提交。")))
    }
  }
  }
  }
}
