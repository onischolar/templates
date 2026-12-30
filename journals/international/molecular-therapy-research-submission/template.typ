#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("competing-interests","competing-interests-blind"), ("consent","consent-blind"), ("data-availability","data-availability-blind"), ("ethics-statement","ethics-statement-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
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
  let print-body() = if filled(body-content) {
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
  set text(font: latin-serif, size:12pt, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt, justify:false, leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:if g("line_numbers", d:true) and mode in ("review-copy","submission") {n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show raw:set par.line(numbering:none)
  set footnote(numbering:"a")
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure(numbering:if supp {"S1"}else{"1"},gap:7pt)
  show figure: set par.line(numbering:none)
  show table: set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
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
      let cap=if x.n==none {none}else{[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}]}
      if x.n!=none{pdf.artifact([#metadata(none)#dest(k,x.n)])}
      if k==table{
        set par.line(numbering:none)
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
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
    if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
    if details and authors.len()>0 {
      block(authors.map(a => [
        #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        #if a in contacts{super[\*]}
      ]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1))#u])}
      for a in authors{field([Present address (#a.name):],a.at("present_address",default:""))}
      for a in contacts{
        if not filled(a.at("email",default:"")) {field([Correspondence should be addressed to],a.name)}
        let email=a.at("email",default:"")
        if filled(email){block(width:100%,[Correspondence should be addressed to #a.name (#link("mailto:"+email,email))])}
      }
      if named{field([Correspondence:],s("correspondence"))}
      if named{field([Correspondence address:],g("correspondence_address"))}
      if named{field([Telephone:],g("telephone"))}
      if named{field([Running title:],g("short_title"))}
      if named{field([Fax:],g("correspondence_fax"))}
      if named{field([Equal contribution:],s("equal-contribution"))}
      if named{field([Author note:],s("author-note"))}
      
    }
  }
  let abstract()={
    if has("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0 {field([Keywords:],meta.keywords_list.join("; "))}
    
  }
  let print-references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else{s("bib_manual")}
    }
  }
  if mode=="cover-letter"{
    if named{
      title-page()
      section("Cover letter","cover-letter")
      section("Declaration of interests","competing-interests")
    }
  }else if mode=="etoc"{
    section("","etoc-synopsis")
  }else if mode=="supplement"{
    if filled(meta.title){block(width:100%,below:12pt,sticky:true,strong[Supplementary material for #meta.title])}
    if authors.len()>0{block(authors.map(a=>a.name).join([, ]))}
    if has("appendix") or has("supporting-information"){
      section("Supplementary material","appendix");section("Supporting information","supporting-information")
    }
    if has("appendix") or has("supporting-information") {print-references()}
  }else if mode=="graphical-abstract"{
    if has("graphical-abstract"){
      show figure:f=>f.body
      s("graphical-abstract")
    }
    section("Graphical summary","graphical-summary")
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
      show table:it=>if main{pdf.artifact([#metadata((origin:none,kind:table,n:none,numbering:none,supplement:[Table],body:it,title:none,translated:none,note:none,footnotes:none))<journal-deferred>])}else{it}
      body-section("Introduction","introduction")
      body-section("Results","results")
      print-body()
      body-section("Discussion","discussion")
      body-section("Materials and methods","methods")
      section("Data availability","data-availability")
      section("Acknowledgments","acknowledgements")
      if named { section("Funding","funding") }
      if named { section("Author contributions","author-contributions") }
      section("Ethics statement","ethics-statement")
      section("Consent","consent")
      section("Declaration of interests","competing-interests")
      print-references()
      if has("tables"){s("tables")}
      if not main and has("figure-legends"){section("Figure legends","figure-legends")}
      if has("figures"){s("figures")}
    }
    if main{deferred(table)}
    if main{deferred(image)}
    if not main{section("Supplementary material","appendix");section("Supporting information","supporting-information")} else if mode == "submission" {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material is supplied separately.", "补充材料另行提交。", "補充材料另行提交。")))
    }
      if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information is supplied separately.", "支持材料另行提交。", "支援材料另行提交。")))
    }
    }
    if main and (has("graphical-summary") or has("graphical-abstract")){block(text(style:"italic")[Graphical summary is supplied separately.])}
    if main and has("etoc-synopsis"){block(text(style:"italic")[eTOC synopsis is supplied separately.])}
    if not main{section("Graphical summary","graphical-summary");if has("graphical-abstract"){s("graphical-abstract")}}
    if not main and named and has("cover-letter"){pagebreak(weak:true);section("Cover letter","cover-letter")}
    if not main and has("etoc-synopsis"){pagebreak(weak:true);section("eTOC synopsis","etoc-synopsis")}
  }
}
