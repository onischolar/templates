#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: none)=meta.at(k,default:default)
  let slot(k)=slots.at(k,default:none)
  let has(k)=slot(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=get("document_mode",default:"manuscript")
  let part(k,h,always:false,allowed:true)=if allowed and (always or has(k)){
    heading(numbering:none,outlined:false,h)
    slot(k)
    parbreak()
  }
  let unit(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(unit).filter(x=>x!="").dedup()
  let institutions=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,weight:"regular",style:"italic")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:1.8pt,spacing:3pt,justify:false)
  let title()={
    if meta.title!=""{block(width:100%,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(institutions.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in institutions.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.slice(0,1)}
      for a in contacts{[Correspondence: #a.name#if a.at("email",default:"")!=""{[; #link("mailto:"+a.email,a.email)]}];parbreak()}
      if get("correspondence_address",default:"")!=""{get("correspondence_address");parbreak()}
    }
  }
  let ga()={
    if has("graphical-abstract"){
      slot("graphical-abstract")
      counter(figure.where(kind:image)).update(1)
    }
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none,outlined:false)[References]
    if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:5pt)}
    else{slot("bib_manual")}
  }
  let supplemental()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1")
    part("appendix","Appendix")
    part("supporting-information","Electronic Supplementary Material")
  }
  let manuscript()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    ga()
    slot("body");slot("figures");slot("tables")
    part("acknowledgements","Acknowledgments",allowed:named)
    part("funding","Funding",allowed:named)
    part("author-contributions","Authors’ contributions: CRediT",allowed:named)
    if named{part("competing-interests","Conflict of interest",always:true)}
    else{heading(numbering:none)[Conflict of interest];slot("competing-interests-blind")}
    part("ai-declaration","Artificial intelligence (AI) – assisted technology",always:true)
    part("ethics","Ethics statement")
    part("informed-consent","Statement of informed consent")
    refs()
  }
  if mode=="graphical-abstract"{ga()}
  else if mode=="supplement"{
    title()
    heading(numbering:none)[EXCLI Journal]
    supplemental()
    refs()
  }else{
    title()
    manuscript()
    if mode=="review-copy"{supplemental()}
    else if has("appendix") or has("supporting-information"){[Electronic supplementary material is supplied separately.]}
  }
}
