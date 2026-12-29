#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("competing-interests", "competing-interests-blind"), ("consent-publication", "consent-publication-blind"), ("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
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
  let body-section(title,key) = if not body-has(key) {section(title,key);if key=="methods" and has("ethics"){if not has(key){heading(numbering:none)[Materials and Methods]};section("Ethics approval","ethics")}}
  let print-body() = if filled(body-content) {
    show heading.where(level:1): h=>context {
      h
      let key=heading-key(h)
      if key=="methods" and has("ethics"){let seen=counter("ethics-in-methods");if seen.get().first()==0{seen.step();section("Ethics approval","ethics")}}
      if key!=none and has(key) {
        let seen=counter("named-section-"+key)
        if seen.get().first()==0 {seen.step();s(key);parbreak()}
      }
    }
    body-content
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering:"1", number-align: bottom+right)
  set text(font: latin-serif, size:12pt, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt, justify:false, leading:15.6pt,spacing:15.6pt)
  
  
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
      let cap=if x.n!=none{[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}]}else{none}
      if x.n!=none{pdf.artifact([#metadata(none)#dest(k,x.n)])}
      if k==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,cap)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let title-page(details:true) = {
    if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
    if details and authors.len()>0 {
      block(authors.map(a => [
        #a.name#if filled(a.at("orcid",default:"")){[ (#a.orcid)]}#if units.len()>1 and aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
        #if a in contacts{super[\*]}
      ]).join([, ]))
      for (i,u) in units.enumerate(){block([#if units.len()>1{super(str(i+1))}#u])}
      for a in authors.filter(a=>filled(a.at("email",default:"")) and not contacts.contains(a)){field([Email (#a.name):],link("mailto:"+a.email,a.email))}
      for a in contacts{
        field([Corresponding author:],a.name)
        let email=a.at("email",default:"")
        if filled(email){field([Email:],link("mailto:"+email,email))}
      }
      if named{field([Correspondence:],s("correspondence"))}
      if named{field([Correspondence address:],g("correspondence_address"))}
      if named{field([Telephone:],g("telephone"))}
      if named{field([Equal contribution:],s("equal-contribution"))}
      if named{field([Author note:],s("author-note"))}
      
    }
    if details{field([Running title:],g("short_title"));field([Word count:],g("word_count"))}
  }
  let abstract()={
    if has("abstract"){section("Abstract","abstract")}
    if has("trial-registration"){field([Clinical trial registration:],s("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    
  }
  let print-references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else{s("bib_manual")}
    }
  }
  let appendices()={
    let doc=s("appendix")
    if filled(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);part=1}
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  if mode=="cover-letter"{title-page();if named{section("Cover letter","cover-letter")}}else if mode=="supplement"{
    if filled(meta.title){block(width:100%,below:12pt,sticky:true,strong[Supplementary material for #meta.title])}
    if authors.len()>0{block(authors.map(a=>a.name).join([, ]))}
    if has("appendix") or has("supporting-information"){
      section("Supplementary material","appendix");section("Supporting information","supporting-information")
    }
    if has("appendix") or has("supporting-information") {print-references()}
  }else if mode=="graphical-abstract"{
    title-page(details:false)
    if authors.len()>0{block(authors.map(a=>[#a.name#if a in contacts{super[\*]}]).join([, ]))}
    set figure(numbering:none)
    show image: set image(width:50mm,height:60mm,fit:"contain")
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
      show table:it=>if main{pdf.artifact([#metadata((origin:none,kind:table,n:none,numbering:none,supplement:[Table],body:it,title:none,translated:none,note:none,footnotes:none))<journal-deferred>])}else{it}
      body-section("Introduction","introduction")
      body-section("Materials and Methods","methods")
      body-section("Results","results")
      print-body()
      body-section("Discussion","discussion")
      body-section("Conclusions","conclusions")
      section("Geolocation","geolocation")
      if named{section("Acknowledgements","acknowledgements")}
      heading(numbering:none)[Disclosure of interest]
      if has("competing-interests"){s("competing-interests")}else if g("conflict_status")=="none"{[The authors report no conflict of interest.]}
      parbreak()
      if named { section("Funding","funding") }
      section("Patient consent","consent-publication")
      heading(numbering:none)[Data availability statement]
      if has("data-availability"){s("data-availability");parbreak()}
      if named { section("Author Contributions","author-contributions") }
      print-references()
      if has("tables"){s("tables")}
      if not main and has("figure-legends"){section("Figure legends","figure-legends")}
      if has("figures"){s("figures")}
    }
    appendices()
    if main{deferred(table)}
    if main{deferred(image)}
    if not main{section("Supporting information","supporting-information")}
    else if has("supporting-information") { [Supplementary material is submitted separately.];parbreak() }
    if named and has("cover-letter"){if not main{section("Cover letter","cover-letter")}else{[Cover letter supplied separately.];parbreak()}}
    if not main{section("Graphical summary","graphical-summary");if has("graphical-abstract"){{set figure(numbering:none);s("graphical-abstract")}}}else if has("graphical-summary") or has("graphical-abstract"){[Graphical abstract supplied separately.];parbreak()}
  }
}
