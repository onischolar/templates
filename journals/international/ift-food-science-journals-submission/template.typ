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
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics","competing-interests") {k+"-blind"} else {k}, default: none)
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
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:if k in ("introduction","methods","results","discussion","conclusion") {"1.1"}else{none},title) }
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
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  show:if is-main{oni-figures}else{body=>body}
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
  let display-data(f)=context {
    let p=oni-parts(f)
    if p==none{f;return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ift-display>])
    block(width:100%,above:3pt,below:3pt)[#f.supplement #n follows the references.]
  }
  let raw-table(t)=pdf.artifact([
    #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<ift-display>
    #block(above:3pt)[Unnumbered table follows the references.]
  ])
  show footnote.entry:e=>context if not is-main or not query(<ift-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context {
    let start=here()
    counter("ift-table-note").update(0)
    {
      show footnote:f=>{
        counter("ift-table-note").step()
        context{
          let mark=numbering("a",counter("ift-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ift-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<ift-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let export-displays(kind)=context {
    let items=query(<ift-display>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()==0{return}
    set par.line(numbering:none)
    for p in items{
      pagebreak(weak:true)
      let cap=if p.n!=none{block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#p.supplement #p.n. #p.title])}else{p.title}
      if kind==table{cap;table-body(p.body)}else{p.body;cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let appendix()=if has("appendix"){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body!=[Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let content=slot("appendix")
    let nodes=content.fields().at("children",default:(content,))
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:0)==1){heading[Appendix]}
    content
  }
  let collect-raw(k)= {
    if has(k){slot(k);parbreak()}
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("supporting-information","Supporting information")
    part("appendix","Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "cover-letter" {
    if meta.title!=""{block(below:12pt,strong(meta.title))}
    if named{part("cover-letter","Cover letter")}
  } else if mode == "figures-file" {
    part("figures","Figures")
  } else if mode == "tables-file" {
    part("tables","Tables")
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
          if is-main and a.at("email",default:"") not in ("",none){[ (#a.email)]}
        }
      })
      for (i,u) in all-units.enumerate() {
        [#super(str(i+1)) #u];parbreak()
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
      field("correspondence_address","Correspondence address:")
      field("present_address","Present address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {
  if is-main and named and (has("abstract") or has("body") or has("introduction") or has("methods") or has("results") or has("discussion") or has("conclusion")) {
    pagebreak(weak:true)
  }
  if get("contents",default:false){outline(title:[Table of Contents],depth:1);pagebreak(weak:true)}
  {
  show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display follows the references.") if is-main
  show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main{display-data(f)}else{f}
  show table:t=>if is-main{raw-table(t)}else{t}
  if has("abstract") {
    if is-main{[*ABSTRACT:* #slot("abstract")];parbreak()}else{heading(numbering:none)[Abstract];slot("abstract");parbreak()}
  }
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}
  part("practical-application", "Practical Application")
  if not is-main{part("notations", "Notations")}
  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if is-main{part("notations", "Nomenclature")}
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("funding", "Funding")}
  part("ethics", "Ethical approval")
  if get("conflict_status",default:"statement")=="none"{
    heading(numbering:none)[Conflicts of Interest]
    [The authors declare no conflicts of interest.]
  }else if named or is-main{part("competing-interests", "Conflicts of Interest")}
  if named and not is-main {part("author-contributions", "Author contributions")}
  if named and is-main and has("author-contributions"){block(width:100%,above:6pt)[Author contributions are supplied in the submission form.]}
  part("data-availability", "Data availability statement")
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  if is-main{
    collect-raw("tables")
    collect-raw("figures")
  }else{
    part("tables", "Tables")
    if has("figures") {pagebreak(weak:true);part("figures", "Figures")}
  }
  if not is-main{part("figure-legends", "Figure legends")}
  if is-main{appendix()}else{part("appendix","Appendix")}
  if not is-main {part("supporting-information","Supporting information")} else if mode == "manuscript" {
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information is supplied separately.", "补充材料另行提交。", "補充材料另行提交。")))
    }
  }
  }
  if is-main{export-displays(table);export-displays(image);part("figure-legends","Figure legends")}
  }
  }
}
