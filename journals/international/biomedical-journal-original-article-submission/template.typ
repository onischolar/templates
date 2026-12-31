#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","competing-interests"){k+"-blind"}else{k},default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table.cell:set par(leading:lead,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,sticky:true,below:12pt,align(center,[#text(size:16pt,weight:"bold",meta.title)#if mode in ("manuscript","complete") and present("abbreviations"){footnote([Abbreviations: #s("abbreviations")])}]))}
  let sect(k,h)=if present(k){heading(numbering:none,h);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.at("name",default:"")))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let authors-info()=if named and authors.len()>0{
    block(width:100%,below:8pt,align(center,authors.enumerate().map(((i,a))=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x.name==u.name)+1)).join(","))}
      #if a.at("corresponding",default:false){super("*")}
      #if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u.name])}
    for (i,a) in authors.enumerate(){
      if has(a.at("address",default:"")){block([Address (#a.name): #a.address])}
      if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){block([#a.name#if has(a.at("email",default:"")){[: #a.email]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}])}
      if a.at("corresponding",default:false){if has(g("correspondence_address")){block([Corresponding address: #g("correspondence_address")])};if has(g("telephone")){block([Telephone: #g("telephone")])}}
    }
  }
  let declarations()={
    if named{
      sect("acknowledgements",[Acknowledgements])
      if present("funding"){sect("funding",[Funding])}else if g("no_funding",d:false){heading(numbering:none)[Funding];[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.];parbreak()}
      sect("author-contributions",[Author contributions]);sect("ethics",[Ethics approval]);sect("consent",[Consent])
    }
    sect("data-availability",[Data availability])
    if present("body") or present("abstract") or present("competing-interests") or (named and g("no_competing_interests",d:false)){
      heading(numbering:none)[Declarations of interest]
      if present("competing-interests"){s("competing-interests");parbreak()}else if named and g("no_competing_interests",d:false){[Declarations of interests: none.];parbreak()}
    }
    sect("ai-disclosure",[Declaration of generative AI])
  }
  let title-page()={title();authors-info()}
  let abstract-front()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Material and methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if present("abstract") or parts.any(p=>present(p.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}
      parbreak()
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if present("summary") or present("summary-background") or present("summary-contribution"){
      heading(numbering:none)[Summary]
      if present("summary"){s("summary");parbreak()}
      if present("summary-background"){block(width:100%,[#strong[Scientific background on the subject] #s("summary-background")])}
      if present("summary-contribution"){block(width:100%,[#strong[What this study adds to the field] #s("summary-contribution")])}
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context{
    if not query(<bj-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("bj-table-note").update(0)
    {
      show footnote:f=>{
        counter("bj-table-note").step()
        context{
          let mark=numbering("a",counter("bj-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<bj-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<bj-table-note>).after(start).before(here())){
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
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){
        heading(numbering:none)[Appendix A]
        counter(heading).update(1)
        part=1
      }
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    sect("supplementary",[Supplementary material])
  }
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="highlights"{s("highlights")}
  else{
    title();authors-info()
    abstract-front()
    s("body");s("tables");s("figures")
    declarations()
    appendices()
    refs()
    if mode=="complete"{supplement();sect("highlights",[Highlights])}
    else{if present("supplementary"){block([Supplementary information is supplied separately.])};if present("highlights"){block([Highlights are supplied separately.])}}
  }
}
