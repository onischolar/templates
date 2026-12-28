#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let lang = m("lang_code", default: "en")
  let ja = lang.starts-with("ja")
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let units = authors.map(a => {
    let us = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if us.len() > 0 { us } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: "")))
  let art = m("article_type",default:"Full Paper")
  let compact = art in ("Note","Express Letter")
  let serif = if ja { zh-serif } else { ("Times New Roman",)+latin-serif }
  let sans = if ja { zh-sans } else { ("Arial",)+latin-sans }
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",columns:2,margin:(top:32mm,bottom:22mm,x:15.5mm),
    header:context {
      set text(font:sans,size:9pt)
      if counter(page).get().first()==1 {
        block(width:100%,stroke:(bottom:.6pt),inset:(bottom:4pt),grid(columns:(1fr,auto),text(size:11pt,[Journal of the Ceramic Society of Japan]),[JCS-Japan]))
      } else { [JCS-Japan] }
    },
    footer:context align(right,counter(page).display("1")),footer-descent:65%,numbering:none)
  set columns(gutter:6mm)
  set text(font:serif,size:10pt,lang:if ja {"ja"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:9pt,all:false),leading:1.5pt,spacing:1.5pt,justify:true)
  set par.line(numbering:"1",number-clearance:6pt,numbering-scope:"document")
  set heading(numbering:if compact{none}else{"1.1"})
  show heading:set text(font:sans,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10pt)
  set math.equation(numbering:"(1)")
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure:set block(above:8pt,below:8pt)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par.line(numbering:none)
  let front = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if has(m("title")) {
      if has(art){text(font:sans,size:9.5pt,weight:"bold",art)}
      v(5pt)
      text(size:16pt,weight:"regular",m("title"))
    }
    if authors.len()>0 {
      v(6pt)
      text(size:11pt,authors.enumerate().map(((i,a))=>{
        let nums=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false){super("†")}]
      }).join([, ]))
      v(3pt)
      if orgs.len()>0 {text(size:9pt,orgs.enumerate().map(((i,u))=>[#super(str(i+1)) #u]).join(linebreak()))}
      if has(m("present_address")){text(size:9pt,[† Present address: #m("present_address")])}
    }
    if has(s("abstract")){
      v(6pt)
      block(width:100%,text(size:10pt,weight:"bold",s("abstract")))
    }
    let keys=m("keywords_list",default:())
    if keys.len()>0 {v(3pt);text(font:sans,size:9pt,[*Keywords:* #keys.join(", ")])}
  }
  place(top,scope:"parent",float:true,clearance:14pt,block(width:100%,front))
  if contacts.len()>0{
    footnote(numbering:_=>"",contacts.map(a=>[† Corresponding author: #a.at("name",default:""); E-mail: #a.email]).join([; ]))
    counter(footnote).update(0)
  }
  if has(s("body")){s("body")}
  if not blind and has(s("acknowledgements")){
    heading(numbering:none,if ja{[謝辞]}else{[Acknowledgement]})
    s("acknowledgements")
  }
  if has(s("bibliography")){
    heading(numbering:none,if ja{[文献]}else{[References]})
    render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)
  }
  if has(s("appendix")){
    heading(numbering:none,if ja{[付録]}else{[Appendix]})
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    s("appendix")
  }
  if has(s("toc-graphic")){
    pagebreak(weak:true)
    set page(columns:1)
    set par.line(numbering:none)
    heading(numbering:none,[Table of Contents Graphic])
    show figure.where(kind:image):set figure(numbering:none)
    s("toc-graphic")
  }
}
