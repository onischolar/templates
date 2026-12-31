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
  let lead=8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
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
    let families=g("author_surnames").split(regex("[ \t]*;[ \t]*"))
    let display(i,a)={
      let family=families.at(i,default:"")
      if has(family){
        let name=a.name
        let chars=name.clusters()
        let count=family.clusters().len()
        if count<=chars.len() and lower(chars.slice(0,count).join(""))==lower(family) and (count==chars.len() or chars.at(count)==" "){upper(family)+chars.slice(count).join("")}
        else if count<=chars.len() and lower(chars.slice(chars.len() - count).join(""))==lower(family) and (count==chars.len() or chars.at(chars.len() - count - 1)==" "){chars.slice(0,chars.len() - count).join("")+upper(family)}
        else{name}
      }else{a.name}
    }
    block(width:100%,below:8pt,align(center,authors.enumerate().map(((i,a))=>[
      #display(i,a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x.name==u.name)+1)).join(","))}
      #if a.at("corresponding",default:false){super("*")}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u.name])}
    for (i,a) in authors.enumerate(){
      if has(a.at("present_address",default:"")){block([Present address (#display(i,a)): #a.present_address])}
      if has(a.at("address",default:"")){block([Address (#display(i,a)): #a.address])}
      if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){block([#display(i,a)#if has(a.at("email",default:"")){[: #a.email]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}])}
      if a.at("corresponding",default:false){if has(g("correspondence_address")){block([Corresponding address: #g("correspondence_address")])};if has(g("telephone")){block([Telephone: #g("telephone")])}}
    }
  }
  let declarations()={
    if named{sect("acknowledgements",[Acknowledgements]);sect("funding",[Funding]);sect("author-contributions",[Author contributions])}
    sect("data-availability",[Data availability])
    if present("competing-interests") or (named and g("no_competing_interests",d:false)) or (named and (present("ethics") or present("consent"))) or present("body"){
      heading(numbering:none)[Compliance and ethics]
      if present("competing-interests"){s("competing-interests");parbreak()}else if named and g("no_competing_interests",d:false){[The authors declare no conflict of interest.];parbreak()}
      if named{if present("ethics"){s("ethics");parbreak()};if present("consent"){s("consent");parbreak()}}
    }
    sect("ai-disclosure",[Declaration of generative AI])
  }
  let title-page()={title();authors-info()}
  let abstract-front()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context{
    if not query(<sces-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-body(body)=context{
    let start=here()
    counter("sces-table-note").update(0)
    {
      show footnote:f=>{
        counter("sces-table-note").step()
        context{
          let mark=numbering("a",counter("sces-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sces-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<sces-table-note>).after(start).before(here())){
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
  else if mode=="cover-letter"{if named{title();authors-info();sect("cover-letter",[Cover letter])}}
  else{
    title();authors-info()
    abstract-front()
    s("body");s("tables");s("figures")
    declarations()
    refs()
    sect("supplementary-information",[Supporting information])
    if mode=="complete"{supplement();if named{sect("cover-letter",[Cover letter])}}
    else{if present("appendix") or present("supplementary"){block([Supplementary information is supplied separately.])};if named and present("cover-letter"){block([Cover letter is supplied separately.])}}
  }
}
