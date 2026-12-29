#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),("open-research","anonymous-open-research")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"review-copy")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let monograph=lower(str(get("journal_name")))=="ecological monographs" and lower(str(get("article_type")))=="monograph"
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title,required:false) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    } else if required {heading(numbering:none,title)}
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:if meta.title=="" {"Untitled manuscript"} else {meta.title}, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align: bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true) and mode=="review-copy"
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
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(clearance:14pt,gap:15.6pt)
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<esa-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<esa-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<fig-export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<esa-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{pagebreak(weak:true);heading(numbering:none)[Figure captions]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or is-main){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:6pt,cap)}
        x.body
      }else{
        if not legends{align(center,x.body)}
        if images-only{if x.n!=none{block(width:100%,align(center,[Figure #x.n]))}}
        else if cap!=none{block(width:100%,above:15.6pt,cap)}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }
  let support()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    if has("author-biosketch") and named{
      heading(numbering:none)[Appendix S1: Author biosketch]
      slot("author-biosketch")
      if has("appendix") or has("supporting-information"){pagebreak(weak:true)}
    }
    if has("appendix"){
      let body=slot("appendix")
      let nodes=body.fields().at("children",default:(body,))
      counter(heading).update(if named and has("author-biosketch"){1}else{0})
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:(..ns)=>{let v=ns.pos();if v.len()==1{[Appendix S#v.first().]}else{[Section S#v.last().]}},supplement:[Appendix])
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
      if not nodes.any(n=>n.func()==heading and n.fields().at("depth",default:0)==1){heading[Supplementary details]}
      body
      parbreak()
    }
    if has("supporting-information"){
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      part("supporting-information","Supporting information")
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context {
    if not query(<fig-export-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    field("journal_name","Journal:")
    if named and authors.len()>0{block(authors.map(a=>a.name).join(", "))}
    support()
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode in ("figures-file","tables-file") {
    capture-art({for k in ("abstract","abstract-translated","introduction","methods","results","body","discussion","conclusion","acknowledgements","author-contributions","competing-interests","funding","data-availability","boxes","tables","figure-legends","figures"){slot(k)}},source-only:true)
    deferred(if mode=="tables-file"{table}else{image},images-only:mode=="figures-file")
  } else {
  field("journal_name","Journal:")
  field("article_type","Article type:")
  field("subject_track","Subject track:")
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold")[#meta.title#if named and monograph and has("author-biosketch"){footnote[An author biosketch is provided in Appendix S1.]}])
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
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  part("open-research", "Open Research statement",required:is-main)
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}
  if has("abstract") or has("body") {pagebreak(weak:true)}
  if not is-title {
  let manuscript-content()={
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if is-main and get("line_numbers",default:true)
  if has("abstract") {
    heading(numbering:none)[Abstract]
    if has("abstract") {slot("abstract");parbreak()}
  }

  part("abstract-translated","Translated abstract")
  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if named {part("acknowledgements", "Acknowledgements",required:is-main)}
  if named and is-main{part("funding","Funding")}
  if named {part("author-contributions", "Author contributions")}
  if named {
    if has("competing-interests"){part("competing-interests","Conflicts of interest")}
    else if is-main or get("no_competing_interests",default:false){heading(numbering:none)[Conflicts of interest];if get("no_competing_interests",default:false){[The authors declare no conflicts of interest.]}}
  }
  if named and not is-main {part("funding", "Funding")}
  part("data-availability", "Data availability statement")
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  set par.line(numbering:none) if is-main
  part("boxes", "Boxes")
  if has("tables") {if is-main{slot("tables")}else{pagebreak(weak:true);show figure.where(kind:table):it=>{pagebreak(weak:true);it};slot("tables")}}
  part("figure-legends", "Figure legends")
  if has("figures") {
    if not is-main{pagebreak(weak:true)}
    if is-main {slot("figures")}else{show figure.where(kind:image):it=>{pagebreak(weak:true);it};slot("figures")}
  }
  }
  if is-main{capture-art(manuscript-content());deferred(table);deferred(image,legends:true)}else{manuscript-content()}
  if not is-main {support()} else if mode == "manuscript" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix is supplied as separate supporting information.", "附录作为独立补充材料提交。", "附錄另作獨立補充材料提交。")))
    }
  }
  if mode == "manuscript" {
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information is supplied separately.", "支持材料另行提交。", "支援材料另行提交。")))
    }
  }
  }
  }
}
