#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let part=m("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:none)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(label);flow(s(k))}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
      if units.len()>0{block(width:100%,units.join("; "))}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
    }
    let correspondents=people.filter(a=>a.at("corresponding",default:false))
    if correspondents.len()>0 or has(m("correspondence_address")) or has(m("correspondence_phone")){
      heading[Correspondence]
      for a in correspondents{
        block(a.name)
        for k in ("address","email","phone"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
      }
      if has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
      if has(m("correspondence_phone")){block(width:100%,m("correspondence_phone"))}
    }
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
  }
  let disclosures()={
    let ack=s(safe("acknowledgements"))
    let ai=s(safe("ai-declaration"))
    if has(ack) or has(ai){
      heading[Acknowledgements]
      flow(ack)
      if has(ai){block(width:100%,[#strong[AI use disclosure:] #ai])}
    }
    heading[Pre-registration statement]
    flow(s(safe("preregistration")))
    heading[Funding statement]
    if has(s(safe("funding"))){flow(s(safe("funding")))}
    else if m("funding_status")=="none"{flow([This research received no specific grant from any funding agency, commercial or not-for-profit sectors.])}
    heading[Data Availability statement]
    flow(s(safe("data-availability")))
    heading[Competing interests]
    if has(s(safe("conflict-of-interest"))){flow(s(safe("conflict-of-interest")))}
    else if m("conflict_status")=="none"{flow([The author(s) declare none.])}
    field([Author contributions],safe("author-contributions"))
  }
  let title-page()={
    title()
    identity()
    if has(m("running_title")){block(width:100%,[Short title: #m("running_title")])}
    if has(m("word_count")){block([Word count: #m("word_count")])}
    if named{disclosures()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)}
    else{flow(s("bib_manual"))}
  }
  let content()={
    let body=s("body")
    let intro=s("introduction")
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let first=nodes.find(n=>n.func()==heading)
    if has(intro) and first!=none and lower(number-text(first.body))=="introduction"{
      for node in nodes{node;if node==first{flow(intro)}}
      parbreak()
    }else{flow(intro);flow(body)}
    field([Method],"methods")
    field([Results],"results")
    field([Discussion],"discussion")
    let end=(s("conclusion"),s("conclusions")).filter(has)
    if end.len()>0{heading[Conclusions];flow(end.join(parbreak()))}
    field([Ethics approval],safe("ethics"))
    flow(s("tables"));flow(s("figures"))
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if part=="manuscript"{block(width:100%,align(center,if f.kind==table{[TABLE #n HERE]}else{[FIGURE #n HERE]}))}
  }
  let bare(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<submission-art> #if part=="manuscript"{[An unnumbered table is supplied in the separate tables file.]}])
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:bare
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-note>])}
      let nodes=content.fields().at("children",default:(content,))
      pdf.artifact(nodes.filter(n=>n.func()!=footnote).join())
    }else{content}
  }
  let deferred(kind,legends:false)=context{
    let items=query(<submission-art>).map(x=>x.value).filter(p=>p.kind==kind)
    if legends and items.len()>0{heading[Figure legends]}
    for (i,p) in items.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
      if kind==image and not legends{align(center,p.body)}
      else{
        if p.title!=none{block(width:100%,sticky:true,p.title)}
        if kind==table{
          p.body
        }
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
        if p.footnotes!=none{p.footnotes}
        if kind==image{
          let alt=graphic-alt(p.body).filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ")).dedup()
          if alt.len()>0{block(width:100%,[#strong[Alt text:] #alt.join("; ")])}
        }
      }
    }
  }

  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    flow(s("appendix"))
  }
  let supplement()={
    title(t:[Supplementary material])
    appendix()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    flow(s("supplementary"))
    field([Supplementary captions],"supplementary-caption")
  }
  if part=="title-page"{title-page();return}
  if part=="supplement"{supplement();refs();return}
  if part=="cover-letter"{title(t:[Cover letter]);field([Cover letter],safe("cover-letter"));return}
  if part in ("tables-file","figures-file","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-note>).any(m=>m.value==e.note.location()){e}}
    capture(content(),source-only:true)
    if part=="tables-file"{deferred(table)}
    else if part=="figures-file"{deferred(image)}
    else{deferred(image,legends:true);field([Additional figure legends],"figure-legends")}
    return
  }
  if part=="complete"{title-page();pagebreak(weak:true)}
  title()
  if part!="complete" and named{identity();if has(m("running_title")){block([Short title: #m("running_title")])}}
  if has(s("abstract")){
    if named and part!="complete" and people.len()>0{pagebreak(weak:true)}
    heading[Abstract]
    {set par(first-line-indent:0pt);flow(s("abstract"))}
  }
  if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  if has(s("body")) and has(s("abstract")){pagebreak(weak:true)}
  if part=="complete"{content()}
  else{capture(content())}
  if part=="complete"{field([Additional figure legends],"figure-legends")}
  else{
    context{let items=query(<submission-art>).map(x=>x.value);if items.any(p=>p.kind==table){flow([Tables are provided in a separate file.])};if items.any(p=>p.kind==image){flow([Figures and legends are provided in separate files.])}}
    if has(s("figure-legends")){flow([Additional figure legends are supplied separately.])}
    if ("appendix","supplementary","supplementary-caption").any(k=>has(s(k))){flow([Appendices and supplementary material are supplied in the separate supplemental file.])}
    if named and (people.len()>0 or ("preregistration","funding","data-availability","conflict-of-interest","acknowledgements","ai-declaration","author-contributions").any(k=>has(s(k))) or m("funding_status")=="none" or m("conflict_status")=="none"){disclosures()}
  }
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  if part=="complete" and ("appendix","supplementary","supplementary-caption").any(k=>has(s(k))){pagebreak(weak:true);supplement()}
  if part=="complete" and has(s(safe("cover-letter"))){pagebreak(weak:true);field([Cover letter],safe("cover-letter"))}
}
