#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  set figure.caption(separator:[ ])
  show:oni-figures.with(layout:p=>{
    if p.kind==image{
      p.body
      if p.number!=none{block(width:100%,p.number)}
      if p.title!=none or p.translated!=none or p.note!=none{
        pdf.artifact([#metadata((number:p.number,title:p.title,translated:p.translated,note:p.note))<jns-legend>])
      }
      p.footnotes
    }else{
      let captions={p.words;p.captions}
      if p.above{captions};p.body;if not p.above{captions}
      if p.note!=none{block(p.note)};p.footnotes
    }
  })
  let part(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let identity()=if named{
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      let orgs=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let details=orgs+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in marked or (marked.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    part([Contact details],"contact-details")
  }
  let title-page()={
    let kind=meta.at("article_type",default:"research")
    block(width:100%,below:10pt,text(style:"italic",("research":"Research article","review":"Review article","letter":"Short letter").at(kind)))
    block(width:100%,below:16pt,sticky:true,text(size:16pt,weight:"bold",meta.title))
    identity()
    part([Title note],if named{"source-note"}else{"source-note-blind"})
    if named{part([Author note],"author-note")}
    if has(meta.at("short_title",default:"")){v(1fr);block([*Abbreviated title:* #meta.at("short_title")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let legends(start,manual:false)=context{
    let entries=query(selector(<jns-legend>).after(start).before(here())).map(x=>x.value)
    if entries.len()>0 or (manual and present("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends]
      for e in entries{block(width:100%,[#if e.number!=none{strong(e.number)} #e.title]);if e.translated!=none{block(e.translated)};if e.note!=none{block(e.note)}}
      if manual{s("figure-legends")}
    }
  }
  let supplement()=context{
    let start=here()
    block(width:100%,strong(meta.title));block([Journal of Nonlinear Science]);identity()
    heading(numbering:none)[Supplementary information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part([Supplementary material captions],"supplementary-caption")
    legends(start)
  }
  if mode=="title"{title-page();return}
  if mode=="supplement"{supplement();refs();return}
  title-page();pagebreak(weak:true)
  context{
    let start=here()
    {set par(leading:15.6pt,spacing:15.6pt);part([Abstract],"abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{part([AI use declaration],if named{"ai-declaration"}else{"ai-declaration-blind"})};x}
    if stop==none{part([AI use declaration],if named{"ai-declaration"}else{"ai-declaration-blind"})}
    s("figures");s("tables")
    if present("appendix"){{set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0);s("appendix")}}
    if named{part([Acknowledgments],"acknowledgements")}
    for (label,k) in (([Funding],"funding"),([Competing interests],"conflicts"),([Ethics approval],"ethics"),([Consent],"consent"),([Author contributions],"author-contributions"),([Data availability],"data-availability")){part(label,if named{k}else{k+"-blind"})}
    part([Additional notes],"notes")
    if mode!="complete" or not present("supplement"){part([Supplementary material captions],"supplementary-caption")}
    if present("supplement") and mode=="main"{block([Supplementary information is supplied separately.])}
    refs();legends(start,manual:true);part([Table legends],"table-legends")
    if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  }
}
