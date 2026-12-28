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
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(
    if meta.is_blind and k in ("competing-interests", "data-availability",) { k+"-blind" } else { k },
    default: none,
  )
  let filled(x) = x not in (none, "", [], [ ])
  let has(k) = filled(s(k))
  let mode = g("document_mode", d: "review-copy")
  let supp = mode == "supplement"
  let main = mode == "submission"
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let aff(a) = a.affiliation_list.map(u => if filled(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(filled).dedup()
  let units = authors.map(aff).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let field(title, value) = if filled(value) {
    block(width:100%, [#strong(title) #value])
  }
  let section(title, key) = if has(key) {
    let value = s(key)
    if title != "" {
      let children = value.fields().at("children", default: (value,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering:none, title)
      }
    }
    value
    parbreak()
  }
  // Named sections and matching body headings share one heading; preserve both contents.
  let heading-key(h) = {
    let name = lower(h.body.at("text", default: ""))
    if name in ("introduction", "background") {"introduction"}
    else if name in ("method", "methods", "materials and methods", "patients and methods", "materials and method", "experimental procedures") {"methods"}
    else if name in ("result", "results") {"results"}
    else if name in ("discussion",) {"discussion"}
    else if name in ("conclusion", "conclusions") {"conclusions"}
    else {none}
  }
  let body-content = s("body")
  let body-headings = if filled(body-content) {body-content.fields().at("children", default:(body-content,)).filter(x=>x.func()==heading and x.fields().at("depth",default:0)==1)}else{()}
  let body-has(key) = body-headings.any(h=>heading-key(h)==key)
  let body-section(title,key) = if not body-has(key) {section(title,key)}
  let endnote-mark = f => context {
    let n = counter(footnote).at(f.location()).first()
    [#super(link(label("jlr-endnote-"+str(n)),str(n)))#metadata((origin:f.location(),number:n,body:f.body))<jlr-endnote-record>]
  }
  show footnote.entry: f=>context {
    let origin=f.note.location()
    if not query(<jlr-endnote-record>).any(x=>x.value.origin==origin){f}
  }
  let print-endnotes() = context {
    let notes=query(<jlr-endnote-record>).map(x=>x.value).dedup()
    if notes.len()>0 {
      heading(numbering:none)[Footnotes to text]
      for note in notes {
        block(width:100%,[#metadata(none)#label("jlr-endnote-"+str(note.number))#super(str(note.number)) #note.body])
      }
    }
  }
  let print-body() = if filled(body-content) {
    show footnote: endnote-mark
    show heading.where(level:1): h=>context {
      h
      let key=heading-key(h)
      if key!=none and has(key) {
        let seen=counter("named-section-"+key)
        if seen.get().first()==0 {seen.step();s(key);parbreak()}
      }
    }
    body-content
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering:"1", number-align: bottom+right)
  set text(font: ("Times New Roman",)+latin-serif, size:11pt, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt, justify:false, leading:14.3pt,spacing:14.3pt)
  
  
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:21.3pt,below:14.3pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:false)
  set figure(numbering:if supp {"S1"}else{"1"},gap:7pt)
  show figure: set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[supplemental Figure]) if supp
  show figure.where(kind:table):set figure(supplement:[supplemental Table]) if supp
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set block(width:100%,sticky:true,below:4pt)
  show figure.caption:set align(left)
  set math.equation(numbering:if supp {"(S1)"}else{"(1)"},number-align:right)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("deferred-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-deferred>])
    if main and f.kind == image {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [#f.supplement #numbering(f.numbering,n): Not included in this submission — upload the original image file separately.]))
    }

  }
  show ref:r=>context {
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table) and query(<journal-deferred>).any(m=>m.value.origin==x.location()){
      let name=if r.supplement==auto{x.supplement}else{r.supplement}
      link(dest(x.kind,fnum(x)),[#if name!=none{[#name ]}#numbering(x.numbering,fnum(x))])
    }else{r}
  }
  let deferred(k, images:false)=context {
    let items=query(<journal-deferred>).map(m=>m.value).filter(m=>m.kind==k)
    if k==image and not images and (items.len()>0 or has("figure-legends")) {
      heading(numbering:none)[Figure legends]
      if has("figure-legends"){s("figure-legends");parbreak()}
    }
    for x in items{
      if k==table or images {pagebreak(weak:true)}
      let cap=[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}]
      pdf.artifact([#metadata(none)#dest(k,x.n)])
      if k==table{
        block(width:100%,below:6pt,sticky:true,cap)
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,cap)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let title-page(details:true) = {
    if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:11pt,weight:"bold",meta.title))}
    if details and authors.len()>0 {
      block(authors.map(a => [
        #a.name#if units.len()>1 and aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        #if a in contacts{super[\*]}
      ]).join([, ]))
      for (i,u) in units.enumerate(){block([#if units.len()>1{super(str(i+1))}#u])}
      for a in contacts{
        field([Corresponding author:],a.name)
        let email=a.at("email",default:"")
        if filled(email){field([Email:],link("mailto:"+email,email))}
      }
      if named{field([Correspondence:],s("correspondence"))}
      if named{field([Correspondence address:],g("correspondence_address"))}
      if named{field([Telephone:],g("telephone"))}
      if named{field([Running title:],g("short_title"))}
      if named{field([Word count:],g("word_count"))}
      if named{field([Equal contribution:],s("equal-contribution"))}
      if named{field([Author note:],s("author-note"))}
      if has("abbreviations"){field([Abbreviations:],s("abbreviations"))}
    }
  }
  let abstract()={
    if has("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    
  }
  let print-references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:11pt,leading:14.3pt,entry-spacing:14.3pt)}
      else{s("bib_manual")}
    }
  }
  if mode=="supplement"{
    if filled(meta.title){block(width:100%,below:12pt,sticky:true,strong[Supplementary material for #meta.title])}
    if authors.len()>0{block(authors.map(a=>a.name).join([, ]))}
    if has("appendix") or has("supporting-information"){
      {
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        section("Supplementary material","appendix")
        section("Supporting information","supporting-information")
      }
      deferred(image,images:true)
      deferred(table)
    }
  }else if mode=="graphical-abstract"{
    title-page(details:false)
    if authors.len()>0{block(authors.map(a=>[#a.name#if a in contacts{super[\*]}]).join([, ]))}
    show image: set image(width:130mm,height:50mm,fit:"contain")
    section("Graphical summary","graphical-summary")
    if has("graphical-abstract"){s("graphical-abstract")}
  }else{
    title-page()
    if filled(meta.title) and (has("abstract") or has("body")){pagebreak(weak:true)}
    abstract()
    if has("abstract") and has("body"){pagebreak(weak:true)}
    {
      show figure.where(kind:image):set figure(alt:"Figure legend in the manuscript; source image supplied separately.") if main
      show figure.where(kind:table):set figure(alt:"Table after the references.") if main
      show figure.where(kind:image):it=>if main{record(it)}else{it}
      show figure.where(kind:table):it=>if main{record(it)}else{it}
      body-section("Introduction","introduction")
      body-section("Materials and Methods","methods")
      body-section("Results","results")
      print-body()
      body-section("Discussion","discussion")
      section("Data availability","data-availability")
      section("Acknowledgments","acknowledgements")
      if named { section("Author contributions","author-contributions") }
      if named { section("Funding","funding") }
      section("Conflict of interest","competing-interests")
      print-references()
      print-endnotes()
      section("Additional text notes","text-notes")
      if has("tables"){s("tables")}
      if not main and has("figure-legends"){section("Figure legends","figure-legends")}
      if has("figures"){s("figures")}
    }
    if main{deferred(table)}
    if main{deferred(image)}
    if main {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("graphical-summary", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Graphical summary: Submit this separately. Select “Separate graphical abstract” under Export file to create it.", "图文概要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。", "圖文概要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。")))
      }
      if slots.at("graphical-abstract", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Graphical abstract: Submit this separately. Select “Separate graphical abstract” under Export file to create it.", "图文摘要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。", "圖文摘要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。")))
      }
    }
    if not main{{
        show figure.where(kind:image):record
        show figure.where(kind:table):record
        section("Supplementary material","appendix")
        section("Supporting information","supporting-information")
      }
      deferred(image,images:true)
      deferred(table)}
    if not main{section("Graphical summary","graphical-summary");if has("graphical-abstract"){s("graphical-abstract")}}
  }
}
