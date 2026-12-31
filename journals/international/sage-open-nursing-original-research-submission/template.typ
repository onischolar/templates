#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named = not meta.is_blind and (mode in ("complete","title-page","cover","manuscript"))
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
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
    field([Acknowledgments],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"conflict-of-interest"),([Funding],"funding"),([Data availability],"data-availability")) {
      heading(level:2,numbering:none,label)
      if has(s(k)){s(k)}

      else{[Not applicable]}
      parbreak()
    }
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
      if has(a.at("present_address",default:"")){pair([Present address],a.present_address)}
      if a.at("corresponding",default:false) and has(a.at("address",default:"")){pair([Correspondence address],a.address)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Additional present address information],"present_address")) {pair(label,meta.at(k,default:""))}
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let abskeys=("abstract","abstract-introduction","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusions")
    if abskeys.any(k=>has(s(k))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      pair([Introduction],(s("abstract-introduction"),s("abstract-background")).filter(has).join([ ]))
      pair([Objective(s)],s("abstract-objective"))
      pair([Methods],(s("abstract-design"),s("abstract-methods")).filter(has).join([ ]))
      pair([Results],s("abstract-results"))
      pair([Conclusion],s("abstract-conclusions"))
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let methodextras()={
    field([Ethics approval],if named and has(s("ethics")){s("ethics")}else{s("anonymous-ethics")},level:2)
    field([Informed consent],if named and has(s("consent")){s("consent")}else{s("anonymous-consent")},level:2)
  }
  let body-part()={
    let defs=(
      ([Introduction],"introduction",([Introduction],[Background],[INTRODUCTION])),
      ([Review of Literature],"literature-review",([Review of Literature],[Literature Review],[Literature review])),
      ([Methods],"methods",([Methods],[Method],[Methodology],[METHODS])),
      ([Results],"results",([Results],[RESULTS])),
      ([Discussion],"discussion",([Discussion],[DISCUSSION])),
      ([Strengths and Limitations],"strengths-limitations",([Strengths and Limitations],[Strengths and limitations],[Limitations])),
      ([Implications for Practice],"implications",([Implications for Practice],[Implications for practice],[Implications])),
      ([Conclusions],"conclusions",([Conclusions],[Conclusion],[CONCLUSIONS])),
    )
    let doc=s("body")
    let parts=if has(doc){doc.at("children",default:(doc,))}else{()}
    let indices=defs.map(d=>parts.position(el=>el.func()==heading and el.depth==1 and el.body in d.at(2)))
    let emit(i)={
      let (l,k,_)=defs.at(i)
      let extra=if i==1 {has(s("conceptual-framework"))}else if i==2 {has(if named {s("ethics")}else{s("anonymous-ethics")}) or has(if named {s("consent")}else{s("anonymous-consent")})}else{false}
      if has(s(k)) or extra {
        heading(l)
        if has(s(k)){s(k);parbreak()}
        if i==1{field([Conceptual framework],s("conceptual-framework"),level:2)}
        if i==2{methodextras()}
      }
    }
    if not indices.any(x=>x!=none){
      emit(0);emit(1);emit(2)
      if has(doc){oni-run-in-headings(doc);parbreak()}
      for n in range(3,defs.len()){emit(n)}
    }else{
      let handled=()
      let current=none
      for (j,el) in parts.enumerate(){
        let i=indices.position(x=>x==j)
        if i!=none{
          if current==2{methodextras()}
          for n in range(i){if indices.at(n)==none and n not in handled{emit(n);handled.push(n)}}
          el
          if has(s(defs.at(i).at(1))){s(defs.at(i).at(1));parbreak()}
          if i==1{field([Conceptual framework],s("conceptual-framework"),level:2)}
          handled.push(i)
          current=i
        }else{el}
      }
      if current==2{methodextras()}
      for n in range(defs.len()){if n not in handled and indices.at(n)==none{emit(n)}}
    }
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let base=oni-parts(f)
      let p=if base==none {(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{base}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table { [appears after References.] }else{[appears after References.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,num:none,supplement:[Table]))<submission-art>#if not only {[Unnumbered table appears after References.]}])
    if only {
      set heading(bookmarked:false,outlined:false)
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
      if not legends{item.footnotes}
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
    capture-art({body-part();s("tables");s("figures")},only:true)
    if mode=="figures"{replay(image);field([Figure legends],s("figure-legends"))}
    else{replay(table)}
  }else{
    if named {titlepage(with-declarations:true);pagebreak(weak:true)}
    if has(meta.title){block(width:100%,align(center,strong(meta.title)))}
    abstract-part()
    if ("abstract","abstract-introduction","abstract-background","abstract-objective","abstract-design","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) and ("body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true);if has(meta.title){block(width:100%,align(center,strong(meta.title)))}}
    capture-art(body-part())
    refs()
    capture-art({s("tables");s("figures")},only:true)
    replay(table)
    replay(image)
    field([Figure legends],s("figure-legends"))
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{[Supplementary material is submitted separately.]}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
