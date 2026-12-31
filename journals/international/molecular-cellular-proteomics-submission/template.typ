#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("data-availability", "data-availability-blind"), ("ethics-statement", "ethics-statement-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = if meta.is_blind and k=="ai-disclosure" {slots.at("ai-disclosure-blind",default:none)} else if k == "methods" {
    let old=slots.at("experimental-procedures",default:none)
    let recent=slots.at("methods",default:none)
    if old==none{recent}else if recent==none{old}else{[#old#parbreak()#recent]}
  }else{slots.at(k, default: none)}
  let filled(x) = x not in (none, "", [], [ ])
  let has(k) = filled(s(k))
  let mode = g("document_mode", d: "submission")
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","legends-file")
  let supp = mode == "supplement"
  let main = mode == "submission"
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let aff(a) = a.affiliation_list.map(u => if filled(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(filled).dedup()
  let units = authors.map(aff).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let field(title, value) = if filled(value) {block(width:100%, [#strong(title) #value])}
  let section(title, key) = if has(key) {
    let children = s(key).fields().at("children", default: (s(key),))
    if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1){heading(numbering:none, title)}
    s(key)
    parbreak()
  }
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
      if key!=none and (has(key) or key=="methods") {
        let seen=counter("named-section-"+key)
        if seen.get().first()==0 {
          seen.step()
          if has(key){s(key);parbreak()}
          if key=="methods"{
            if has("ethics-statement"){heading(level:2,numbering:none)[Ethics statement];s("ethics-statement");parbreak()}
            if has("consent"){heading(level:2,numbering:none)[Consent];s("consent");parbreak()}
            if has("experimental-design-statistical-rationale"){heading(level:2,numbering:none)[Experimental Design and Statistical Rationale];s("experimental-design-statistical-rationale");parbreak()}
          }
        }
      }
    }
    body-content
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering:if supp{"S-1"}else{"1"}, number-align: bottom+right)
  set text(font: latin-serif, size:12pt, lang:meta.lang_code, top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt, justify:false, leading:7pt,spacing:7pt)
  set footnote(numbering:"a")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",size:11.5pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"normal",size:11pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure(numbering:if supp {"S1"}else{"1"},gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set block(width:100%,sticky:true,below:4pt)
  set math.equation(numbering:if supp {"(S1)"}else{"(1)"},number-align:right)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("deferred-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-deferred>])
    if main and f.kind == image {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [#f.supplement #numbering(f.numbering,n): The original image is supplied separately.]))
    }
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,body:t,n:none))<journal-deferred>])
  let source(content,k)={
    set footnote.entry(separator:none)
    show figure:f=>if f.kind==k{record(f)}
    show table:t=>if k==table{record-table(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<source-note>).any(m=>m.value==f.note.location()){f}}
  show ref:r=>context {
    let x=r.element
    let extra=if x!=none and x.func()==figure{query(<supp-item>).map(m=>m.value).find(m=>m.loc==x.location())}
    if extra!=none {
      let group=query(<supp-item>).map(m=>m.value).filter(m=>m.kind==extra.kind)
      [#extra.name S#(group.position(m=>m.loc==extra.loc)+1)]
    }else if x!=none and x.func()==figure and x.kind in (image,table) and query(<journal-deferred>).any(m=>m.value.at("origin",default:none)==x.location()){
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
    for (i,x) in items.enumerate(){
      if (k==table or images) and (main or i>0){pagebreak(weak:true)}
      if x.n==none{x.body;continue}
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
  let title-page() = {
    if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title))}
    if authors.len()>0 {
      block(authors.map(a => [
        #a.name#if aff(a).len()>0{super(aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(","))}
        #if a in contacts{super[\*]}#if filled(a.at("present_address",default:"")){footnote(numbering:"1",[Present address: #a.present_address])}
      ]).join([, ]))
      for (i,u) in units.enumerate(){block([#super(numbering("a",i+1))#u])}
      let primary=if contacts.len()>0{contacts}else{authors.filter(a=>filled(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>filled(a.at("email",default:""))).len()))}
      for a in primary{
        if not filled(a.at("email",default:"")) {field([Correspondence should be addressed to],a.name)}
        let email=a.at("email",default:"")
        if filled(email){block(width:100%,[Correspondence should be addressed to #a.name (#link("mailto:"+email,email))])}
      }
      for (k,v) in (([Correspondence:],s("correspondence")),([Correspondence address:],g("correspondence_address")),([Equal contribution:],s("equal-contribution")),([Author note:],s("author-note"))){field(k,v)}
    }
    if named{field([Present address:],g("present_address"))}
    if filled(g("short_title")){field([Running title:],g("short_title"))}
    section("Abbreviations","abbreviations")
  }
  let print-references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:7pt,entry-spacing:7pt)}
      else{s("bib_manual")}
    }
  }
  let manuscript-body()={
    body-section("Introduction","introduction")
    if not body-has("methods") {
      if not has("methods") and (has("ethics-statement") or has("consent") or has("experimental-design-statistical-rationale")){heading(numbering:none)[Experimental Procedures]}
      body-section("Experimental Procedures","methods")
      for (k,title) in (("ethics-statement","Ethics statement"),("consent","Consent"),("experimental-design-statistical-rationale","Experimental Design and Statistical Rationale")){
        if has(k){heading(level:2,numbering:none,title);s(k);parbreak()}
      }
    }
    body-section("Results","results");print-body();body-section("Discussion","discussion")
  }
  let has-support=has("supporting-contents") or has("appendix") or has("supporting-information")
  let supporting()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section("Contents","supporting-contents")
    section("Supporting information","appendix")
    section("Supporting information","supporting-information")
  }
  if mode in ("figures-file","tables-file","legends-file"){
    let k=if mode=="tables-file"{table}else{image}
    source({manuscript-body();s("tables");s("figures")},k)
    deferred(k,images:mode=="figures-file")
  }else if mode=="title-page"{
    title-page()
  }else if mode=="highlights"{
    section("Highlights","highlights")
  }else if mode=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }else if mode=="supplement"{
    if filled(meta.title){block(width:100%,below:12pt,sticky:true,strong[Supplementary material for #meta.title])}
    if authors.len()>0{block(authors.map(a=>a.name).join([, ]))}
    if has-support{supporting()}
  }else{
    title-page()
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    {
      show figure.where(kind:image):set figure(alt:"Figure legend in the manuscript; source image supplied separately.") if main
      show figure.where(kind:table):set figure(alt:"Table after the references.") if main
      show figure.where(kind:image):it=>if main{record(it)}else{it}
      show figure.where(kind:table):it=>if main{record(it)}else{it}
      show table:t=>if main{record-table(t)}else{t}
      {
        show footnote:f=>if main{counter("body-tail-note").step();context{
          let n=counter("body-tail-note").get().first()
          [#super(numbering("a",n))#pdf.artifact([#metadata(f.location())<source-note>#metadata((n:n,body:f.body))<mcp-body-note>])]
        }}else{f}
        manuscript-body()
      }
      if named{section("Acknowledgments","acknowledgements")}
      section("Data availability","data-availability")
      if has("supporting-statement"){section("Supporting information","supporting-statement")}
      else if has-support{heading(numbering:none)[Supporting information];[This article contains supporting information.];parbreak()}
      if named{section("Funding and additional information","funding");section("Author contributions","author-contributions")}
      if named{section("Conflict of interest","competing-interests")}
      section("Declaration of generative AI and AI-assisted technologies in the writing process","ai-disclosure")
      print-references()
      if main{context {
        let notes=query(<mcp-body-note>).map(x=>x.value)
        if notes.len()>0{heading(numbering:none)[Footnotes];for x in notes{block([#super(numbering("a",x.n)) #x.body])}}
      }}
      if has("tables"){s("tables")}
      if not main and has("figure-legends"){section("Figure legends","figure-legends")}
      if has("figures"){s("figures")}
    }
    if main{deferred(table)}
    if main{deferred(image)}
    if not main and has-support{supporting()}
    else if has-support {
      {
        show figure:f=>context if f.kind in (image,table){pdf.artifact([#metadata((loc:f.location(),kind:f.kind,name:f.supplement))<supp-item>])}
        show selector(text).or(raw,heading,ref,table,math.equation,list,enum,quote,parbreak):none
        show footnote:f=>context pdf.artifact([#metadata(f.location())<source-note>])
        pdf.artifact({s("appendix");s("supporting-information")})
      }
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting information is supplied separately.]))
    }
    for (k,label) in (("highlights","Highlights"),("graphical-abstract","Graphical abstract")){
      if has(k){if main{block(width:100%,text(style:"italic",if k=="highlights"{[Highlights are supplied separately.]}else{[Graphical abstract is supplied separately.]}))}else{pagebreak(weak:true);section(label,k)}}
    }
  }
}