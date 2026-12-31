#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  let email=if named and has(g("contact_email")){g("contact_email")}else if named{emails.join(", ")}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:if g("paper_size",d:"a4")=="letter"{"us-letter"}else{"a4"},margin:(x:44.5pt,top:72pt,bottom:72pt),columns:2)
  set columns(gutter:21.25pt)
  set text(font:latin-serif,size:11pt,top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,first-line-indent:(amount:10pt,all:true),leading:3pt,spacing:3pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    v(-40.4pt)
    align(center,block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title)))
    if authors.len()>0{
      align(center,block(width:100%,{
        set text(size:12pt)
        [#authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}]).join([, ])]
        linebreak()
        set text(size:11pt)
        orgs.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join([, ])
        if has(email){linebreak();email}
      }))
    }
  }
  place(top+left,scope:"parent",float:true,clearance:9pt,block(width:100%,front))
  if has(s("abstract")){
    block(below:6pt,{
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      align(center,strong([Abstract]))
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(below:6pt,{
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      [(#emph[Keywords]: #meta.keywords_list.join(", "))]
    })
  }
  let nums=(..a)=>{
    let n=a.pos()
    if n.len()==1{numbering("1",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  show heading:set text(size:11pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:7pt,below:3pt)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true,below:3pt)
  show figure.caption.where(kind:table):set align(center)
  show table:set text(size:10.5pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10.5pt)
  set math.equation(numbering:"(1)")
  {
    show heading.where(level:1):set heading(numbering:none)
    slots.body
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if (named and has(s("acknowledgements"))) or has(s("ai-use")){
    heading(numbering:none)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("ai-use")){s("ai-use")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:10.5pt,leading:1pt,entry-spacing:0pt)
  }
  if has(s("figures")) or has(s("tables")){
    pagebreak(weak:true)
    set page(columns:1,margin:(x:54pt,top:72pt,bottom:72pt))
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
  }
}
