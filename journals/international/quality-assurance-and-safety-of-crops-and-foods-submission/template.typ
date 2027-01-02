#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:1.8pt,spacing:6pt)
  set par.line(numbering:"1",numbering-scope:"document",number-align:left,number-clearance:10pt) if mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,above:6pt,below:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt)
  let counter-key=counter("qas-table-note")
  show footnote.entry:e=>context{if not query(<qas-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<source-note>).any(m=>m.value==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    counter-key.update(0)
    {
      show footnote:f=>context{
        counter-key.step()
        context{
          let mark=numbering("a",counter-key.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<qas-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let notes=query(<qas-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:4pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
  }else{oni-figure-layout(p)})
  let section(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let statement(t,k)=if has(safe(k)){heading(numbering:none,t);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let marked=people.filter(x=>x.at("corresponding",default:false))
  let fallback=people.find(x=>has(x.at("email",default:"")))
  let corresponding(a)=a in marked or (marked.len()==0 and a==fallback)
  let short(a)={
    let words=a.name.split(" ").filter(has)
    if words.len()==0{return a.name}
    let family=a.at("family_name",default:"")
    let fam=if has(family){family}else{words.last()}
    let first=a.at("given_name",default:"")
    let given=if has(first){first}else if words.len()>1{words.slice(0,-1).join(" ")}else{""}
    let initials=given.split(" ").filter(has).map(x=>upper(x.clusters().first())+".").join(" ")
    if has(initials){initials+" "+fam}else{fam}
  }
  let front()={
    if has(meta.title){
      block(width:100%,sticky:true,below:12pt,align(center,strong(upper(meta.title))))
    }
    if named{
      if people.len()>0{
        block(width:100%,align(center,people.map(a=>[#short(a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", ")))
        for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
        for a in people{
          let details=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
          if details.len()>0 or corresponding(a){
            block([#if corresponding(a){[Corresponding author: ]}#short(a)#if details.len()>0{[: #details.join("; ")]}])
          }
          if has(a.at("present_address",default:"")){block([#short(a): #a.present_address])}
          if has(a.at("note",default:"")){block([#short(a): #a.note])}
        }
      }
      if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
      section([Contact details],"contact-details")
      section([Author note],"author-note")
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let ap=s("appendix")
    let parts=ap.at("children",default:(ap,))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        if starts.len()==0{heading(level:1,[Appendix])}
        parts.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:parts.len())).join()
      }
    }
  }
  if mode=="title"{front();return}
  if mode=="graphical-abstract"{show figure:it=>it.body;s("graphical-abstract");return}
  if mode=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter")};return}
  if mode=="supplement"{section([Supplementary material],"supplementary");refs();return}
  front()
  section([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted(key:x=>lower(str(x))).join("; ")])}
  let body()={
    let doc=s("body")
    let ai=safe("ai-declaration")
    if not has(doc){statement([AI declaration],"ai-declaration");return}
    let nodes=doc.at("children",default:(doc,))
    let method=nodes.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and Methods],[Materials and methods]))
    if method!=none and has(ai){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.at("depth",default:1)==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      block(width:100%,above:6pt,[#strong[AI declaration:] #ai])
      nodes.slice(stop).join()
    }else{doc;statement([AI declaration],"ai-declaration")}
  }
  body()
  s("tables")
  s("figures")
  section([Additional figure legends],"figure-legends")
  section([Additional notes],"notes")
  statement([Competing interests],"competing-interests")
  statement([Data availability],"data-availability")
  statement([Author contributions],"author-contributions")
  if named and (available("acknowledgements") or available("funding")){
    heading(numbering:none)[Acknowledgments]
    if available("acknowledgements"){s("acknowledgements");parbreak()}
    if available("funding"){s("funding");parbreak()}
  }
  if not named and has(safe("funding")){heading(numbering:none)[Funding];safe("funding");parbreak()}
  section([Units],"notation")
  appendix()
  refs()
  if mode=="complete"{
    if available("graphical-abstract"){pagebreak(weak:true);section([Graphical abstract],"graphical-abstract")}
    if available("supplementary"){pagebreak(weak:true);section([Supplementary material],"supplementary")}
    if named and available("cover-letter"){pagebreak(weak:true);section([Cover letter],"cover-letter")}
  }else{
    if available("graphical-abstract"){block([The graphical abstract accompanies the submission as a separate image or PDF.])}
    if available("supplementary"){block([Supplementary material accompanies the manuscript separately. Use the supplementary-material export to include it.])}
    if named and available("cover-letter"){block([The cover letter accompanies the manuscript separately.])}
  }
}
