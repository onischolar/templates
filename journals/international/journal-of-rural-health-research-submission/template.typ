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
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {
    let loc=entry.note.location()
    if not query(<rural-endnote>).any(m=>m.value.location==loc) and (mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==loc)){entry}
  }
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
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Funding sources],if has(s("funding")){s("funding")}else{[Not applicable]})
    field([Disclosures],if has(s("conflict-of-interest")){s("conflict-of-interest")}else{[Not applicable]})
    field([Acknowledgments],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    for (label,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Data availability],"data-availability")) {
      heading(numbering:none,label)
      if has(s(k)){s(k)}else{[Not applicable]}
      parbreak()
    }
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    let affiliations=authors.map(a=>units(a)).flatten().dedup()
    let degrees=meta.at("author_degrees",default:"").split(";").map(v=>v)
    for (i,a) in authors.enumerate() {
      let nums=units(a).map(u=>str(affiliations.position(v=>v==u)+1))
      [#a.name#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if nums.len()>0{super(nums.join(","))}]
      parbreak()
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){pair([Correspondence],a.email)}
    }
    for (i,u) in affiliations.enumerate(){[#super(str(i+1)) #u];parbreak()}
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      pair([Keywords],meta.keywords_list.join("; "))
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let abskeys=("abstract","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusions")
    if abskeys.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      if has(s("abstract-background")) {pair([Background],s("abstract-background"))}
      for (label,k) in (([Purpose],"abstract-objective"),([Design],"abstract-design"),([Methods],"abstract-methods"),([Findings],"abstract-results"),([Conclusions],"abstract-conclusions")) {pair(label,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods],s("methods"))
    field([Rural/urban designation],s("rural-definition"),level:if has(s("methods")){2}else{1})
    field([Ethics approval],s("anonymous-ethics"),level:if has(s("methods")){2}else{1})
    field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
    field([Implications],s("implications"))
  }
  let endnote-counter=counter("rural-endnotes")
  let body-endnotes(body)={
    show footnote:f=>context{
      endnote-counter.step()
      context{let n=endnote-counter.get().first();[#metadata((index:n,body:f.body,location:f.location()))<rural-endnote>#link(label("rural-note-"+str(n)),super(str(n)))]}
    }
    body
  }
  let endnotes()=context{
    let entries=query(<rural-endnote>).map(m=>m.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      for item in entries{block(width:100%,[#metadata(none)#label("rural-note-"+str(item.index))#super(str(item.index)) #item.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table { [appears after References.] }else{[is submitted separately. Select Export mode → Separate figures.]}]}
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
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({for k in ("introduction","conceptual-framework","methods","rural-definition","anonymous-ethics","anonymous-consent","body","results","discussion","conclusions","implications") {s(k)}},only:true)
    if mode=="figures"{replay(image);field([Figures],s("figures"))}
    else{replay(table);field([Tables],s("tables"))}
  }else{
    if mode=="complete" and named{titlepage(with-declarations:true);pagebreak(weak:true)}
    if named and mode!="complete"{titlepage(with-declarations:true)}else if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    if ("introduction","conceptual-framework","methods","rural-definition","anonymous-ethics","anonymous-consent","body","results","discussion","conclusions","implications").any(k=>has(s(k))){body-endnotes(capture-art(body-part()))}
    endnotes()
    refs()
    replay(table)
    field([Tables],s("tables"))
    if mode=="complete"{replay(image);field([Figures],s("figures"))}
    else {
      context{if query(<submission-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
      replay(image,legends:true)
      if has(s("figures")){[Figures are submitted separately. Select Export mode → Separate figures.]}
    }
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
