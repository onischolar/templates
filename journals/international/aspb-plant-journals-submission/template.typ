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
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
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
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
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
  set par(first-line-indent:0pt,leading:8.7pt,spacing:11.7pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:17.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:11.7pt,below:11.7pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:14pt,gap:5pt)
  let display-destination(kind)=if kind==table {[is included after the figure legends at the end of this manuscript.]} else {[is supplied separately. Choose Export file → Separate figure proof.]}
  let art-data(f,source-only:false)=context {
    let p=oni-parts(f)
    if p==none {if not source-only {f};return}
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<display-item>])
    if not source-only {block(width:100%,above:6pt,below:6pt)[#f.supplement #n #display-destination(f.kind)]}
  }
  let raw-table(t,source-only:false)=pdf.artifact([
    #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<display-item>
    #if not source-only {block(above:6pt)[Unnumbered table #display-destination(table)]}
  ])
  let display-output(kind,legend:false,fresh:false)=context {
    let items=query(<display-item>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()==0 {return}
    set par(first-line-indent:0pt)
    set par.line(numbering:none)
    if fresh {pagebreak(weak:true)}
    if legend and (not is-main or not has("figure-legends")) {heading(numbering:none)[Figure legends]}
    for (i,p) in items.enumerate() {
      if not legend and i>0 {pagebreak(weak:true)}
      let cap=if p.n!=none {block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#p.supplement #p.n. #p.title])} else {p.title}
      if kind==table {cap;p.body}
      else {
        if not legend {align(center,p.body)}
        cap
        alt-line(meaningful-alt(p.body,p.title))
      }
      if p.translated!=none {block(p.translated)}
      if p.note!=none {block(p.note)}
      p.footnotes
    }
  }
  let source-displays(kind,legend:false)={
    set footnote.entry(separator:none)
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<display-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if f.kind==kind {art-data(f,source-only:true)}
      show table:t=>if kind==table {raw-table(t,source-only:true)}
      for k in ("abstract","introduction","methods","results","body","discussion","conclusion","acknowledgements","author-contributions","accession-numbers","supplement-list","funding","competing-interests","data-availability","figure-legends","figures","tables") {
        if named or k not in ("acknowledgements","author-contributions","funding","competing-interests") {slot(k)}
      }
    })
    display-output(kind,legend:legend)
    if legend and has("figure-legends") {part("figure-legends","Additional figure legends")}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file","legends-file") or not query(<display-note>).any(m=>m.value==e.note.location()) {e}
  let manuscript-content(doc)={
    show figure.where(kind:image):set figure(alt:"Legend for separately supplied figure.")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>art-data(f)
    show table:t=>raw-table(t)
    doc
  }
  if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    part("supporting-information","Supporting information")
    part("appendix","Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:9.7pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    source-displays(image)
  } else if mode == "tables-file" {
    source-displays(table)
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
      field("journal_name","Journal:")
      field("article_type","Article type:")
      if get("material_distribution")!="" {
        let tpc=lower(get("journal_name")) in ("plant cell","the plant cell")
        let url=if tpc{"https://academic.oup.com/plcell/pages/author-guidelines"}else{"https://academic.oup.com/plphys/pages/author-guidelines"}
        let declaration=[The author(s) responsible for distribution of materials integral to the findings presented in this article in accordance with the policy described in the Author guidelines (#link(url)) is (are): #get("material_distribution").]
        if tpc{footnote(numbering:n=>[],declaration);counter(footnote).update(0);parbreak()}else{declaration;parbreak()}
      }
      field("present_address","Present address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {
  let main-content()={
  if has("abstract") {
    heading(numbering:none)[Abstract]
    if has("abstract") {slot("abstract");parbreak()}
  }
  if meta.keywords_list.len()>0 {[#strong("Keywords:") #meta.keywords_list.join(", ")];parbreak()}

  part("introduction","Introduction")
  part("methods","Materials and Methods")
  part("results","Results")
  if has("body") {
    slot("body")
    parbreak()
  }
  part("discussion","Discussion")
  part("conclusion","Conclusions")
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("author-contributions", "Author contributions")}
  part("accession-numbers", "Accession numbers")
  part("supplement-list", "Supporting information")
  if named {part("funding", "Funding")}
  if named {part("competing-interests", "Conflicts of interest")}
  part("data-availability", "Data availability statement")
  }
  if is-main{manuscript-content(main-content())}else{main-content()}
  if has("bibliography") or has("bib_manual") {
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:9.7pt)}
    else{slot("bib_manual")}
  }

  let art-slots()={
    part("figure-legends", "Figure legends")
    part("figures", "Figures")
    part("tables", "Tables")
  }
  if is-main{
    manuscript-content({part("figures", "Figures");part("tables", "Tables")})
  }else{art-slots()}
  if has("appendix") and not is-main {part("appendix","Appendix")} else if mode == "manuscript" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supporting material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))
    }
  }
  if not is-main {part("supporting-information","Supporting information")} else if mode == "manuscript" {
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")))
    }
  }
  }
  }
  if is-main {
    if has("figure-legends"){pagebreak(weak:true);manuscript-content(part("figure-legends","Figure legends"))}
    display-output(image,legend:true,fresh:not has("figure-legends"))
    display-output(table,fresh:true)
  }
}
