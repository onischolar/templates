#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let part=g("document_part",d:"main")
  let revision=g("stage",d:"initial")=="revision"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and part in ("main","complete"){"1"}else{none},numbering-scope:"document",number-align:left)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,t)
  let field(k,l)=if has(s(k)){head(l);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{let e=authors.find(a=>has(a.at("email",default:"")));if e!=none{contacts=(e,)}}
  let title()=align(center,strong(meta.title))
  let identities()=if named and authors.len()>0{
    for (i,a) in authors.enumerate(){
      [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}];parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in contacts{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}];parbreak()}
    if has(g("correspondence_address")){g("correspondence_address");parbreak()}
    if has(g("correspondence_phone")){g("correspondence_phone");parbreak()}
  }
  let field-safe(k,lab)=if has(safe(k)){[*#lab:* #safe(k)];parbreak()}
  let front()={
    title()
    if has(g("running_title")){[*Running title:* #g("running_title")];parbreak()}
    identities()
    if named{field("author-note",[Author note]);parbreak()}
    field-safe("acknowledgements",[Acknowledgments])
    field-safe("ai-writing",[AI-assisted writing])
    field-safe("author-contributions",[Author Contributions])
    field-safe("funding",[Funding])
    field-safe("competing-interests",[Conflict of Interest])
    field-safe("ethics",[Ethics approval])
    field-safe("consent-publication",[Consent])
    field-safe("permissions-reproduction",[Permissions])
    field-safe("registration",[Registration])
    field-safe("data-availability",[Data availability])
  }
  let abstract()={
    field("abstract",[Abstract]);parbreak()
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let body()={
    show footnote:f=>context{[#metadata(f.location())<brx-inline-note>(#f.body)]}
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let i=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology"))
    let stop=if i==none{nodes.len()}else{let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{i+1+n}}
    let add()=if has(safe("permissions")) or has(safe("ai-research")){
      if i==none{head([Methods])}
      if has(safe("permissions")){heading(level:2,numbering:none,[Permissions]);safe("permissions")}
      if has(safe("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);safe("ai-research")}
    }
    for (j,n) in nodes.enumerate(){if j==stop{add()};n}
    if stop==nodes.len(){add()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let capture(content,only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<brx-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:[]))<brx-art>])
    if only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<brx-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:f=>context{if not query(<brx-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<brx-hidden-note>).any(m=>m.value==f.note.location()) and not query(<brx-inline-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("brx-table-note").update(0)
    {
      show footnote:f=>{
        counter("brx-table-note").step()
        context{let mark=("†","‡","§","¶").at(calc.rem(counter("brx-table-note").get().first()-1,4));[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<brx-table-note>]}
      }
      body
    }
    context{for m in query(selector(<brx-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let replay(kind,legends-only:false)=context{
    for p in query(<brx-art>).map(m=>m.value).filter(x=>x.kind==kind){
      let cap=if p.n!=none or p.title!=none{[#if kind==table{[Table]}else{[Figure]} #p.n. #p.title]}else{none}
      if kind==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        table-body(p.body)
      }else{if not legends-only{align(center,p.body)};if cap!=none{block(width:100%,above:6pt,cap)}}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let appendices()=if has(s("appendix")){
    let ap=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not ap.at("children",default:(ap,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    ap
  }
  let supplement()=if has(s("supplementary")){
    head([Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let cover()=if named{head([Cover letter]);title();s("cover-letter");}
  let ga()={
    set figure(numbering:none)
    field("graphical-abstract",[Graphical Abstract])
    field("graphical-abstract-text",[Short abstract])
  }
  if part=="title-page"{front()}
  else if part=="cover-letter"{cover()}
  else if part=="graphical-abstract"{ga()}
  else if part=="appendix"{title();appendices();refs()}
  else if part=="supplement"{title();supplement();refs()}
  else if part in ("figures","tables"){
    capture([#s("body")#s("tables")#s("figures")],only:true)
    head(if part=="figures"{[Figures]}else{[Tables]})
    replay(if part=="figures"{image}else{table})
  }else{
    front();abstract()
    if revision{capture([#body()#s("tables")#s("figures")])}
    else{body();s("tables");s("figures")}
    refs()
    if revision{replay(table);replay(image,legends-only:part!="complete")}
    field("figure-legends",[Figure legends])
    if part=="complete"{
      appendices()
      if has(s("supplementary")){pagebreak(weak:true);supplement()}
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);ga()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else{
      if has(s("appendix")){[Appendices are supplied separately.];parbreak()}
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
    }
  }
}
