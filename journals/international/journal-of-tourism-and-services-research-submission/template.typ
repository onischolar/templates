#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let part=m("document_part",d:"manuscript")
  let people=if blind{()}else{meta.authors}
  let font=("Garamond",)+latin-serif
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    p.captions
    p.body
    if has(p.note){block(width:100%,above:0pt,below:0pt,align(center,text(size:10pt,p.note)))}
    p.footnotes
  })
  set page(paper:"a4",margin:(top:91.15pt,bottom:70.9pt,left:56.7pt,right:56.7pt),
    header-ascent:35pt,footer-descent:25pt,header:align(center,{
      set text(font:font,size:11pt)
      set par(first-line-indent:0pt,spacing:0pt,leading:1.65pt)
      text(size:12pt)[JOURNAL OF TOURISM AND SERVICES]
      linebreak()
      if has(m("issue_volume")){[#m("issue_volume"), ]}
      [ISSN 1804-5650 (Online)]
      linebreak()
      text("www.jots.cz")
    }),numbering:"1",number-align:bottom+right)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:35.45pt,justify:true,leading:1.8pt,spacing:1.8pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:13.8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[Graph])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(position:top,separator:[. ])
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:12.65pt)
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let heading-text(x)=number-text(x)
  let flow(x)=if has(x){x;parbreak()}
  let field(label,x)=if has(x){heading(numbering:none,label);flow(x)}
  let author-details(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).join("; ")
  let author-info(a)={
    block(width:100%,text(size:12pt,weight:"bold",a.name))
    if has(author-details(a)){block(width:100%,text(size:11pt,author-details(a)))}
    if has(a.at("present_address",default:"")){block(width:100%,text(size:11pt,[Present address: #a.present_address]))}
    if has(a.at("orcid",default:"")){block(width:100%,text(size:11pt,[ORCID: #a.orcid]))}
  }
  if part=="cover"{
    heading(numbering:none)[Cover letter]
    if not blind{flow(s("cover-letter"))}
    return
  }
  {
    set align(center)
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:27.6pt,text(size:14pt,weight:"bold",meta.title))
    for a in people{author-info(a)}
    if not blind and has(m("present_address")){
      block(width:100%,above:9pt,below:4pt,text(size:11pt,[#strong[Present address details:] #m("present_address")]))
    }
    let dates=(("Received",m("received_date")),("Revision received",m("revision_date")),("Accepted",m("accepted_date"))).filter(x=>has(x.last()))
    if dates.len()>0{block(width:100%,above:13.8pt,text(size:11pt,dates.map(x=>[#x.first(): #x.last()]).join([. ])))}
  }
  if has(s("abstract")) or has(s("abstract-en")){
    set par(first-line-indent:0pt)
    block(width:100%,above:27.6pt,below:1.8pt,strong[Abstract])
    flow((s("abstract"),s("abstract-en")).filter(has).join(parbreak()))
  }
  if meta.keywords_list.len()>0{block(width:100%,above:13.8pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  if has(m("jel_codes")){block(width:100%,above:13.8pt,[#strong[JEL Classification:] #m("jel_codes")])}
  if not blind and has(m("publication_reference")){block(width:100%,above:13.8pt,[#strong[Reference:] #m("publication_reference")])}
  let ai=if blind{s("ai-declaration-blind")}else{s("ai-declaration")}
  let consent=if blind{s("consent-blind")}else{s("consent-participate")}
  let body=s("body")
  let pieces=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
  if has(s("introduction")){
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and heading-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
      pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
    }else{heading[Introduction];flow(s("introduction"))}
  }
  let hi=pieces.position(h=>h.func()==heading and heading-text(h.body).match(regex("(?i)^(methods?|methodology|research methods?|materials and methods)$"))!=none)
  let info=[]
  if has(ai){info+=heading(level:2,numbering:none,[AI use disclosure])+ai+parbreak()}
  if has(consent){info+=heading(level:2,numbering:none,[Informed consent])+consent+parbreak()}
  if has(info) and hi!=none{
    let depth=pieces.at(hi).at("depth",default:1)
    let next=range(hi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)<=depth)
    let stop=if next==none{pieces.len()}else{next}
    flow(pieces.slice(0,stop).join()+parbreak()+info+pieces.slice(stop).join())
  }else{flow(pieces.join());flow(info)}
  if has(s("conclusions")) or has(s("conclusion")){
    heading[Conclusion]
    flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
  }
  s("figures")
  s("tables")
  if not blind{field([Acknowledgements],s("acknowledgements"))}
  field([Funding],if blind{s("funding-blind")}else{s("funding")})
  field([Conflict of interest],if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")})
  if not blind{field([Author contributions],s("author-contributions"));field([Correspondence],s("correspondence"))}
  field([Figure legends],s("figure-legends"))
  field([Data availability],if blind{s("data-availability-blind")}else{s("data-availability")})
  field([Ethical statement],if blind{s("ethics-blind")}else{s("ethics")})
  if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none)[References]
    if has(s("bib_manual")){flow(s("bib_manual"))}
    let entries=slots.bib_entries.enumerate().map(((i,e))=>e+(label:[#(i+1).],))
    oni-bib-default(entries:entries,mode:"grid",leading:1.8pt,entry-spacing:1.8pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  if not blind and (people.len()>0 or has(s("author-biography"))){
    heading(numbering:none)[Brief description of Author/Authors]
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID ID: #a.orcid])}
      if has(author-details(a)){block(width:100%,[Affiliation: #author-details(a)])}
      if has(a.at("email",default:"")){block(width:100%,[Email: #a.email])}
    }
    flow(s("author-biography"))
  }
  field([Supplementary material],s("supplementary-material"))
  field([Supplementary captions],s("supplementary-caption"))
  if not blind and has(s("cover-letter")){
    if part=="complete"{pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    else{block(width:100%,[The cover letter is supplied as a separate export.])}
  }
}
