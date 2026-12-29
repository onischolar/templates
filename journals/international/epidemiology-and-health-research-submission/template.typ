#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover","biography")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let title-declarations()={pair([Funding],s("funding"));pair([Preprint],s("preprint"));pair([Running title],g("running_title"))}
  let titlepage(decl:true)={
    set page(numbering:none)
    title()
    if named {
      for a in authors{let numbers=units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",");[#a.name#if has(numbers){super(numbers)}#if a.at("corresponding",default:false){super("*")}];parbreak()}
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    let abskeys=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions",)
    if abskeys.any(k=>has(s(k))){heading(numbering:none)[Abstract];if has(s("abstract")){s("abstract");parbreak()};for (lab,k) in (([Objectives],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"),){pair(lab,s(k))}}
    pair([Trial registration],g("trial_registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let method-notes(level:2)={field([Ethics approval],s(if named{"ethics"}else{"anonymous-ethics"}),level:level)}
  let content-body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s("methods")){method-notes()}
    let contents=s("body")
    let titles=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Methodology],[Design and methods])
    let is-method(el)=el.func()==heading and el.at("body",default:none) in titles
    let parts=if has(contents){contents.at("children",default:(contents,))}else{()}
    let in-body=parts.any(is-method)
    if has(contents){
      let combined=[]
      let level=none
      let inserted=false
      for el in parts{
        if level!=none and el.func()==heading and el.depth<=level and not inserted{combined+=method-notes(level:level+1);inserted=true}
        combined+=el
        if not has(s("methods")) and is-method(el) and level==none{level=el.depth}
      }
      if level!=none and not inserted{combined+=method-notes(level:level+1)}
      combined;parbreak()
    }
    if not has(s("methods")) and not in-body{method-notes(level:1)}
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
  }
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f,silent:false)=context{
    let p=oni-parts(f)
    if p==none{if not silent{return f};return}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if not silent and mode not in ("figures","tables") {block(width:100%)[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} is supplied separately. Select Export mode → #if f.kind==table{[Separate tables]}else{[Separate figures]}.]}
  }
  let record-table(t,silent:false)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art> #if not silent and mode not in ("figures","tables") {[Unnumbered table is supplied separately. Select Export mode → Separate tables.]}])

  let display-note=counter("q-display-note")
  show footnote.entry:e=>context{if not query(<q-display-note>).any(m=>m.value.loc==e.note.location()){e}}
  let display-body(body,key)=context{
    set footnote.entry(separator:none)
    let origin=key
    display-note.update(0)
    {show footnote:f=>context{
      display-note.step()
      context {let n=display-note.get().first();[#metadata((origin:origin,n:n,loc:f.location(),body:f.body))<q-display-note>#super(numbering("1",n))]}
    };body}
    context {for n in query(<q-display-note>).map(m=>m.value).filter(v=>v.origin==origin){block(width:100%,above:4pt,[#super(numbering("1",n.n)) #n.body])}}
  }
  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (kind==table or i>0 or mode=="manuscript"){pagebreak(weak:true)}
      
      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:kind==table or legends,[#strong[#item.supplement #item.lab.] #if item.title!=none{item.title}])}
      if legends {caption;} else if kind==table {display-body({caption;item.body;if item.translated!=none{block(item.translated)};if item.note!=none{block(item.note)};if item.footnotes!=none{item.footnotes}},str(i))} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {align(center,item.body);caption;}
      if kind!=table and not images-only {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let artwork()={
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{if not query(<source-footnote>).any(m=>m.value==entry.note.location()) and not query(<q-display-note>).any(m=>m.value.loc==entry.note.location()){entry}}
    if mode=="figures"{title()}
    replay(if mode=="figures"{image}else{table},images-only:mode=="figures" and false)
    {
      show figure:f=>if (mode=="figures" and f.kind==image) or (mode=="tables" and f.kind==table){record-art(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("introduction","methods","body","results","discussion","conclusions"){s(k)}})
    }
    s(if mode=="figures"{"figures"}else{"tables"})
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body()
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){s("appendix");parbreak()}
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let sup-present=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="title-page"{titlepage()}
  else if mode=="cover" {title();if named{field([Cover letter],s("cover-letter"));field([Ethics statement],s("ethics"))}}
  else if mode=="graphical"{s("graphical-abstract")}
  else if mode=="key-message"{field([Key message],s("key-message"))}
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork()}
  else {
    if named{titlepage();if ("abstract","body","methods","introduction").any(k=>has(s(k))){counter(page).update(1);pagebreak(weak:true)}}else{title()}
    abstract-part()
    if has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    print-body()
    field([Conflict of interest],s("conflict-of-interest"));if not has(s("conflict-of-interest")) and g("conflict_status")=="none" {field([Conflict of interest],[The authors have no conflicts of interest to declare for this study.])}
    if named {field([Funding],s("funding"));field([Acknowledgements],s("acknowledgements"));field([Author contributions],s("author-contributions"));field([CRediT],s("credit"));pair([ORCID],authors.filter(a=>has(a.at("orcid",default:""))).map(a=>[#a.name: #a.orcid]).join([; ]))}
    field([AI use],s("ai-disclosure"));field([Data availability],s("data-availability"));field([Consent],s("consent"));field([Consent for publication],s("consent-publication"))
    if not complete and has(s("tables")){
      show figure:f=>if f.kind==table{record-art(f,silent:true)}
      show table:t=>record-table(t,silent:true)
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak):none
      pdf.artifact(s("tables"))
    }
    refs()
    if complete{replay(table);s("tables");replay(image);s("figures")}else{if has(s("tables")){[Tables are supplied separately. Select Export mode → Separate tables.];parbreak()};if has(s("figures")){[Figures are supplied separately. Select Export mode → Separate figures.];parbreak()}};field([Figure legends],s("figure-legends"))
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}}
    if complete{field([Key message],s("key-message"));field([Graphical abstract],s("graphical-abstract"))}else{if has(s("key-message")){[Key message is submitted separately. Select Export mode → Key message.]};if has(s("graphical-abstract")){parbreak();[Graphical abstract is submitted separately. Select Export mode → Graphical abstract.]}}
  }
}
