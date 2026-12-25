#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let m(k, default:"") = {
    let v=meta.at(k,default:default)
    if v==none {default}else{v}
  }
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind {()}else{m("authors",default:())}
  let orgs=people.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
  let letter(n)=numbering("a",n)
  let authors=people.map(a=>{
    let indices=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u in orgs).dedup().map(u=>letter(orgs.position(v=>v==u)+1))
    let marks=indices + if a.at("corresponding",default:false) {("*",)} else {()}
    [#smallcaps(a.at("name",default:""))#if marks.len()>0 {super(marks.join(","))}]
  })
  let contacts=people.filter(a=>has(a.at("email",default:"")) and a.at("corresponding",default:false))
  set document(title:m("title"),author:people.map(a=>a.at("name",default:"")))
  set columns(gutter:10mm)
  set page(paper:"a4",columns:2,margin:25mm,header-ascent:12pt,
    header:{
      set text(font:latin-serif,size:10pt)
      set par(first-line-indent:0pt)
      [ACTA PHYSICA POLONICA A]
      v(2pt)
      line(length:100%,stroke:.5pt)
    },
    footer-descent:25pt,footer:context align(center,text(font:latin-serif,size:10pt,counter(page).display("1"))))
  set text(font:latin-serif,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:14.2pt,all:true),leading:1.55pt,spacing:1.55pt,justify:true)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:2.3pt,spacing:2.3pt)
    v(14pt)
    align(center,block(width:100%,below:23pt,text(size:16pt,m("title"))))
    if authors.len()>0 {
      align(center,block(width:100%,below:12pt,text(size:12pt,authors.join([, ],last:[ and ]))))
    }
    if orgs.len()>0 {
      block(width:100%,inset:(x:10mm),below:10pt,{
        set text(size:9pt,style:"italic")
        for (i,org) in orgs.enumerate() { [#super(letter(i+1))#org];linebreak() }
      })
    }
    if contacts.len()>0 {
      block(width:100%,inset:(x:10mm),below:8pt,align(right,text(size:9pt,contacts.map(a=>[\*email: #a.email]).join([; ]))))
    }
    if has(s("abstract")) {
      block(width:100%,inset:(x:10mm),below:8pt,{
        set text(size:9pt)
        set par(justify:true,first-line-indent:0pt,leading:1.45pt,spacing:1.45pt)
        s("abstract")
      })
    }
    let keywords=m("keywords_list",default:())
    if keywords.len()>0 {
      block(width:100%,inset:(x:10mm),below:13pt,text(size:9pt,[topics: #keywords.join(", ")]))
    }
  })
  place(top,scope:"parent",float:true,front)
  set heading(numbering:"1.1.",supplement:[Sect.])
  show heading:set par(first-line-indent:0pt,justify:false,leading:1.55pt,spacing:1.55pt)
  show heading:set block(above:15pt,below:14pt,sticky:true)
  show heading:set align(center)
  show heading:set text(size:11pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I",gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure.caption(separator:[ ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.45pt,spacing:1.45pt,justify:false)
  show figure.caption:set align(left)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:6pt,align(left,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      block(width:100%,above:5pt,align(left,p.captions))
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
    p.footnotes
  })
  show figure:set block(above:7pt,below:7pt)
  set table(stroke:(x,y)=>(left:if x>0 {.5pt},top:if y==0 {.5pt},bottom:if y==0 {.5pt}),inset:(x:3pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
  if has(s("body")) {s("body")}
  if not blind and has(s("acknowledgements")) {
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements")
  }
  if has(s("bibliography")) {
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:10pt,leading:1.55pt,hanging-indent:13pt,entry-spacing:1.55pt)
  }
  if has(s("appendix")) {
    heading(numbering:none)[Appendix]
    s("appendix")
  }
}
