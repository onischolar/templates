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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:false) and part in ("main","complete"){"1"}else{none},numbering-scope:"document",number-align:left)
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
    let degrees=str(g("author_degrees")).split(";")
    for (i,a) in authors.enumerate(){
      [#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}];parbreak()
      if has(a.at("present_address",default:"")){[Present address: #a.present_address];parbreak()}
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in contacts{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}];parbreak()}
    if has(g("correspondence_address")){g("correspondence_address");parbreak()}
    if has(g("correspondence_phone")){g("correspondence_phone");parbreak()}
  }
  let front()={title();align(center,[Original Article]);identities();if named{field("author-note",[Author note])}}
  let abstract()={
    field("key-message",[Key Message])
    let labels=(("abstract-introduction",[Introduction]),("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or labels.any(x=>has(s(x.first()))) or has(safe("abstract-registration")) or has(safe("abstract-dataset")){
      head([Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in labels{if has(s(k)){[#strong(label): #s(k)];parbreak()}}
      if has(safe("abstract-registration")){[*Registration:* #safe("abstract-registration")];parbreak()}
      if has(safe("abstract-dataset")){[*Data repository:* #safe("abstract-dataset")];parbreak()}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let confirmed=str(g(if named{"confirmed_declarations"}else{"confirmed_declarations_blind"})).split(regex("\\s*;\\s*"))
  let declaration(k,label,options:())={
    heading(level:2,numbering:none,label)
    if has(safe(k)){safe(k)}
    else{for (key,value) in options{if key in confirmed{value;break}}}
  }
  let declarations()={
    head([Declarations])
    declaration("authorship",[Authorship])
    declaration("ethics",[Ethics Approval and Clinical Trial Registration])
    declaration("consent-publication",[Consent for Publication],options:(("consent-na",[Not applicable.]),))
    declaration("competing-interests",[Competing Interests],options:(("competing-none",[The authors declare that they have no competing interests.]),))
    declaration("funding",[Funding and Role of the Funder or Sponsor],options:(("fund-none",[No funding was received for this work.]),("fund-na",[Not applicable.])))
    declaration("data-availability",[Data Availability],options:(("data-na",[Not applicable.]),))
    declaration("ai-declaration",[AI Use],options:(("ai-none",[No AI-assisted technologies were used in the preparation of this manuscript.]),))
    heading(level:2,numbering:none,[Acknowledgments])
    if has(safe("acknowledgements")){safe("acknowledgements")}else if "ack-none" in confirmed{[None.]}
    if has(safe("ai-writing")){heading(level:3,numbering:none,[AI-assisted writing]);safe("ai-writing")}
  }
  let body()={
    let v=s("body")
    let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let i=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology"))
    let stop=if i==none{nodes.len()}else{let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{i+1+n}}
    let add()=if has(safe("ethics-methods")) or has(safe("ai-research")){
      if i==none{head([Methods])}
      if has(safe("ethics-methods")){heading(level:2,numbering:none,[Ethical statement]);safe("ethics-methods")}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dpc-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:[]))<dpc-art>])
    if only{
      show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dpc-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:f=>context{if not query(<dpc-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<dpc-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("dpc-table-note").update(0)
    {
      show footnote:f=>{
        counter("dpc-table-note").step()
        context{let mark=numbering("a",counter("dpc-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<dpc-table-note>]}
      }
      body
    }
    context{for m in query(selector(<dpc-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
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
  let replay(kind)=context{
    for p in query(<dpc-art>).map(m=>m.value).filter(x=>x.kind==kind){
      let cap=if p.n!=none or p.title!=none{[#if kind==table{[Table]}else{[Figure]} #p.n. #p.title]}else{none}
      if kind==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        table-body(p.body)
      }else{align(center,p.body);if cap!=none{block(width:100%,above:6pt,cap)}}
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
  let cover()=if named{head([Cover letter]);title();identities();s("cover-letter");field("ai-cover-letter",[AI disclosure])}
  if part=="title-page"{front()}
  else if part=="cover-letter"{cover()}
  else if part=="supplement"{title();supplement();refs()}
  else if part in ("figures","tables"){
    capture([#s("body")#s("tables")#s("figures")],only:true)
    head(if part=="figures"{[Figures]}else{[Tables]})
    replay(if part=="figures"{image}else{table})
  }else{
    front();abstract()
    capture([#body()#s("tables")#s("figures")])
    declarations();refs()
    replay(table);replay(image)
    field("figure-legends",[Figure legends])
    appendices()
    if part=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supplement()}
      if named and (has(s("cover-letter")) or has(s("ai-cover-letter"))){pagebreak(weak:true);cover()}
    }else if has(s("supplementary")){[Supplementary material is supplied separately.]}
  }
}
