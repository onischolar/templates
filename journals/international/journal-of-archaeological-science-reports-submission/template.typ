#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=if g("spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[#strong[#c.supplement#if n!=none{[ #n]}.] #c.body]))
  }
  set table(stroke:(x:none,y:.5pt),align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  let sect(t,k)=if present(k){heading(numbering:none,t);s(k)}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(left,text(size:14pt,weight:"bold",meta.title)))}
  let identity()=if named{
    let affiliations(a)=a.at("affiliation_list",default:()).map(u=>(u.at("department",default:""),u.at("name",default:""),u.at("city",default:""),u.at("state",default:""),u.at("country",default:"")).filter(has).dedup().join(", ")).filter(has).dedup()
    let all=authors.map(affiliations).flatten().dedup()
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    let names=()
    for (i,a) in authors.enumerate(){
      let tags=affiliations(a).map(x=>numbering("a",all.position(u=>u==x)+1)).join(",")
      let here=a.at("present_address",default:"")
      names.push([#a.name#if has(tags){super(tags)}#if i==corr{super("*")}#if has(here){footnote([Present address: #here])}])
    }
    if names.len()>0{block(width:100%,names.join(", "))}
    for (i,u) in all.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors{
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      if has(email) or has(orcid){
        block(width:100%,[#a.name#if has(email){[ — #email]}#if has(orcid){[; ORCID: #orcid]}])
      }
    }
    if corr!=none{block(width:100%,[*Corresponding author:* #authors.at(corr).name#if has(authors.at(corr).at("email",default:"")){[: #authors.at(corr).email]}])}
    sect([Author note],"author-note")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let body-flow()={
    let body=s("body")
    let e=s(safe("ethics"))
    let ai=s(safe("ai-methods"))
    if not has(e) and not has(ai){body}
    else{
      let pieces=body.at("children",default:(body,))
      let i=pieces.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
      let info={if has(e){block([*Ethical approval and permissions:* #e])};if has(ai){block([*AI-assisted methods:* #ai])}}
      if i==none{body;heading(numbering:none,[Methodological disclosures]);info}
      else{pieces.slice(0,i+1).join();info;pieces.slice(i+1).join()}
    }
  }
  let appendix()=if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    show heading.where(level:1):h=>{reset();h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let app=s("appendix")
    let parts=app.at("children",default:(app,))
    if not parts.any(x=>x.func()==heading and x.depth==1){heading(numbering:none,[Appendix A]);counter(heading).update(1);reset()}
    app
  }}
  let disclosures()={
    if named{sect([CRediT authorship contribution statement],"author-contributions")}
    let conflict=safe("conflicts")
    if present(conflict){sect([Declaration of competing interest],conflict)}
    else if g("no_conflicts",d:false){heading(numbering:none,[Declaration of competing interest]);[None.]}
    if named and (present("acknowledgements") or present("funding") or present("ai-declaration")) or not named and present("ai-declaration-blind"){
      heading(numbering:none,[Acknowledgments])
      if named{for k in ("acknowledgements","funding"){if present(k){s(k);parbreak()}}}
      if present(safe("ai-declaration")){s(safe("ai-declaration"));parbreak()}
    }
    sect([Data availability],safe("data-availability"))
    sect([Notes],"notes")
  }
  if mode=="cover"{title();identity();if named{s("cover-letter")}}
  else if mode=="highlights"{title();heading(numbering:none,[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{title();heading(numbering:none,[Graphical abstract]);s("graphical-abstract")}
  else if mode=="supplement"{title();heading(numbering:none,[Supplementary material]);s("supplement");refs()}
  else{
    title();identity()
    set par.line(numbering:if mode=="main"{"1"}else{none},number-clearance:8pt)
    sect([Abstract],"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    body-flow();s("figures");s("tables")
    if has(g("word_count")){block([Word count: #g("word_count")])}
    disclosures();appendix();refs()
    if mode=="complete"{{
      set par.line(numbering:none)
      sect([Highlights],"highlights")
      sect([Graphical abstract],"graphical-abstract")
      sect([Supplementary material],"supplement")
      if named{sect([Cover letter],"cover-letter")}
    }}
    else if present("supplement"){block([Supplementary material accompanies the manuscript as a separate file.])}
  }
}
