#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","consent","ai-declaration","competing-interests","permission") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let compact=false
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){if x in author-notes{super(",")};footnote([Present address: #x.present_address])}]).join(", "))
      if a.any(x=>x.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if has(g("running_title")){block([Running title: #g("running_title")])}
    if not meta.is_blind and has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if not meta.is_blind and has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:if compact{11pt}else{12pt},top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if compact{8pt}else if g("double_spacing",d:false){15.6pt}else{9pt},spacing:if compact{8pt}else if g("double_spacing",d:false){15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:if compact{11pt}else{12pt},weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:if compact{8pt}else if g("double_spacing",d:false){11.7pt}else{3pt},spacing:if compact{8pt}else if g("double_spacing",d:false){11.7pt}else{3pt},justify:false)
  show figure.caption: set text(size:if compact{11pt}else{9pt})
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:if compact{11pt}else{9pt})
  show table.cell: set par(leading:if compact{8pt}else if g("double_spacing",d:false){11.7pt}else{3pt},spacing:if compact{8pt}else if g("double_spacing",d:false){11.7pt}else{3pt},first-line-indent:0pt)
  show footnote.entry: set text(size:if compact{11pt}else{8pt})
  show footnote.entry: set par(first-line-indent:0pt,leading:if compact{8pt}else if g("double_spacing",d:false){10.4pt}else{2pt})
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An image is supplied separately.]}else if f.kind==table{[#f.supplement #n is presented after the references.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table is presented after the references.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<body-inline-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=("†","‡","§","¶")
  let sym(n)=symbols.at(calc.rem(n - 1,symbols.len())) * (calc.floor((n - 1)/symbols.len()) + 1)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else{
        table-body({if not legends{align(center,x.body)};captions;if x.note!=none{block(x.note)}})
      }
      if kind==table and x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let pieces=s("appendix").at("children",default:(s("appendix"),))
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part=="title-page"{
    author-front()
    sec("ethics-statement",[Ethics approval]);sec("consent",[Patient consent]);sec("permission",[Permission]);sec("data-availability",[Data availability])
    if has(s("funding")){sec("funding",[Funding])}else if g("funding_status")=="none"{heading(numbering:none)[Funding];[No specific grant was received for this research.]}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if has(s("competing-interests")){sec("competing-interests",[Disclosure])}else if g("conflict_status")=="none"{heading(numbering:none)[Disclosure];[The authors declare no conflicts of interest.]}
    return
  }
  if part in ("preview","main"){
    author-front()
    let structured-abstract = (("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-key-results",[Results]),("abstract-conclusions",[Conclusions]))
    if (g("abstract_format",d:"structured") == "structured" and has(s("abstract"))) or structured-abstract.any(x=>has(s(x.first()))) {
      heading(numbering:none,outlined:false,level:1,[Abstract])
      for (k,label) in structured-abstract {
        if has(s(k)) {if g("abstract_format",d:"structured")=="standard" {[#s(k) ]} else {block(width:100%,below:4pt,[#strong(label): #s(k)])}}
      }
      if has(s("abstract")) {s("abstract")}
    } else {sec("abstract",[Abstract])}
    if has(g("trial_registration")){block(width:100%,[Trial registration: #g("trial_registration")])}
    sec("highlights",[Highlights])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.sorted(key:x=>lower(x)).join("; ")])}

    {
      show footnote:f=>context [#pdf.artifact([#metadata(f.location())<body-inline-note>]) (#f.body)]
      source-art(s("body"),main:true)
    }
    sec("ethics-statement",[Ethics approval])
    sec("consent",[Patient consent])
    sec("permission",[Permission])
    sec("data-availability",[Data availability])
    if not meta.is_blind{sec("author-contributions",[Author contributions])}
    source-art({s("tables");s("figures")},main:true)
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("funding")) or g("funding_status")=="none" or has(s("ai-declaration")){
      heading(numbering:none)[Acknowledgements]
      if not meta.is_blind{s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[No specific grant was received for this research.]}
      if has(s("ai-declaration")){parbreak();s("ai-declaration")}
    }
    heading(numbering:none)[Disclosure]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    bib([References],11pt,if compact{8pt}else if g("double_spacing",d:false){14.3pt}else{4pt})
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);if has(s("figure-legends")){s("figure-legends")}}
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}
    if part=="preview"{context if query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true)};separate-art(image);render-appendix()}
    else{if has(s("appendix")){block([Appendices are supplied with supplementary material.])}}
    if part=="main"{
      if has(s("supplementary")){block([Supplementary material is supplied separately.])}
      if has(s("graphical-abstract")) or has(s("graphical-summary")){block([Graphical abstract and its text are supplied separately.])}
    }
    if part=="preview"{
      if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical abstract])}
      sec("graphical-summary",[Graphical abstract text])
    }
  }
  if part=="graphical-abstract" {
    set page(width:50mm,height:60mm,margin:0pt,numbering:none)
    show figure:f=>f.body
    show image:set image(width:50mm,height:60mm,fit:"contain")
    align(center+horizon,s("graphical-abstract"))
  }
  if part=="graphical-summary"{sec("graphical-summary",[Graphical abstract text])}
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    if part=="supplement" and has(s("appendix")){heading(numbering:none)[Supplementary material];render-appendix();s("supplementary")}else{sec("supplementary",[Supplementary material])}
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if compact{8pt}else if g("double_spacing",d:false){14.3pt}else{4pt})}
  }
  if part=="preview" and not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
}
