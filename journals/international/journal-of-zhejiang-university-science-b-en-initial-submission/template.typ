#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k=="data-availability"{k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let lead=7.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:32.6pt*2,top:113.4pt,bottom:82.2pt),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10.5pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(size:10.5pt,weight:"bold")
  show heading.where(level:4):set text(size:10.5pt,style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.at("name",default:"")))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let authors-info()=if named and authors.len()>0{
    block(width:100%,align(center,authors.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x.name==u.name)+1)).join(","))}
      #if a.at("corresponding",default:false){super("*")}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
    for a in authors{
      if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
      if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){block([#a.name#if has(a.at("email",default:"")){[: #a.email]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}])}
      if a.at("corresponding",default:false){if has(g("correspondence_address")){block([Corresponding address: #g("correspondence_address")])};if has(g("telephone")){block([Telephone: #g("telephone")])}}
    }
  }
  let declarations()=if named{
    sect("acknowledgements",[Acknowledgments]);sect("funding",[Funding]);sect("author-contributions",[Author contributions])
    if present("ethics") or present("competing-interests") or g("no_competing_interests",d:false){
      heading(numbering:none)[Compliance with ethics guidelines]
      if present("competing-interests"){s("competing-interests");parbreak()}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.];parbreak()}
      if present("ethics"){s("ethics");parbreak()}
    }
  }
  let title-page()={
    title();authors-info();declarations()
    if named and has(g("disclosure_pdf")){
      pagebreak(weak:true)
      oni-embed-pdf-pages(g("disclosure_pdf"))
    }
  }
  let abstract-front()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if present("abstract") or parts.any(p=>present(p.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}
      parbreak()
    }
    if meta.keywords_list.len()>0{block([*Key words:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context{
    if not query(<jzusb-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("jzusb-table-note").update(0)
    {
      show footnote:f=>{
        counter("jzusb-table-note").step()
        context{
          let mark=numbering("a",counter("jzusb-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jzusb-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<jzusb-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let supplement()={
    set heading(numbering:"A.1")
    counter(heading).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("appendix",[Appendix]);sect("supplementary",[Supplementary information])
  }
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    if mode=="complete" and named{title-page();if present("body") or present("abstract"){pagebreak(weak:true)}}
    title()
    if mode=="manuscript"{authors-info()}
    abstract-front()
    s("body");s("tables");s("figures")
    sect("data-availability",[Data availability])
    if mode=="manuscript"{declarations()}
    sect("ai-disclosure",[Declaration of generative AI use])
    refs()
    if mode=="complete"{supplement()}
    else if present("appendix") or present("supplementary"){block([Supplementary information is supplied separately.])}
  }
}
