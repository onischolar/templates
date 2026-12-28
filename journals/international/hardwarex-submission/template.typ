#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("ethics-statement","ethics-statement-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    }
  }

  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)

  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:11pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  heading(numbering:none,outlined:false)[Article information]
  if has(meta.title) {
    block(below:9pt,text(weight:"bold",size:16pt,meta.title))
  }

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(left,text(size:11pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(left,text(size:10pt,[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(left,text(size:10pt,[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

  if meta.keywords_list.len()>0 {block(above:7pt,below:5pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  sec("abstract",[Abstract])

  let rows = (("Hardware name", "hardware_name"), ("Subject area", "subject_area"), ("Hardware type", "hardware_type"), ("Closest commercial analog", "commercial_analog"), ("Open-source license", "license"), ("Cost of hardware", "cost"), ("Source file repository", "repository"))
  heading(numbering:none,outlined:false)[Specifications table]
  table(columns:(32%,68%),align:left+top,
    stroke:(x:.5pt,y:.5pt),inset:(x:5pt,y:5pt),
    table.header([*Field*],[*Value*]),
    ..rows.map(((label,key))=>([ #label ],if has(g(key)){g(key)}else{[]})).flatten()
  )

  sec("hardware-context",[Hardware in context])
  heading(numbering:none,outlined:false)[Hardware description]
  slots.body
  sec("design-files",[Design files summary])
  sec("materials",[Bill of materials])
  sec("build-instructions",[Build instructions])
  sec("operation-instructions",[Operation instructions])
  sec("validation",[Validation and characterization])

  if has(s("limitations")){sec("limitations",[Limitations])}
  sec("ethics-statement",[Ethics statement])
  if not meta.is_blind {
    sec("cr-edit",[CRediT author statement])
    sec("funding",[Funding])
    sec("competing-interests",[Declaration of competing interest])
  }
  sec("appendix",[Supplementary material])
  if not meta.is_blind {sec("acknowledgements",[Acknowledgements])}
  bib(size:10pt,lead:3pt)
}
