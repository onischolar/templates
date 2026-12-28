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
  set page(paper:"a4",margin:25mm,columns:2,numbering:none)
  set columns(gutter:22.7pt)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.7pt,spacing:1.7pt,first-line-indent:5mm,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:12pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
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
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:8pt,weight:"bold")
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if has(title){block(width:100%,below:12pt,align(center,text(size:16pt,title)))}
    if authors.len()>0{
      block(width:100%,below:10pt,align(center,text(size:10pt,authors.map(a=>[#a.name#if has(rank(a)){super([(#rank(a))])}]).join(", "))))
      for (i,u) in units.enumerate(){
        let em=authors.filter(a=>u in affiliations(a) and has(a.at("email",default:""))).map(a=>a.email).dedup()
        [#super([(#str(i+1))]) #u#if em.len()>0{[, #em.join(", ")]}]
        parbreak()
      }
      for a in primary{if affiliations(a).len()==0{a.email;parbreak()}}
    }
    if has(s("abstract")){
      block(above:8pt,below:5pt,text(style:"italic",[#text(style:"normal",weight:"bold",[Abstract]) #s("abstract")#if has(m("copyright_statement")){[ #m("copyright_statement")]}]))
    }
  })
  if has(title) or authors.len()>0 or has(s("abstract")){
    context{
      if measure(front,width:455pt).height>575pt{set page(columns:1);front}
      else{place(top,scope:"parent",float:true,clearance:9pt,front)}
    }
  }
  if has(s("body")){s("body")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if not meta.is_blind{sec("acknowledgements","Acknowledgements")}
  bib(size:8pt,lead:3.5pt,hang:14.2pt)
}
