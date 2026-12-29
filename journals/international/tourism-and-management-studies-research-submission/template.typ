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
  let sp=m("second_language",d:"pt")=="es"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Calibri","Carlito")+latin-sans,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.63pt,spacing:6pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:9pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:3.63pt,spacing:3.63pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none)
  show footnote:f=>[ (#f.body) ]
  show footnote.entry:none
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(numbering:none,label);flow(s(k))}
  let titles()={
    if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,strong(meta.title)))}
    if has(m("title_secondary")){block(width:100%,below:6pt,sticky:true,align(center,strong(m("title_secondary"))))}
  }
  let identity()=if named{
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
  let abstract()={
    let main=(s("abstract"),s("abstract-en")).filter(has).join(parbreak())
    if has(main){block(width:100%,sticky:true,strong([Abstract]));flow(main)}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    let translated=(s("abstract-secondary"),s(if sp{"abstract-es"}else{"abstract-pt"})).filter(has).join(parbreak())
    if has(translated){block(width:100%,sticky:true,strong(if sp{[Resumen]}else{[Resumo]}));{set text(lang:if sp{"es"}else{"pt"});flow(translated)}}
    if has(m("keywords_secondary")){block(width:100%,[#strong(if sp{[Palabras clave:]}else{[Palavras-chave:]}) #m("keywords_secondary")])}
    let other=s(if sp{"abstract-pt"}else{"abstract-es"})
    if has(other){
      block(width:100%,sticky:true,strong(if sp{[Resumo]}else{[Resumen]}))
      {set text(lang:if sp{"pt"}else{"es"});flow(other)}
    }
  }
  let body()={
    let material=s("body")
    let pieces=if has(material){material.fields().at("children",default:(material,))}else{()}
    let names=(introduction:"(?i)^introduction$",literature:"(?i)^(literature review|theoretical background)$",methods:"(?i)^(methods?|methodology|materials and methods)$",results:"(?i)^results$",discussion:"(?i)^discussion$",combined:"(?i)^results and discussion$",conclusions:"(?i)^(conclusions?|summary)$",theory:"(?i)^theoretical implications$",practical:"(?i)^practical implications$",limitations:"(?i)^limitations$",future:"(?i)^(suggestions for future research|future research|directions for future research)$")
    let buckets=(:)
    let heads=(:)
    let current="introduction"
    for p in pieces{
      let key=if p.func()==heading{names.keys().find(k=>number-text(p.body).match(regex(names.at(k)))!=none)}
      if key!=none{
        current=key
        if not heads.keys().contains(key){heads.insert(key,p)}
      }else{buckets.insert(current,buckets.at(current,default:[])+p)}
    }
    let material(k,fields)= (fields.map(s)+(buckets.at(k,default:[]),)).filter(has).join(parbreak())
    let top=(( "introduction",[Introduction],("introduction",)),("literature",[Literature Review],("literature-review",)),("methods",[Methodology],("methods",)),("results",[Results],("results",)),("combined",[Results and Discussion],()),("discussion",[Discussion],("discussion",)))
    for (k,label,fields) in top{
      let value=material(k,fields)
      if has(value){
        if heads.keys().contains(k){heads.at(k)}else{heading(level:1,label)}
        flow(value)
      }
    }
    let conclusions=material("conclusions",("conclusion","conclusions"))
    let sub=(("theory",[Theoretical Implications],("theoretical-implications",)),("practical",[Practical Implications],("practical-implications",)),("limitations",[Limitations],("limitations",)),("future",[Suggestions for Future Research],("future-research",)))
    if has(conclusions) or sub.any(x=>has(material(x.at(0),x.at(2)))){
      heading(level:1)[Conclusions]
      flow(conclusions)
      for (k,label,fields) in sub{
        let value=material(k,fields)
        if has(value){heading(level:2,label);flow(value)}
      }
    }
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
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:3.63pt,entry-spacing:6pt,hanging-indent:12.7mm)}
    else{flow(s("bib_manual"))}
  }
  if part=="title-page"{titles();identity();return}
  titles()
  identity()
  abstract()
  body()
  field([Acknowledgements],safe("acknowledgements"))
  field([Funding],safe("funding"))
  field([Data availability statement],safe("data-availability"))
  field([Conflict of interest],safe("conflict-of-interest"))
  field([AI use disclosure],safe("ai-declaration"))
  field([Author contributions],safe("author-contributions"))
  field([Ethics approval],safe("ethics"))
  appendix()
  {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Additional material],"supplementary")
    field([Supplementary captions],"supplementary-caption")
  }
  refs()
}
