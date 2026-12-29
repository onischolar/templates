#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=if named{k}else{k+"-blind"}
  let part=m("document_part",d:"manuscript")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:none)
  set text(font:("Calibri","Carlito")+latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:8.31pt,spacing:8.31pt,justify:true)
  set heading(numbering:(..n)=>{
    let v=n.pos()
    if v.len()==1{str(v.first())+"."}else{v.map(str).join(".")}
  })
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading:set align(left)
  show heading:set par(justify:false)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>block(width:100%,above:9pt,below:5pt,sticky:true,align(left,emph(h.body)))
  set list(marker:[▪])
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption: it=>context{
    block(width:100%,sticky:it.position==top,align(left,[#strong[#it.supplement #it.counter.display(it.numbering):] #it.body]))
  }
  set table(align:left+top,inset:4pt,stroke:.5pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:8.31pt,spacing:8.31pt)
  show table:t=>align(center,block(width:15.8cm,breakable:true,t))
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none)
  show footnote:f=>[ (#f.body) ]
  show footnote.entry:none
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(numbering:none,label);flow(s(k))}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,strong(meta.title)))}
  let identity()=if named{
    set par(justify:false)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      if units.len()>0{block(width:100%,units.join("; "))}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
    }
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
  }
  let content()={
    let b=s("body")
    let intro=s("introduction")
    let nodes=if has(b){b.fields().at("children",default:(b,))}else{()}
    let first=nodes.find(x=>x.func()==heading)
    if has(intro){
      if first!=none and number-text(first.body).match(regex("(?i)^(introduction|background)$"))!=none{
        for n in nodes{n;if n==first{flow(intro)}}
        parbreak()
      }else{heading[Introduction];flow(intro);flow(b)}
    }else{flow(b)}
    for (label,k) in (([Methods],"methods"),([Results],"results"),([Discussion],"discussion")){
      if has(s(k)){heading(label);flow(s(k))}
    }
    let end=(s("conclusion"),s("conclusions")).filter(has)
    if end.len()>0{heading[Conclusions];flow(end.join(parbreak()))}
    flow(s("tables"));flow(s("figures"))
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
  let declarations()={
    field([Acknowledgements],safe("acknowledgements"))
    field([Funding],safe("funding"))
    field([Conflict of interest],safe("conflict-of-interest"))
    field([Data availability],safe("data-availability"))
    field([Author contributions],safe("author-contributions"))
    heading(numbering:none)[Ethics Statement]
    if has(s(safe("ethics"))){flow(s(safe("ethics")))}
    else if m("ethics_status")=="none"{flow([No ethical clearance was required for this research.])}
    heading(numbering:none)[Use of AI Statement]
    if has(s(safe("ai-declaration"))){flow(s(safe("ai-declaration")))}
    else if m("ai_status")=="none"{flow([No AI tools were used in developing this paper.])}
  }
  if part=="title-page"{title();identity();return}
  title()
  identity()
  if has(s("abstract")){flow([#strong[Abstract:] #s("abstract")])}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  content()
  appendix()
  {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    field([Additional material],"supplementary")
    field([Supplementary captions],"supplementary-caption")
  }
  if has(s("body")) or has(s("abstract")) or ("ethics","ethics-blind","ai-declaration","ai-declaration-blind","acknowledgements","funding").any(k=>has(s(k))) or m("ethics_status")=="none" or m("ai_status")=="none"{declarations()}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:8.31pt,entry-spacing:8.31pt,hanging-indent:0pt)}
    else{flow(s("bib_manual"))}
  }
}
