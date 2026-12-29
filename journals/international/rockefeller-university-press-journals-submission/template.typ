#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let journal = g("journal", d: "Journal of Cell Biology")
  let jgp = journal == "Journal of General Physiology"
  let s(k) = {
    let alias = ( "etoc-synopsis": "summary", "competing-interests": "conflict-of-interest", "ethics-statement": "ethical-statement", "supporting-information": "supplementary" ).at(k,default:none)
    let primary=slots.at(if (meta.is_blind) and k in ("consent", "data-availability", "ethics-statement",) {k+"-blind"} else {k},default:none)
    let old=if alias!=none and not ((meta.is_blind) and k in ("consent", "data-availability", "ethics-statement",)){slots.at(alias,default:none)}else{none}
    if old==none{primary}else if primary==none{old}else{[#old#parbreak()#primary]}
  }
  let filled(x) = x not in (none, "", [], [ ])
  let has(k) = filled(s(k))
  let mode = g("document_mode", d: "review-copy")
  let supp = mode == "supplement"
  let main = mode == "submission"
  let defer = main and not jgp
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
  let supplement-summary() = if has("supplement-summary") {
    heading(level:2,numbering:none)[Online Supplemental Material]
    s("supplement-summary")
    parbreak()
  }
  let print-body() = if filled(body-content) {
    show heading.where(level:1): h=>context {
      h
      let key=heading-key(h)
      if key!=none and has(key) {
        let seen=counter("named-section-"+key)
        if seen.get().first()==0 {seen.step();s(key);parbreak()}
      }
    }
    if body-has("methods") and has("supplement-summary"){
      let parts=body-content.fields().at("children",default:(body-content,))
      let start=parts.position(x=>x.func()==heading and x.fields().at("depth",default:0)==1 and heading-key(x)=="methods")
      let stop=parts.enumerate().find(((i,x))=>i>start and x.func()==heading and x.fields().at("depth",default:0)==1)
      let end=if stop==none{parts.len()}else{stop.first()}
      for (i,x) in parts.enumerate(){if i==end{supplement-summary()};x}
      if end==parts.len(){supplement-summary()}
    }else{body-content}
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering:"1", number-align: bottom+center)
  set text(font: ("Times New Roman",)+latin-serif, size:12pt, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt, justify:false, leading:15.6pt,spacing:15.6pt)
  show raw:set par.line(numbering:none)
  set footnote(numbering:"a")
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",size:11.5pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)): set text(weight:"regular",style:"normal",size:11pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure(numbering:if supp {"S1"}else{"1"},gap:7pt)
  show selector(figure).or(table): set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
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
    if f.kind == image {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", locale-notice([#f.supplement #numbering(f.numbering,n): Upload the original image file separately.],[图 #numbering(f.numbering,n)：请另行上传原图。],[圖 #numbering(f.numbering,n)：請另行上傳原始圖檔。])))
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
        set par.line(numbering:none)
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
    if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
    if filled(g("running_title")){field([Running title:],g("running_title"))}else if filled(g("short_title")){field([Running title:],g("short_title"))}
    if details and authors.len()>0 {
      block(authors.map(a => [
        #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        #if a in contacts{super[\*]}
      ]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(str(i+1))#u])}
      for a in contacts{
        let email=a.at("email",default:"")
        if not filled(email){field([Correspondence should be addressed to],a.name)}
        if filled(email){block(width:100%,[Correspondence should be addressed to #a.name (#link("mailto:"+email,email))])}
        if filled(a.at("orcid",default:"")){field([ORCID:],a.orcid)}
        if filled(a.at("address",default:"")){field([Address:],a.address)}
      }
      if named{
        for (label,value) in (([Correspondence:],s("correspondence")),([Correspondence address:],g("correspondence_address")),([Equal contribution:],s("equal-contribution")),([Author note:],s("author-note"))){field(label,value)}
      }
    }
    if named{field([Word count:],g("total_word_count"));field([Number of figures and tables:],g("figure_table_count"));field([Other notes:],g("disclaimers"))}
    if has("etoc-synopsis"){field([Summary:],s("etoc-synopsis"))}
  }
  let abstract()={
    let keys=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
    if has("abstract") or keys.any(has){
      heading(numbering:none)[Abstract]
      if has("abstract"){s("abstract");parbreak()}
      for (i,k) in keys.enumerate(){if has(k){field(("Background:","Methods:","Results:","Conclusions:").at(i),s(k))}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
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
      section("Disclosures","competing-interests")
    }
  }else if mode=="etoc"{
    section("","etoc-synopsis")
  }else if mode=="supplement"{
    if filled(meta.title){block(width:100%,below:12pt,sticky:true,strong[Supplementary material for #meta.title])}
    if authors.len()>0{block(authors.map(a=>a.name).join([, ]))}
    if has("appendix") or has("supporting-information"){
      section("Supplementary material","appendix")
      section("Supporting information","supporting-information")
      print-references()
    }
  }else if mode=="graphical-abstract"{
    show figure:f=>f.body
    s("graphical-abstract")
  }else{
    title-page()
    if filled(meta.title) and (has("abstract") or has("body")) {pagebreak(weak:true)}
    abstract()
    {
      show figure.where(kind:image):set figure(alt:"Figure legend in the manuscript; source image supplied separately.") if defer
      show figure.where(kind:table):set figure(alt:"Table after the references.") if defer
      show figure.where(kind:image).or(figure.where(kind:table)):it=>if defer{record(it)}else{it}
      body-section("Introduction","introduction")
      if jgp{body-section("Materials and methods","methods");if not body-has("methods"){supplement-summary()}}
      if jgp{field([AI disclosure:],s("ai-disclosure"))}
      body-section("Results","results")
      print-body()
      body-section("Discussion","discussion")
      if not jgp{body-section("Materials and methods","methods");if not body-has("methods"){supplement-summary()}}
      if not jgp{field([AI disclosure:],s("ai-disclosure"))}
      for (label,key) in (("Data availability","data-availability"),("Code Availability","code-availability")){section(label,key)}
      if named and (has("acknowledgements") or has("funding")) {
        heading(numbering:none)[Acknowledgments]
        if has("acknowledgements"){s("acknowledgements");parbreak()}
        field([Funding:],s("funding"))
      }
      for (label,key) in (("Author contributions","author-contributions"),("Ethics statement","ethics-statement"),("Consent","consent"),("Disclosures","competing-interests"),("Abbreviations","abbreviations")){
        section(label,key)
      }
      print-references()
      s("tables")
      if not defer{section("Figure legends","figure-legends")}
      s("figures")
    }
    if defer{for k in (image,table){deferred(k)}}
    if (not main or jgp) and has("appendix"){
      heading(numbering:none)[Appendix]
      counter(heading).update(0)
      {set heading(numbering:"A.1",supplement:[Appendix]);s("appendix")}
    }
    if not main and has("supporting-information"){
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      {
        show figure.where(kind:image):set figure(supplement:[Supplemental Fig.],numbering:"S1")
        show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:"S1")
        section("Supplemental Material","supporting-information")
      }
    }
    if not main and has("graphical-abstract"){
      heading(numbering:none)[Graphical abstract]
      {show figure:f=>f.body;s("graphical-abstract")}
    }
    if main {
      let notices=((not jgp and has("appendix") or has("supporting-information"),locale-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.","补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。","補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")),(has("graphical-abstract"),locale-notice("Graphical abstract: Submit this separately. Select “Separate graphical abstract” under Export file to create it.","图形摘要需另交。请在“导出文件”中选择“独立图形摘要”生成文件。","圖形摘要須另行提交。請在「匯出檔案」中選擇「獨立圖形摘要」產生檔案。")))
      for (needed,msg) in notices.filter(v=>v.first()){
        block(width:100%,above:6pt,below:6pt,text(style:"italic",msg))
      }
    }
    if not main and named and has("cover-letter"){pagebreak(weak:true);section("Cover letter","cover-letter")}
  }
}