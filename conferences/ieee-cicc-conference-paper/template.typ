#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let sec(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let bib(size:9pt,lead:3pt,hang:1.5em)={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){
        render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:hang)
      }else{s("bib_manual")}
    }
  }
  let title=m("title")
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{
    let v=u.at("name_en",default:"")
    if has(v){v}else{u.at("name",default:"")}
  }).filter(has).dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let rank(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(rank(a)){super(rank(a))}]).join(", ",last:" and ")
  let contacts=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  let primary=if contacts.len()>0{contacts}else{authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
  set document(title:if has(title){title}else{none},author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:(top:54pt,bottom:72pt,x:18pt),columns:2,numbering:none)
  set columns(gutter:18pt)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:(amount:14.4pt,all:true),justify:true)
  let body-numbering(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:body-numbering)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1):it=>align(center,smallcaps(it))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.caption:set text(size:8pt)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
    if has(title){block(width:100%,below:12pt,align(center,text(size:24pt,title)))}
    if meta.is_blind{align(center,text(size:9pt,[Author information withheld for review]))}
    if authors.len()>0{
      block(width:100%,above:5pt,below:6pt,align(center,text(size:10pt,names)))
      for (i,u) in units.enumerate(){align(center,text(size:10pt,[#str(i+1). #u]))}
      for a in primary{align(center,text(size:10pt,style:"italic",a.email))}
    }
  })
  if has(title) or authors.len()>0 or meta.is_blind{
    context{
      if measure(front,width:576pt).height>500pt{
        set page(columns:1)
        front
      }else{place(top,scope:"parent",float:true,clearance:12pt,front)}
    }
  }
  if meta.is_blind or has(m("funding")){
    footnote(numbering:n=>none,if meta.is_blind{[Funding information withheld for review, if applicable.]}else{m("funding")})
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(above:3pt,below:7pt,text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")]))
  }
  if meta.keywords_list.len()>0{
    block(below:6pt,text(size:9pt,weight:"bold",style:"italic",[#emph[Keywords]—#meta.keywords_list.join(", ")]))
  }
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4))}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if meta.is_blind{
    heading(numbering:none)[Acknowledgment]
    [Acknowledgment information withheld for review, if applicable.]
  }else{sec("acknowledgements","Acknowledgment")}
  bib(size:8pt,lead:2pt)
}
