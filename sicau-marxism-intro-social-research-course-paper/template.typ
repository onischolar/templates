#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let cn = (..zh-serif, ..latin-serif).dedup()
  let hei = zh-sans
  let kai = zh-kai
  let body-size = 12pt
  let line-gap = 6pt
  let body-line = body-size + line-gap
  let sec(k) = slots.at(k, default: [])
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let title = meta.at("title", default: "")
  let person(a) = {
    let major = a.at("major", default: "")
    let student = a.at("student_id", default: "")
    (major, a.at("name", default: ""), student).filter(x => x != "" and x != none).join("　")
  }
  let names = authors.map(person).filter(x => x != "")
  set document(title: title, author: authors.map(a => a.at("name", default: "")).filter(x => x != ""))
  set page(paper:"a4", margin:25.4mm, header:counter(footnote).update(0),
    footer:align(center, context text(font:cn, size:10.5pt, counter(page).display("1"))))
  set text(font:cn, lang:"zh", size:body-size, top-edge:body-size, bottom-edge:0pt, overhang:false)
  set par(first-line-indent:(amount:24pt,all:true), leading:line-gap, spacing:line-gap, justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote.entry: set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry: set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set block(above:body-line,below:body-line)
  show figure.where(kind:image):set place(clearance:body-line)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
  show figure.caption:set text(font:cn,size:10.5pt,top-edge:10.5pt)
  set table(stroke:(_,y)=>(top:if y == 0 {.7pt}else{none},bottom:if y == 0 {.4pt}else{none}),
    inset:(x:5pt,y:3pt))
  show table:set text(font:cn,size:10.5pt,top-edge:10.5pt)
  show table:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:(..nums)=>{
    let ns = nums.pos()
    if ns.len()==1 { numbering("一、",ns.last()) }
    else if ns.len()==2 { numbering("（一）",ns.last()) }
    else if ns.len()==3 { numbering("1.",ns.last()) }
    else { numbering("（1）",ns.last()) }
  })
  show heading:it=>context {
    let num = if it.numbering==none {[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    let size = if it.level==1 {14pt}else{12pt}
    block(sticky:true,above:8pt,below:6pt, width:100%, {
      set par(first-line-indent:0pt,justify:false,leading:line-gap,spacing:line-gap)
      text(font:cn,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",[#num#it.body])
    })
  }
  if title!="" {
    block(width:100%,below:8pt,sticky:true, {
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      align(center,text(font:hei,size:16pt,top-edge:16pt,bottom-edge:0pt,weight:"bold",title))
    })
  }
  if names.len()>0 {
    block(width:100%,above:6pt,below:8pt,sticky:true,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      align(center,text(font:cn,size:14pt,top-edge:14pt,bottom-edge:0pt,names.join("；")))
    })
  }
  let abstract = sec("abstract")
  let keywords = meta.at("keywords_list",default:())
  if abstract!=[] {text(font:kai,[摘要：#abstract]); parbreak()}
  if keywords.len()>0 {text(font:kai,[关键词：#keywords.join("；")]); parbreak()}
  sec("body")
  let entries=slots.at("bib_entries",default:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[参考文献])
    set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt); slots.at("bib_manual", default: none)}
    if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:5pt,entry-spacing:5pt)}
  }
  if sec("appendix")!=[] {heading(level:1,numbering:none,[附录]);sec("appendix")}
}
