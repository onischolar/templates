#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let ns=author-units(a).map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if ns.len()>0{super(ns.join(","))}]
  })
  let review=get("article_type")=="review"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:70.9pt,y:42.55pt),header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  let front(b,size,gap,bold:false)=block(width:100%,above:gap,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    text(b,size:size,weight:if bold{"bold"}else{"regular"})
  })
  front([Title Page],14pt,0pt,bold:true)
  if names.len()>0{front(names.join([, ]),12pt,6pt)}
  front(meta.title,16pt,9pt,bold:true)
  if units.len()>0{
    front(units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak()),12pt,7pt)
  }
  if primary!=none{
    front([*Corresponding author:* #primary.name#if get("corresponding_address")!=""{[, #get("corresponding_address")]}#if primary.at("email",default:"")!=""{[, #link("mailto:"+primary.email,primary.email)]}],12pt,4pt)
  }
  let field(title,value)=if value!=""{front([#strong(title) #value],12pt,3pt)}
  field([Running head:],get("running_head"))
  field([Word count:],get("word_count"))
  context{
    let n=query(figure.where(kind:image)).len()+query(figure.where(kind:table)).len()
    if n>0{field([Number of Tables and Figures:],str(n))}
  }
  field([Number of Video(s):],get("video_count"))
  field([Number of Supplementary Materials:],get("supplement_count"))
  if not meta.is_blind{field([Author contributions:],get("contributions"))}
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:16pt,weight:"bold")
  show heading:set block(above:10pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,style:"italic")
  let parts=("abstract_objectives","abstract_methods","abstract_results","abstract_conclusions").map(get)
  if "abstract" in slots or parts.any(x=>x!=""){
    heading[Abstract]
    if parts.any(x=>x!=""){
      let titles=if review{([Background:],[Content:],[Summary:],[Outlook:])}else{([Objectives:],[Methods:],[Results:],[Conclusions:])}
      for (i,t) in parts.enumerate(){field(titles.at(i),t)}
    }else{slots.abstract}
    let kw=meta.at("keywords_list",default:())
    if kw.len()>0{field([Keywords:],kw.slice(0,calc.min(6,kw.len())).join("; "))}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:.35pt,inset:3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let prose(c) = {
    set par(first-line-indent:(amount:1em,all:true))
    c
  }
  prose(slots.body)
  if "appendix" in slots{heading[Appendix];prose(slots.appendix)}
  if not meta.is_blind and "acknowledgements" in slots{heading[Acknowledgments];slots.acknowledgements}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)
  }
  context{
    let items=query(figure).filter(f=>f.kind in (image,table) and f.caption!=none)
    if items.len()>0{
      heading[Figures and Tables & Legends]
      for f in items{
        let label=if f.kind==image{"Figure"}else{"Table"}
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        block(width:100%,[#link(f.location(),label+" "+str(n)+":") #f.caption.body])
      }
    }
  }
  let decl=(( [Research funding:],if meta.is_blind{""}else{get("funding")}),
    ([Competing interests:],get(if meta.is_blind{"anonymous_disclosures"}else{"disclosures"})),
    ([Data availability:],get(if meta.is_blind{"anonymous_data_availability"}else{"data_availability"})),
    ([Ethical approval:],get(if meta.is_blind{"anonymous_ethical_approval"}else{"ethical_approval"})),
    ([Informed consent:],get(if meta.is_blind{"anonymous_informed_consent"}else{"informed_consent"})))
  if decl.any(((k,v))=>v!=""){
    heading[Ethical and Legal Declarations]
    for (k,v) in decl{field(k,v)}
  }
}
