#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("competing-interests", "competing-interests-blind"), ("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(key)=slots.at(key,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let name-line()={
    if authors.len()>0{
      block(width:100%,below:5pt,authors.map(a=>{
        let marks=unit(a).map(u=>numbering("a",units.position(b=>b==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in contacts{if a.at("email",default:"")!=""{[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}}
    }
  }
  let part(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n))
  let fig-size=9pt
  show figure.caption:set text(size:fig-size)
  show table:set text(size:fig-size)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  let lead=if meta.at("review_spacing",default:false){9pt}else{4pt}
  set page(paper:"a4",margin:(x:32mm,y:28mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular")
  show heading.where(level:1):it=>{
    if it.numbering!=none {counter(math.equation).update(0)}
    it
  }
  if has(meta.title){block(width:100%,below:16pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  {
    set par(first-line-indent:0pt,justify:false)
    name-line()
  }
  part("abstract",[Abstract])
  if has(meta.at("msc",default:"")){block(below:8pt,[*Mathematics Subject Classification:* #meta.msc])}
  if meta.keywords_list.len()>0{block(below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  slots.body
  if named{part("funding",[Funding]);part("acknowledgements",[Acknowledgements])}
  part("data-availability",[Data availability])
  part("competing-interests",[Competing interests])
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
    s("appendix")
  }
  if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:16pt)}
}
