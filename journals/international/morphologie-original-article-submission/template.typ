#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let main=mode in ("main","complete")
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set figure.caption(separator:[: ])
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:f=>context{if not query(<morph-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("morph-table-note").update(0)
    {
      show footnote:f=>{
        counter("morph-table-note").step()
        context{let mark=numbering("a",counter("morph-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<morph-table-note>]}
      }
      body
    }
    context{for m in query(selector(<morph-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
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
  let field(k,label,private:false)=if (not private or named) and has(s(k)){heading(numbering:none,label);s(k)}
  let declared(k,label,empty:false,statement:none)=if has(safe(k)) or named and empty{
    heading(numbering:none,label)
    if has(safe(k)){safe(k)}else if statement!=none{statement}
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=align(center,strong(meta.title))
  let identities()=if named and authors.len()>0{
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}]).join([, ]);parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
    if has(m("correspondence_address")){m("correspondence_address");parbreak()}
  }
  let front()={title();identities();if has(s("abbreviations")){footnote(s("abbreviations"));parbreak()}}
  let abs()={
    let labels=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or labels.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in labels{if has(s(k)){[#strong(label): #s(k)];parbreak()}}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let notes()={
    if named and has(s("acknowledgements")){heading(numbering:none,[Acknowledgements]);s("acknowledgements")}
    declared("author-contributions",[Author contributions])
    declared("funding",[Funding],empty:m("no_funding",d:false),statement:[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])
    declared("competing-interests",[Declaration of competing interest],empty:true,statement:if m("no_conflicts",d:false){[Declarations of interest: none.]})
    declared("data-availability",[Data availability])
    declared("ai-writing",[Declaration of AI and AI-assisted technologies in the writing process])
  }
  let body()={
    let v=s("body")
    let p=if has(v){v.at("children",default:(v,))}else{()}
    let i=p.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","material and methods","materials and methods","methodology"))
    let stop=if i==none{p.len()}else{let n=p.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{p.len()}else{i+1+n}}
    let extra()=if has(safe("ethics")){if i==none{heading[Methods]};heading(level:2)[Ethical statement];safe("ethics")}
    for (n,e) in p.enumerate(){if n==stop{extra()};e}
    if stop==p.len(){extra()}
    s("tables");s("figures")
    if has(s("glossary")){heading(numbering:none,[Glossary]);s("glossary")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Appendix]}
    a
  }
  let supp()=if has(s("supplementary")){
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let ga()=if has(s("graphical-abstract")){set figure(numbering:none);s("graphical-abstract")}
  let hs()=if has(s("highlights")){heading(numbering:none,[Highlights]);s("highlights")}
  let cover()=if named and has(s("cover-letter")){heading(numbering:none,[Cover letter]);title();s("cover-letter")}
  if mode=="title-page"{front()}
  else if mode=="graphical-abstract"{ga()}
  else if mode=="highlights"{hs()}
  else if mode=="cover-letter"{cover()}
  else if mode=="declarations"{if named{s("declarations-form")}}
  else if mode=="supplement"{title();supp();refs()}
  else{
    front();abs();counter(heading).update(0);body();notes();refs();appendix()
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);ga()}
      if has(s("highlights")){pagebreak(weak:true);hs()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
      if named and has(s("declarations-form")){pagebreak(weak:true);s("declarations-form")}
    }else if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
  }
}
