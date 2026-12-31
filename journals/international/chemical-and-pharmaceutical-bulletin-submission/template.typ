#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x)=x not in(none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let contact-units=authors.enumerate().filter(((i,a))=>a.at("corresponding",default:false)).map(((i,a))=>units.at(i)).flatten().dedup()
  let article=m("article_type",default:"Regular Article")
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,header:none,footer:context align(center,counter(page).display("1")),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:12pt,spacing:12pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure:set block(above:12pt,below:12pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  set footnote.entry(clearance:6pt,gap:3pt)
  {
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
    if has(m("title")) or authors.len()>0 {
      block(width:100%,emph([Chem. Pharm. Bull.]))
      block(width:100%,article)
      if has(m("title")){block(width:100%,text(size:12pt,weight:"bold",m("title")))}
    }
    if authors.len()>0{
      block(width:100%,authors.enumerate().map(((i,a))=>{
        let marks=units.at(i).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.at("name",default:"")#if marks.len()>0 {super(emph(marks.join(",")))}#if a.at("corresponding",default:false){super("*")}#if has(m("present_address")) and a.at("name",default:"")==m("present_address_author"){super("†")}]
      }).join([, ],last:[ and ]))
      if orgs.len()>0{
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(emph(numbering("a",i+1))) #u])}
      }
    }
    if not blind{
      let contact-lines=(
        if has(m("correspondence_address")){m("correspondence_address")}else if contact-units.len()>0{contact-units.join("; ")}else{none},
        if has(m("phone")){[Tel: #m("phone")]}else{none},
        if has(m("fax")){[Fax: #m("fax")]}else{none},
        ..contacts.filter(a=>has(a.at("email",default:""))).map(a=>[E-mail (#a.at("name",default:"")): #a.email]),
      ).filter(has)
      if contact-lines.len()>0 or (authors.len()>0 and has(m("present_address"))){
        footnote(numbering:_=>"",{
          if contact-lines.len()>0{[#text("*") *Corresponding author:* #contact-lines.join([; ])]}
          if authors.len()>0 and has(m("present_address")){parbreak();[† Present address #if has(m("present_address_author")){[(#m("present_address_author"))]}: #m("present_address")]}
        })
        counter(footnote).update(0)
      }
    }
  }
  if has(s("abstract")) or m("keywords_list",default:()).len()>0{
    pagebreak(weak:true)
    if has(s("abstract")){
      heading(numbering:none,[Summary])
      s("abstract")
    }
    let kw=m("keywords_list",default:())
    if kw.len()>0{block(width:100%,[*Key words:* #kw.join(", ")])}
  }
  if has(s("body")){
    pagebreak(weak:true)
    s("body")
  }
  if not blind and has(s("acknowledgements")){
    heading(numbering:none,[Acknowledgments])
    s("acknowledgements")
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    {
      set heading(numbering:"A.1")
      s("appendix")
    }
  }
  if has(s("declarations")) or has(s("conflict-of-interest")) or has(s("ai-use")) or has(s("supplementary")){
    heading(numbering:none,[Declarations])
    if has(s("declarations")){s("declarations")}
    if has(s("conflict-of-interest")){heading(level:2,numbering:none,[Conflict of Interest]);s("conflict-of-interest")}
    if has(s("ai-use")){heading(level:2,numbering:none,[Use of Artificial Intelligence (AI)]);s("ai-use")}
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary Materials]);[This article contains Supplementary Materials.]}
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt,hanging-indent:18pt)
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    if has(s("figure-legends")) or fs.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,[Figure Legends])
      if has(s("figure-legends")){s("figure-legends")}
      else{
        for f in fs{
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  if has(s("tables")){pagebreak(weak:true);s("tables")}
  if has(s("figures")){pagebreak(weak:true);s("figures")}
  if has(s("graphical-abstract")){
    pagebreak(weak:true)
    heading(numbering:none,[Graphical Abstract])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplementary Materials])
    s("supplementary")
  }
}
