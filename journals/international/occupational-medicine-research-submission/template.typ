#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"submission")
  let named=not meta.is_blind and mode in ("complete","submission","title-page","cover","manuscript")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:top+right)
  set text(font:("Calibri",)+latin-sans,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:17.3pt,spacing:17.3pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17.3pt,below:17.3pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set block(above:17.3pt,below:17.3pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:17.3pt,spacing:17.3pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:17.3pt,spacing:17.3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:17.3pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if not query(<inline-body-note>).any(m=>m.value==entry.note.location()) and (mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location())) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:17.3pt,entry-spacing:17.3pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Funding],s("funding"))
    field([Acknowledgements],s("acknowledgements"))
    field([Competing Interests],s("conflict-of-interest"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    field([Data availability],s("data-availability"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    for a in authors {
      a.name
      parbreak()
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address"),([Fax],"correspondence_fax")) {pair(label,meta.at(k,default:""))}

    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let abskeys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if abskeys.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (label,k) in (([Background],"abstract-background"),([Aims],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions")){pair(label,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s(if named{"ethics"}else{"anonymous-ethics"})){s(if named{"ethics"}else{"anonymous-ethics"});parbreak()}
    if has(s(if named{"consent"}else{"anonymous-consent"})){s(if named{"consent"}else{"anonymous-consent"});parbreak()}
    if named and has(s("consent-publication")){s("consent-publication");parbreak()}
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    if has(s("conclusions")){s("conclusions");parbreak()}
    if has(s("implications")){s("implications");parbreak()}
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table { [appears after References.] }else{[appears after References.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>#if not only {[Unnumbered table appears after References.]}])
    if only {
      show text:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      body
    }else{
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<inline-body-note>]);[ (#f.body)]}
      body
    }
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption}else if kind==table {caption;item.body}else{align(center,item.body);caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
      parbreak()
    }
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{titlepage()}
  else if mode=="graphical"{if has(s("graphical-abstract")){{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}else if has(meta.title){strong(meta.title)}}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"));field([Author contributions],s("author-contributions"));field([Funding],s("funding"));field([Competing interests],s("conflict-of-interest"));field([Ethics approval],s("ethics"));field([Consent for publication],s("consent-publication"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({for k in ("introduction","methods","anonymous-ethics","anonymous-consent","body","results","discussion","conclusions","implications") {s(k)}},only:true)
    if mode=="figures"{replay(image);field([Figures],s("figures"))}
    else{replay(table);field([Tables],s("tables"))}
  }else{
    if named{titlepage(with-declarations:true);pagebreak(weak:true)}
    if has(meta.title){block(width:100%,strong(meta.title))}
    field([Teaser text],s("teaser-text"))
    abstract-part()
    if ("introduction","methods","anonymous-ethics","anonymous-consent","body","results","discussion","conclusions","implications").any(k=>has(s(k))){capture-art(body-part())}
    if ("key-known","key-adds","key-impact").any(k=>has(s(k))){
      heading(numbering:none)[Key learning points]
      field([What is already known about this subject],s("key-known"),level:2)
      field([What this study adds],s("key-adds"),level:2)
      field([What impact this study may have on policy or practice],s("key-impact"),level:2)
    }
    if named {declarations()}
    refs()
    replay(table)
    field([Tables],s("tables"))
    replay(image)
    field([Figures],s("figures"))
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if has(s("graphical-abstract")){if mode=="complete"{{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}else{[Graphical abstract is a separate file. Select Export mode → Graphical abstract.]}}
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
