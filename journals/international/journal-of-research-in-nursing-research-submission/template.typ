#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named= not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,first-line-indent:0pt)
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
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Acknowledgments],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    heading(numbering:none)[Statements and Declarations]
    let ethical=if has(s("ethical-permissions")){s("ethical-permissions")}else{s("ethics")}
    field([Ethical considerations],if has(ethical){ethical}else{[Not applicable]},level:2)
    field([Additional ethical details],if has(s("ethical-permissions")){s("ethics")}else{none},level:2)
    field([Consent to participate],if has(s("consent")){s("consent")}else{[Not applicable]},level:2)
    field([Consent for publication],if has(s("consent-publication")){s("consent-publication")}else{[Not applicable]},level:2)
    field([Declaration of conflicting interest],if has(s("conflict-of-interest")){s("conflict-of-interest")}else{[Not applicable]},level:2)
    field([Funding statement],if has(s("funding")){s("funding")}else{[Not applicable]},level:2)
    field([Data availability],if has(s("data-availability")){s("data-availability")}else{[Not applicable]},level:2)
    field([Author biographies],s("author-biographies"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    pair([Running head],meta.at("running_title",default:""))
    let jobs=meta.at("author_job_titles",default:"").split(";")
    for (i,a) in authors.enumerate() {
      [#a.name#if i < jobs.len() and has(jobs.at(i)){[, #jobs.at(i)]}]
      parbreak()
      for u in units(a){u;parbreak()}
    }
    if named {
      let a=authors.find(a=>a.at("corresponding",default:false))
      if a!=none{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Background],("abstract-background",)), ([Aims],("abstract-objective",)), ([Methods],("abstract-design","abstract-methods")), ([Results],("abstract-results",)), ([Conclusions],("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Trial registration date],meta.at("trial_registration_date",default:""))
    pair([Trial start date],meta.at("trial_start_date",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Literature Review],s("literature-review"))
    field([Methodology],s("methods"))
    field([Ethics approval],s("anonymous-ethics"),level:if has(s("methods")){2}else{1})
    field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Strengths and limitations],s("limitations"),level:if has(s("discussion")){2}else{1})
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
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table{[appears after References.]}else{[is submitted separately. Select Export mode → Separate figures.]}]}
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
  else if mode=="plain-language"{field([Plain language title],s("plain-language-title"));field([Plain language summary],s("plain-language-summary"))}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({for k in ("introduction","conceptual-framework","literature-review","methods","anonymous-ethics","anonymous-consent","body","results","discussion","limitations","conclusions","implications") {s(k)}},only:true)
    if mode=="figures"{replay(image);field([Figures],s("figures"))}
    else{replay(table);field([Tables],s("tables"))}
  }else{
    if named{titlepage(with-declarations:true);pagebreak(weak:true)}
    if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    if has(s("plain-language-title")) or has(s("plain-language-summary")){if mode=="complete"{field([Plain language title],s("plain-language-title"));field([Plain language summary],s("plain-language-summary"))}else{[Plain language title and summary are submitted separately. Select Export mode → Plain language summary.]}}
    if ("introduction","conceptual-framework","literature-review","methods","anonymous-ethics","anonymous-consent","body","results","discussion","limitations","conclusions","implications").any(k=>has(s(k))){capture-art(body-part())}
    field([Key points],s("key-points"))
    refs()
    replay(table)
    field([Tables],s("tables"))
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if mode=="complete"{replay(image);field([Figures],s("figures"))}
    else if has(s("figures")){[Figures are submitted separately. Select Export mode → Separate figures.]}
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
