#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en,cn,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}
    else if meta.at("lang_code",default:"en")=="zh"{cn}
    else{en}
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
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(if (meta.is_blind) and k in ("data-availability", "ethics",) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "manuscript")
  let open = get("journal_variant",default:"jamia")=="open"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title, allow:true) = if allow and has(k) {
      let content = slot(k)
      if not content.at("children",default:(content,)).any(el=>el.func()==heading and el.at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
  }
  let field(k, title) = if get(k,default:"") not in ("",none,[]) {
    [#strong(title) #get(k,default:"")]
    parbreak()
  }
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let table-groups(c,artwork:false)=if c in (none,[],[ ]) {()} else {
    let out=c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if artwork and artwork-node(el){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)})
    out.filter(c=>c!=[])
  }
  let table-refs(c)=if c.func()==ref {(c.target,)}
    else if c.has("children") {c.children.map(table-refs).flatten()}
    else if c.has("body") {table-refs(c.body)}
    else if c.has("child") {table-refs(c.child)}
    else {()}
  let place-tables(body)=context {
    let chunks=table-groups(slot("tables"),artwork:true)
    let paras=table-groups(body)
    let located=query(<inline-table-position>).map(m=>m.value)
    let first=chunks.enumerate().map(((i,c))=>paras.position(p=>located.any(m=>m.index==i and m.target in table-refs(p) and located.filter(v=>v.target==m.target).len()==1)))
    let put(i)={
      show figure.where(kind:table):f=>context{
        if f.has("label") {pdf.artifact([#metadata((index:i,target:f.label))<inline-table-position>])}
        f
      }
      chunks.at(i)
      parbreak()
    }
    for (i,paragraph) in paras.enumerate() {
      paragraph
      parbreak()
      for j in range(chunks.len()).filter(j=>first.at(j)==i) {put(j)}
    }
    for j in range(chunks.len()).filter(j=>first.at(j)==none) {put(j)}
  }
  let abs-parts = (("abstract-objective", if open {"Objectives"} else {"Objective"}), ("abstract-materials-methods", "Materials and Methods"), ("abstract-results", "Results"), ("abstract-discussion", "Discussion"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:1): it=>{set text(weight:"bold"); upper(it)}
  show heading.where(level:3).or(heading.where(level:6)):set text(weight:"regular",style:"normal")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(n)=label("jamia-legend-"+str(n))
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alts:meaningful-alt(p.body,p.title)))<jamia-deferred>])
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [#f.supplement #numbering(f.numbering,n): Not included in this submission — upload the original image file separately, or choose Export mode → Separate figures.]))
  }
  show ref:r=>context {
    let x=r.element
    if x!=none and x.func()==figure and x.kind==image and query(<jamia-deferred>).any(m=>m.value.origin==x.location()){
      let name=if r.supplement==auto{x.supplement}else{r.supplement}
      link(dest(fnum(x)),[#if name!=none{[#name ]}#numbering(x.numbering,fnum(x))])
    }else{r}
  }
  let deferred()=context {
    let items=query(<jamia-deferred>).map(m=>m.value)
    if items.len()>0 or has("figure-legends"){
      heading(numbering:none)[Figure legends]
      if has("figure-legends"){slot("figure-legends");parbreak()}
    }
    for x in items{
      pdf.artifact([#metadata(none)#dest(x.n)])
      block(width:100%,below:6pt,sticky:true,[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}])
      alt-line(x.alts)
      if x.body.func()==grid {
        show image: none
        show figure.where(kind:"oni-subfigure"):set figure(alt:"Legend for separately uploaded panel")
        x.body
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let artwork-file(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,quote,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure:f=>context {
        if f.kind!=kind{return pdf.artifact([#metadata(none)])}
        let p=oni-parts(f)
        if p!=none {pdf.artifact([#metadata((body:p.body,title:p.title,number:p.number,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])}
      }
      show table:t=>context if kind==table{pdf.artifact([#metadata((body:t,title:none,number:none,translated:none,note:none,footnotes:[]))<alt-art>])}
      for k in ("abstract","abstract-objective","abstract-materials-methods","abstract-results","abstract-discussion","abstract-conclusion","background-significance","introduction","objective","methods","results","body","discussion","conclusion","tables","figures","figure-legends",) {if (kind==table or k not in ("tables","figure-legends")) {slots.at(k,default:[])}}
    }
    context for (i,p) in query(<alt-art>).map(x=>x.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      if kind==table and p.title!=none {block(width:100%,sticky:true,below:5pt)[#p.number. #p.title]}
      if kind==table{p.body}else{align(center,p.body);block(width:100%,[#p.number. #p.title]);alt-line(meaningful-alt(p.body,p.title))}
      if p.translated!=none {p.translated}
      if p.note!=none {p.note}
      p.footnotes
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "figures-file" {
    artwork-file(image)
  } else if mode == "tables-file" {
    artwork-file(table)
  } else if mode == "graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none,header:none,footer:none)
    show figure: it=>it.body
    slot("graphical-abstract")
  } else if mode == "cover-letter" {
    part("cover-letter","Cover letter",allow:named)
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):set text(weight:"bold")
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    part("appendix","Supplementary material")
    if has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
    }
  } else {
  {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=str(get("author_degrees",default:"")).split(";").at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
            if a.at("corresponding",default:false) { super("*") }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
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
        for (k,l) in (("correspondence_address",[Correspondence address:]),("correspondence_phone",[Telephone:])){field(k,l)}
        if has("correspondence"){slot("correspondence");parbreak()}
        for (k,l) in (("short_title",[Short title:]),("word_count",[Text word count:]),("abstract_word_count",[Abstract word count:])){field(k,l)}
      }
      if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  }
  if mode!="title-page" {
  if is-main and (has-abstract or ("body","introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)) and meta.title!="" {pagebreak(weak:true)}
  {
  show figure.where(kind:image):set figure(alt:"Legend for a separately supplied figure") if is-main
  show figure.where(kind:image):it=>if is-main{record(it)}else{it}
  if has-abstract {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts.filter(p=>has(p.first())) { [#strong(title) #slot(key)]; parbreak() }
  }
  if open or has("lay-summary"){part("lay-summary","Lay Summary")}
  place-tables({
    for (k,l) in (("background-significance","Background and Significance"),("introduction","Introduction"),("objective",if open{"Objectives"}else{"Objective"}),("methods","Materials and Methods"),("results","Results")){part(k,l)}
    if has("body"){slot("body");parbreak()}
    part("discussion","Discussion")
    part("conclusion","Conclusion")
  })
  for (k,l) in (("author-contributions","Author contributions"),("funding","Funding"),("competing-interests","Competing interests")){part(k,l,allow:named)}
  part("data-availability","Availability of data and materials")
  part("acknowledgements","Acknowledgments",allow:named)
  for (k,l) in (("ethics","Ethics approval and consent to participate"),("ai-disclosure","Declaration of AI use")) {part(k,l)}
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  if not is-main {part("figure-legends","Figure legends")}
  if has("figures"){slot("figures")}
  }
  if is-main {
    deferred()
    part("appendix","Appendix (for review only)")
    if has("graphical-abstract") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Graphical abstract: Submit this separately. Select “Graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。")))
    }
    if named and has("cover-letter") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Cover letter: Submit this separately. Select “Cover letter” under Export file to create it.", "投稿信需另交。请在“导出文件”中选择“投稿信”生成文件。", "投稿信須另行提交。請在「匯出檔案」中選擇「投稿信」產生檔案。")))
    }
  } else {
    part("appendix","Supplementary material")
    if has("graphical-abstract") {part("graphical-abstract","Graphical abstract")}
    if named and has("cover-letter") {part("cover-letter","Cover letter")}
  }
  }
  }
}
