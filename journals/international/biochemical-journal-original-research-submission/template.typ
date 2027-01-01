#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"bold")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  set table(stroke:none,inset:5pt,align:left+top)
  let section(k,title)=if has(s(k)){heading(numbering:none,outlined:false,title);s(k)}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let title()=if has(meta.title){block(width:100%,below:12pt,text(size:18pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(units).flatten().dedup()
  let title-page()={
    title()
    if authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(aff.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[ #super(str(i+1)) #u])}
      if authors.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
      for a in authors{
        if has(a.at("email",default:"")){block([#a.name: #link("mailto:"+a.email,a.email)])}
        if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
        if has(a.at("present_address",default:"")){block([Present address — #a.name: #a.present_address])}
        if has(a.at("note",default:"")){block([#a.name — #a.note])}
      }
    }
    if has(g("running_title")){block([*Running title:* #g("running_title")])}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:8.7pt,entry-spacing:4pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let declarations()={
    if named{section("author-contributions",[CRediT Author Contribution]);section("acknowledgements",[Acknowledgements])}
    else if has(safe("author-contributions")){heading(numbering:none)[CRediT Author Contribution];safe("author-contributions")}
    if has(safe("competing-interests")) or (named and g("no_conflicts",d:false)){
      heading(numbering:none,outlined:false)[Competing interests]
      if has(safe("competing-interests")){safe("competing-interests")}
      else if g("no_conflicts",d:false){[The authors have no competing interests to declare.]}
    }
    if has(safe("funding")) or (named and g("no_funding",d:false)){
      heading(numbering:none,outlined:false)[Funding]
      if has(safe("funding")){safe("funding")}else{[No funding was received.]}
    }
  }
  let appendix()={
    if not has(s("appendix")){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none,outlined:false)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  let supp()={
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{title();if named{s("cover-letter")};return}
  if mode=="response"{title();if named{s("reviewer-response")};return}
  if mode=="supplement"{title();supp();return}
  title-page()
  let doc=s("body")
  let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
  let top(e)=e.func()==heading and e.depth==1
  let at=nodes.position(e=>top(e) and lower(number-text(e.body)) in ("methods","materials and methods","methodology","subjects and methods","experimental procedures"))
  let cut=if at==none{nodes.len()}else{range(at+1,nodes.len()).find(i=>top(nodes.at(i)))}
  let end=if cut==none{nodes.len()}else{cut}
  let methods=if at==none{()}else{nodes.slice(at,end)}
  let rest=if at==none{nodes}else{nodes.slice(0,at)+nodes.slice(end)}
  let conclusion=rest.position(e=>top(e) and lower(number-text(e.body)) in ("conclusion","conclusions"))
  let boundary=if conclusion==none{rest.len()}else{conclusion}
  rest.slice(0,boundary).join()
  if methods.len()>0{methods.join()}
  else if has(safe("ethics-statement")) or has(safe("consent")) or has(safe("ai-research")){heading(numbering:none)[Materials and methods]}
  if has(safe("ethics-statement")){heading(level:2,numbering:none)[Ethics];safe("ethics-statement")}
  if has(safe("consent")){heading(level:2,numbering:none)[Consent];safe("consent")}
  if has(safe("ai-research")){heading(level:2,numbering:none)[Use of AI in research];safe("ai-research")}
  rest.slice(boundary).join()
  if named or has(safe("data-availability")){heading(numbering:none,outlined:false)[Data Availability Statement];safe("data-availability")}
  if has(safe("ai-writing")){heading(numbering:none)[AI-assisted writing];safe("ai-writing")}
  section("abbreviations",[Abbreviations])
  section("glossary",[Glossary])
  declarations()
  s("tables")
  s("figures")
  section("figure-legends",[Additional figure legends])
  refs()
  appendix()
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if mode=="complete"{
    if has-si{pagebreak(weak:true);supp()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    if named and has(s("reviewer-response")){pagebreak(weak:true);section("reviewer-response",[Response to reviewers])}
  }else{
    if has-si{notice([Supporting information is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){notice([The response to reviewers is supplied separately.])}
  }
}
