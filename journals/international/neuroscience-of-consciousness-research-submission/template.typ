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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:none))
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show:oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    let alt=graphic-alt(p.body).filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ")).dedup()
    if p.kind==image{block(above:4pt,[#strong[Alt text:] #if alt.len()>0{alt.join("; ")}else{[A description of this figure for readers who cannot see it is needed.]}])}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(label);flow(s(k))}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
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
    if correspondents.len()>0 or has(m("correspondence_address")) or has(m("correspondence_email")){
      heading[Correspondence]
      for a in correspondents{
        block(a.name)
        for k in ("address","email"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
      }
      if has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
      if has(m("correspondence_email")){block(width:100%,m("correspondence_email"))}
    }
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)}
    else{flow(s("bib_manual"))}
  }
  let statements()={
    field([Author contributions],safe("author-contributions"))
    let ack=s(safe("acknowledgements"))
    let ai=s(safe("ai-declaration"))
    if has(ack) or has(ai){
      heading[Acknowledgements]
      flow(ack)
      if has(ai){block(width:100%,[#strong[AI use disclosure:] #ai])}
    }
    let fund=s(safe("funding"))
    if has(fund){heading[Funding];flow(fund)}
    else if m("funding_status")=="none"{heading[Funding];flow([No funding was received.])}
    field([Data availability],safe("data-availability"))
    let coi=s(safe("conflict-of-interest"))
    if has(coi){heading[Conflict of interest];flow(coi)}
    else if m("conflict_status")=="none"{heading[Conflict of interest];flow([None declared.])}
    field([Ethics approval],safe("ethics"))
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
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    title(t:[Supplementary material])
    flow(s("supplementary"))
    field([Supplementary captions],"supplementary-caption")
  }
  let submission-details()={
    title(t:[Submission details])
    field([Significance statement],"significance-statement")
    field([Cover letter],safe("cover-letter"))
    field([AI use disclosure],safe("ai-declaration"))
    field([Suggested reviewers],safe("suggested-reviewers"))
  }
  if part=="submission-details"{submission-details();return}
  if part=="supplement"{supplement();refs();return}
  title()
  identity()
  if has(m("word_count")){block([Word count: #m("word_count")])}
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let body=s("body")
  let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
  let names=(introduction:"(?i)^introduction$",methods:"(?i)^(methods?|methodology|methods? and materials|materials and methods?)$",results:"(?i)^results$",discussion:"(?i)^discussion$",combined:"(?i)^results and discussion$",conclusion:"(?i)^(conclusions?|summary|summary and conclusions?)$")
  let buckets=(:)
  let heads=(:)
  let current="introduction"
  for node in nodes{
    let key=if node.func()==heading and node.depth==1{names.keys().find(k=>number-text(node.body).match(regex(names.at(k)))!=none)}
    if key!=none{
      current=key
      if not heads.keys().contains(key){heads.insert(key,node)}
    }else{buckets.insert(current,buckets.at(current,default:[])+node)}
  }
  let sections=(("introduction",[Introduction],("introduction",)),("methods",[Methods and Materials],("methods",)),("results",[Results],("results",)),("combined",[Results and Discussion],()),("discussion",[Discussion],("discussion",)),("conclusion",[Conclusions],("summary","conclusion","conclusions")))
  for (key,label,fields) in sections{
    let material=(fields.map(s)+(buckets.at(key,default:[]),)).filter(has)
    if material.len()>0{
      if heads.keys().contains(key){heads.at(key)}else{heading(label)}
      flow(material.join(parbreak()))
    }
  }
  flow(s("tables"));flow(s("figures"))
  field([Figure legends],"figure-legends")
  statements()
  if part!="complete"{
    let notices=()
    if has(s("supplementary")) or has(s("supplementary-caption")){notices+=([Supplementary material is supplied as a separate file.],)}
    if has(s("significance-statement")){notices+=([The significance statement is supplied separately during submission.],)}
    if notices.len()>0{flow(notices.join([ ]))}
  }
  refs()
  appendix()
  if part=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if has(s("significance-statement")) or has(s(safe("cover-letter"))) or has(s(safe("suggested-reviewers"))){pagebreak(weak:true);submission-details()}
  }
}
