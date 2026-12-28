#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let v = meta.at(k, default: default)
    if v == none { default } else { v }
  }
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let units = authors.map(a => {
    let list = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if list.len() > 0 { list } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let orcids=authors.enumerate().filter(((i,a))=>has(a.at("orcid",default:"")))
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper:"a4", columns:2, margin:(left:26mm,right:26mm,top:33mm,bottom:42mm),header:none,footer:none,numbering:none)
  set columns(gutter:8mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:5mm,all:false),leading:1.5pt,spacing:1.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(sticky:true,above:10pt,below:10pt)
  show heading.where(level:1): set text(size:13pt)
  show heading.where(level:1): set block(above:24pt,below:12pt)
  show heading.where(level:1): it => upper(it)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:2): set block(above:11pt,below:11pt)
  show heading.where(level:3): set text(size:11pt)
  show heading.where(level:4): set text(size:10pt)
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:5): set heading(numbering:none)
  set figure(gap:7pt)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:9pt,weight:"regular",style:"normal")
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,justify:true)
  show figure: set block(above:12pt,below:12pt)
  show table.cell: set par(first-line-indent:0pt,leading:1.5pt)
  set footnote.entry(clearance: 5pt,gap:2pt)
  show footnote.entry: set text(size:9pt)
  set math.equation(numbering:"(1)")
  show math.equation: set block(above:10pt,below:10pt)
  let caption(c) = layout(size => {
    let h = measure(c,width:size.width).height
    if h <= 11pt { align(center,c) } else { block(width:100%,c) }
  })
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:7pt,caption(p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      block(width:100%,above:7pt,caption(p.captions))
    }
    if p.note != none { block(width:100%,above:3pt,p.note) }
    p.footnotes
  })
  let lead(label,value) = {
    if has(value) {
      grid(columns:(20mm,1fr),align:(left+top,left+top),strong(label),{
        set par(first-line-indent:0pt,leading:2pt,justify:true)
        value
      })
    }
  }
  let front = {
    set par(first-line-indent:0pt,justify:false,spacing:2pt,leading:2pt)
    if has(m("title")) { align(center,text(size:15pt,weight:"bold",m("title"))) }
    if authors.len()>0 {
      v(24pt)
      align(center,text(size:11pt,authors.enumerate().map(((i,a))=>{
        let ns=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if ns.len()>0 {super(ns.join(","))}#let pos=orcids.position(((j,b))=>j==i)
         #if pos!=none {super(numbering("a",pos+1))}]
      }).join([, ])))
      if orgs.len()>0 {
        align(center,text(size:9pt,style:"italic",orgs.enumerate().map(((i,u))=>[#super(str(i+1)) #u]).join(linebreak())))
      }
      let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
      if emails.len()>0 { align(center,text(size:9pt,style:"italic",emails.join(", "))) }
    }
    let words=m("keywords_list",default:())
    if words.len()>0 {
      if authors.len()>0 { v(48pt) } else {v(24pt)}
      text(size:9pt,lead("Keywords:",words.join(", ")))
    }
    if has(s("abstract")) {
      v(12pt)
      text(size:9pt,lead("Abstract:",s("abstract")))
    }
  }
  place(top,scope:"parent",float:true,clearance:30pt,block(width:100%,front))
  if orcids.len()>0 {
    footnote(numbering: _=>"", orcids.enumerate().map(((k,p))=>{
      let a=p.at(1)
      let url=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
      [#numbering("a",k+1) #link(url,url)]
    }).join(linebreak()))
    counter(footnote).update(0)
  }
  if has(s("body")) { s("body") }
  if not blind and has(s("acknowledgements")) {
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,[References])
    if has(s("bibliography")) {
      render-bib(s("bibliography"),size:9pt,leading:1.5pt,hanging-indent:5mm,entry-spacing:1.5pt)
    } else { s("bib_manual") }
  }
  if has(s("appendix")) {
    heading(numbering:none,[Appendix])
    set heading(numbering:none)
    s("appendix")
  }
}
