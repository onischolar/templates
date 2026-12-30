#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","funding","consent","ai-declaration","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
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
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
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
    if has(g("running_title")){block([Short title: #g("running_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if not meta.is_blind{for (k,l) in (("author_degrees",[Academic degrees]),("correspondence_phone",[Telephone]),("correspondence_fax",[Fax])){if has(g(k)){block([#l: #g(k)])}}}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if g("double_spacing",d:false){15.6pt}else{9pt},spacing:if g("double_spacing",d:false){15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:if g("double_spacing",d:false){10.4pt}else{2pt})
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n appears after the references.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt)[An unnumbered table appears after the references.]}])}
    if main{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbols=range(26).map(i=>numbering("a",i+1))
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
  let central(full:false)=if has(s("central-illustration")) or has(s("central-illustration-legend")){
    heading(numbering:none)[Central Illustration]
    if full{
      set figure(numbering:none,supplement:[Central Illustration])
      show figure:f=>context{
        let p=oni-parts(f)
        if p!=none{p.body;if p.title!=none{block(p.title)};if p.note!=none{block(p.note)};if p.translated!=none{block(p.translated)};p.footnotes}
        else{f.body;if f.caption!=none{f.caption.body}}
      }
      s("central-illustration")
    }else{
      {
        show figure.where(kind:image):f=>context{
          let p=oni-parts(f)
          if p!=none{pdf.artifact([#metadata((title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<central-art>])}
          else if f.caption!=none{pdf.artifact([#metadata((title:f.caption.body,note:none,translated:none,footnotes:[]))<central-art>])}
        }
        show image:i=>pdf.artifact([])
        s("central-illustration")
      }
      context for x in query(<central-art>).map(m=>m.value){
        if x.title!=none{block(x.title)}
        if x.note!=none{block(x.note)}
        if x.translated!=none{block(x.translated)}
        x.footnotes
      }
    }
    s("central-illustration-legend")
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Letter of transmittal])};return}
  if part=="central-illustration"{central(full:true);return}
  if part=="title-page"{author-front();return}
  if part in ("preview","main"){
    author-front()
    pagebreak(weak:true)
    let structured-abstract = (("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-key-results",[Results]),("abstract-conclusions",[Conclusions]))
    if (g("abstract_format",d:"structured") == "structured" and has(s("abstract"))) or structured-abstract.any(x=>has(s(x.first()))) {
      heading(numbering:none,outlined:false,level:1,[Abstract])
      for (k,label) in structured-abstract {
        if has(s(k)) {if g("abstract_format",d:"structured")=="standard" {[#s(k) ]} else {block(width:100%,below:4pt,[#strong(label): #s(k)])}}
      }
      if has(s("abstract")) {s("abstract")}
    } else {sec("abstract",[Abstract])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("abstract")) or structured-abstract.any(x=>has(s(x.first()))){pagebreak(weak:true)}
    let body-content()={
    set heading(numbering:none)
    if has(g("trial_registration")){
      let pieces=s("body").at("children",default:(s("body"),))
      let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Method],[Materials and Methods],[Material and Methods],[Materials and methods],[Experimental],[Experimental Section]))
      let cut=if at==none{pieces.len()}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
      let split=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,split).join()
      block([Trial registration: #g("trial_registration")])
      pieces.slice(split).join()
    }else{s("body")}
    }
    if part=="main"{source-art(body-content(),main:true)}else{body-content()}
    if not meta.is_blind{sec("author-contributions",[Author contributions]);sec("acknowledgements",[Acknowledgements])}
    sec("ethics-statement",[Ethics Statement])
    heading(numbering:none)[Patient Consent Statement]
    if has(s("consent")){s("consent")}else if g("consent_confirmed",d:false){[The authors confirm that patient consent forms have been obtained for this article.]}
    if has(s("funding")){sec("funding",[Funding Sources])}else if g("funding_status")=="none"{heading(numbering:none)[Funding Sources];[No funding was received.]}
    heading(numbering:none)[Disclosures]
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[None.]}
    sec("data-availability",[Data availability])
    if part=="main"{source-art({s("tables");s("figures")},main:true)}else{sec("figures",[Figures])}
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    bib([References],12pt,if g("double_spacing",d:true){15.6pt}else{4pt})
    sec("boxes",[Boxes])
    if part=="main"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}}
    else{sec("tables",[Tables])}
    if part=="main"{context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);set par(leading:15.6pt,spacing:15.6pt);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}}
    if has(s("central-illustration")) or has(s("central-illustration-legend")){central(full:part=="preview");if part=="main"{block([Central Illustration is supplied separately.])}}
    if has(s("appendix")){if part=="preview"{render-appendix()}else{block([Appendices are supplied with supplementary material.])}}
    if part=="main" and (has(s("supplementary")) or has(s("western-blots"))){block([Supplementary material is supplied separately.])}
    if part=="main" and has(s("western-blots")){block([Full-length Western blot images are provided in the online supplement.])}
  }
  if part=="supplement" or (part=="preview" and (has(s("supplementary")) or has(s("western-blots")))) {
    if part=="preview"{pagebreak(weak:true)}
    if part=="supplement" and has(s("appendix")){heading(numbering:none)[Supplementary material];render-appendix();s("supplementary")}else{sec("supplementary",[Supplementary material])}
    sec("western-blots",[Western blots])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})}
  }
  if part=="preview" and not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Letter of transmittal])}
  if part=="preview" and has(s("figure-legends")) {
    if part=="preview" {pagebreak(weak:true)}
    sec("figure-legends",[Figure captions])
  }
}
