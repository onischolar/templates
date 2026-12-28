#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode = meta.at("document_mode",default:"manuscript")
  let named = not meta.is_blind and mode in ("complete", "title-page", "cover", "manuscript",)
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par.line(numbering:if mode in ("manuscript","complete") and meta.at("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure:set block(above:15.6pt,below:15.6pt)
  set figure.caption(position:top)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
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
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Grant support],s("funding"))
    field([Acknowledgments],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    field([Ethical approval],s("ethics"))
    field([Informed consent],s("consent"))
    field([Consent for publication],s("consent-publication"))
    field([Disclosure of interests],s("conflict-of-interest"))
    field([Data availability],s("data-availability"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    let degrees=meta.at("author_degrees",default:"").split(";")
    for (i,a) in authors.enumerate() {
      [#a.name#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}]
      parbreak()
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let keys=("abstract","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-discussion","abstract-conclusions")
    if keys.any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in (([Background],("abstract-background","abstract-objective")),([Method],("abstract-design","abstract-methods")),([Results],("abstract-results",)),([Conclusion],("abstract-discussion","abstract-conclusions"))){
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    if has(s("introduction")){s("introduction");parbreak()}
    field([Conceptual framework],s("conceptual-framework"))
    field([Positionality],s("positionality"))
    field([Method],s("methods"))
    field([Ethics approval],s("anonymous-ethics"),level:if has(s("methods")){2}else{1})
    field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})
    if has(s("body")){
      show heading.where(level:1):it=>if it.body in ([Introduction],[INTRODUCTION]){[]}else{it}
      oni-run-in-headings(s("body"))
    }
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Implications],s("implications"))
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table {[appears after References.]}else{[is submitted separately. Select Export mode → Separate figures.]}]}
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
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:true,[#strong[#item.supplement #item.num]#linebreak()#if item.title!=none {emph(item.title)}])}
      if legends {caption}else if kind==table {caption;item.body}else{caption;align(center,item.body)}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
  let supplement(include-appendix:true,include-extra:true)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if include-appendix and has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
      parbreak()
    }
    if include-extra{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({for k in ("introduction","conceptual-framework","positionality","methods","body","results","discussion","conclusions","implications") {s(k)}},only:true)
    if mode=="figures"{replay(image);field([Figures],s("figures"))}
    else{replay(table);field([Tables],s("tables"))}
  }else{
    if mode=="complete" and named{titlepage(with-declarations:true);pagebreak(weak:true)}
    if named and mode!="complete"{titlepage(with-declarations:true)}else if has(meta.title){block(width:100%,align(center,strong(meta.title)))}
    abstract-part()
    if ("abstract","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) and ("body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true);if has(meta.title){block(width:100%,align(center,strong(meta.title)))}}
    if ("introduction","conceptual-framework","positionality","methods","anonymous-ethics","anonymous-consent","body","results","discussion","conclusions","implications").any(k=>has(s(k))){capture-art(body-part())}
    refs()
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    replay(table)
    field([Tables],s("tables"))
    if mode=="complete"{replay(image);field([Figures],s("figures"))}
    else if has(s("figures")){[Figures are supplied separately. Select Export mode → Separate figures.]}
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{
        if has(s("appendix")){pagebreak(weak:true);supplement(include-extra:false)}
        if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
      }
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
