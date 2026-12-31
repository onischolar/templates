#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let title=if meta.title==""{"Manuscript"}else{meta.title}
  set document(title:title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:h=>block(width:100%,above:16pt,below:13pt,sticky:true,h)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,[#if it.numbering!=none{[#strong[#it.supplement #it.counter.display(it.numbering)] ]}#it.body])
  set table(inset:(x:4pt,y:3pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:f=>context {if not query(<study-note>).any(m=>m.value.loc==f.note.location()) and not query(<hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("study-note").update(0)
    {
      show footnote:f=>{
        counter("study-note").step()
        context {
          let mark=numbering("a",counter("study-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<study-note>]
        }
      }
      body
    }
    context for m in query(selector(<study-note>).after(start).before(here())){
      block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let section(k,label,l:1)=if has(s(k)){heading(level:l,label);s(k)}
  let aff(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let ident()=if named {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    for x in a {
      block(width:100%,sticky:true,strong(x.name))
      for u in aff(x){block(u)}
      let adr=x.at("address",default:"")
      if has(adr) and adr not in aff(x){block(adr)}
      let current=x.at("present_address",default:"")
      if has(current){block([Present address: #current])}
      let em=x.at("email",default:"")
      if x.at("corresponding",default:false){block([Corresponding author#if has(em){[: #link("mailto:"+em,em)]}])}
      else if has(em){block(link("mailto:"+em,em))}
      let orcid=x.at("orcid",default:"")
      if has(orcid){block([ORCID: #link(if orcid.starts-with("http"){orcid}else{"https://orcid.org/"+orcid},orcid)])}
      if has(x.at("note",default:"")){block(x.note)}
    }
    section("author-note",[Author note])
    section("contact-details",[Correspondence])
    section("acknowledgements",[Acknowledgments])
  }
  let front()={block(width:100%,below:13pt,sticky:true,align(center,text(size:12pt,weight:"bold",title)));ident()}
  let abstract()={
    set par(first-line-indent:0pt)
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if has(s("registration")){section("registration",[Registration],l:2)}
  }
  let appendix()=if has(s("appendix")){
    let x=s("appendix")
    let nodes=x.at("children",default:(x,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1):h=>context block(width:100%,above:16pt,below:13pt,sticky:true,align(center,strong([Appendix #counter(heading).display("A") #if h.body!=[Appendix]{h.body}])))
    if starts.len()==0{heading[Appendix]}
    x
  }
  let body=s("body")
  let nodes=body.at("children",default:(body,))
  let meth=nodes.position(n=>n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","method","materials and methods","methodology","review methods"))
  let insert-ai=if meth!=none and has(s("ai-declaration")){
    let lvl=nodes.at(meth).depth
    let next=nodes.slice(meth+1).position(n=>n.func()==heading and n.depth<=lvl)
    if next==none{nodes.len()}else{meth+1+next}
  }
  let declarations()={
    let entries=(("funding",[Funding]),("competing-interests",[Competing Interests]),("ethics",[Ethics Approval]),("consent-participate",[Consent to Participate]),("consent-publication",[Consent for Publication]),("data-availability",[Data Availability]),("author-contributions",[Author Contributions]))
    let actual=entries.map(x=>(if not named and x.first() in ("competing-interests","ethics","consent-participate","consent-publication","data-availability"){x.first()+"-blind"}else{x.first()},x.last()))
    if has(body) or actual.any(x=>has(s(x.first()))) or (insert-ai==none and has(s("ai-declaration"))){
      heading[Statements and Declarations]
      for (k,l) in actual{
        if k in ("competing-interests","competing-interests-blind") and has(body) and not has(s(k)){heading(level:2,l)}
        else{section(k,l,l:2)}
      }
      if insert-ai==none{section("ai-declaration",[Use of AI-assisted technologies],l:2)}
    }
  }
  let refs()={
    let entries=s("bib_entries")
    let selected=g("included_study_keys").split(regex("\\s*[;\n,]+\\s*")).filter(x=>x!="").dedup()
    if has(s("bibliography")) or has(s("bib_manual")) or selected.len()>0{
      heading[References]
      if selected.len()>0 and entries.any(e=>e.key in selected){block(width:100%,text("* Indicates studies included in the review."))}
      if has(s("bib_manual")){s("bib_manual")}
      if entries.len()>0{
        oni-bib-default(mode:"hanging",hanging-indent:.5in,leading:13pt,entry-spacing:13pt,entries:entries.map(e=>if e.key in selected{(..e,label:text("*"))}else{e}))
      }
      let missing=selected.filter(k=>not entries.any(e=>e.key==k))
      if missing.len()>0{block(width:100%,[Unmatched included-study identifiers: #missing.join(", ").])}
    }
  }
  let supplementary()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    section("supplementary",[Supplementary Information])
  }
  if mode=="title"{front();return}
  if mode=="cover"{if named{heading[Cover Letter];front();s("cover-letter")};return}
  if mode=="supplement"{
    supplementary();if has(s("supplementary")){refs()};return
  }
  front();abstract()
  if insert-ai==none{body}else{
    nodes.slice(0,insert-ai).join()
    block(width:100%,[#strong[Use of AI-assisted technologies.] #s("ai-declaration")])
    nodes.slice(insert-ai).join()
  }
  section("abbreviations",[Abbreviations])
  s("tables");s("figures")
  declarations()
  if mode!="complete" and has(s("supplementary")){block(width:100%,[Supplementary information is supplied separately.])}
  refs()
  appendix()
  if mode=="complete" {
    supplementary()
    if named{section("cover-letter",[Cover Letter])}
  }
}
