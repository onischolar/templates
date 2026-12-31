#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","cover","title-page")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(x=>x.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context {
    if not query(<jphd-body-note>).any(m=>m.value==e.note.location()) and not query(<jphd-source-note>).any(m=>m.value==e.note.location()){e}
  }
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title-page()={
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    if named {
      for a in authors{
        a.name
        parbreak()
        for u in units(a){u;parbreak()}
      }
    }
  }
  let section-abstract()={
    let parts=(([Objectives],"abstract-objective"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
    if has(s("abstract")) or parts.any(x=>has(s(x.at(1)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (l,k) in parts{pair(l,s(k))}
    }
    if has(meta.at("trial_registration",default:"")){block(width:100%,[#box[(#meta.trial_registration)]])}
    pair([Key Words],meta.keywords_list.join("; "))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    if has(s("methods")) or has(s("anonymous-ethics")) or has(s("anonymous-consent")) or has(s("ai-disclosure")){
      heading(numbering:none)[Methods]
      s("methods")
      parbreak()
      field([Ethical approval],s("anonymous-ethics"),level:2)
      field([Informed consent],s("anonymous-consent"),level:2)
      field([AI disclosure],s("ai-disclosure"),level:2)
    }
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"),level:if has(s("discussion")){2}else{1})
  }
  let acknowledgments()={
    let keys=("acknowledgements","funding","financial-disclosure","sponsor-role","conflict-of-interest")
    let value(k)=if named{s(k)}else{s("anonymous-"+k)}
    let co=if has(value("conflict-of-interest")){value("conflict-of-interest")}else if meta.at("conflict_status",default:"unspecified")=="none"{[The authors declare no conflicts of interest.]}else{none}
    if keys.any(k=>has(value(k))) or has(co){
      pagebreak(weak:true)
      heading(numbering:none)[Acknowledgments]
      if has(value("acknowledgements")){value("acknowledgements");parbreak()}
      field([Funding],value("funding"),level:2)
      field([Financial disclosure],value("financial-disclosure"),level:2)
      field([Role of sponsors],value("sponsor-role"),level:2)
      field([Conflicts of Interest],co,level:2)
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let capture(body,only:false,notice:true)={
    show figure:f=>context {
      if f.kind not in (image,table){if not only{f};return}
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      let n=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jphd-art>])
      if not only and notice{[#f.supplement #if n!=none{n} appears after References.]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jphd-art>#if not only and notice{[Unnumbered table appears after References.]}])
    if only {
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jphd-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{
      show footnote:f=>context {
        pdf.artifact([#metadata(f.location())<jphd-body-note>])
        [ (Note: #f.body — JPHD does not accept body footnotes; integrate this note into the text.)]
      }
      body
    }
  }
  let replay(kind,legends:false)=context {
    for (i,p) in query(<jphd-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if not legends and (mode not in ("figures","tables") or i>0){pagebreak(weak:true)}
      let caption=if p.n!=none{block(width:100%,sticky:kind==table,below:5pt,[#strong[#p.supplement #p.n.] #if p.title!=none{p.title}])}
      if legends{caption}
      else if kind==table{caption;p.body}
      else{align(center,p.body);caption}
      if p.translated!=none{p.translated}
      if p.note!=none{block(p.note)}
      if not legends{p.footnotes}
    }
  }
  let supplement()={
    heading(numbering:none)[Supplemental Material for Review]
    if has(meta.title){strong(meta.title);parbreak()}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){s("appendix");parbreak()}
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let cover()={
    if has(meta.title){strong(meta.title);parbreak()}
    field([Cover letter],s("cover-letter"))
    field([Prior or duplicate publication],s("prior-publication"))
    field([Financial or other relationships],s("conflict-of-interest"))
    field([Author approval and contributions],s("author-approval"))
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      pair([Corresponding author],a.name)
      pair([Email],a.at("email",default:""))
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
    }
    if named{
      for a in authors {
        block(breakable:false,width:100%)[#a.name #v(25pt) #line(length:60%)]
      }
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supplement()}
  else if mode in ("figures","tables"){
    title-page()
    heading(numbering:none,if mode=="figures"{[Figures]}else{[Tables]})
    if mode=="tables"{replay(table)}
    capture(body-part(),only:true)
    capture(if mode=="figures"{s("figures")}else{s("tables")},notice:false)
    if mode=="figures"{replay(image)}
    if mode=="figures" and has(s("figure-legends")){field([Figure legends],s("figure-legends"))}
  }else{
    title-page()
    let abs=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or has(meta.at("trial_registration",default:"")) or meta.keywords_list.len()>0
    if abs{pagebreak(weak:true);section-abstract()}
    let body=("introduction","methods","anonymous-ethics","anonymous-consent","ai-disclosure","body","results","discussion","conclusions").any(k=>has(s(k)))
    if body{pagebreak(weak:true);capture(body-part())}
    capture({s("figures");s("tables")},notice:false)
    acknowledgments()
    refs()
    counter(footnote).update(0)
    replay(table)
    context{if query(<jphd-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    replay(image)
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%)[Appendices and supplementary material are submitted separately as Supplemental Material for Review. Select Export mode → Separate supplemental material.]}
    }
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }
}
