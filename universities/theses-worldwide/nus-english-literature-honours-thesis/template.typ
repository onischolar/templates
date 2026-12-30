#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let q(k)=k in slots
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let faces=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:35mm,header:none,numbering:none)
  let next()=pagebreak(weak:true)
  let ink(c,s:12pt,w:"regular",pitch:12pt)={
    set text(font:faces,size:s,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,spacing:pitch,leading:pitch,justify:false)
    c
  }
  let cen(c,..a)=align(center,ink(c,..a))
  let folio(fmt)=context cen(counter(page).display(fmt),s:11pt)
  set document(title:meta.title,author:names)
  page(..sheet,footer:none,{
    v(26mm)
    cen(meta.title,s:18pt,w:"bold")
    v(1fr)
    if not blind and names.len()>0{cen(names.join(", "),s:14pt);v(1fr)}
    cen([An Honours Thesis submitted in part fulfilment of the requirements for the degree of Bachelor of Arts with Honours in English Literature])
    v(1fr)
    cen([Department of English, Linguistics and Theatre Studies])
    cen([Faculty of Arts and Social Sciences])
    cen([National University of Singapore])
    cen([Singapore])
    v(1fr)
    if g("presentation_date")!=""{cen(g("presentation_date"))}
    v(9mm)
  })
  set page(..sheet,footer:folio("i"),footer-descent:13mm)
  counter(page).update(2)
  set text(font:faces,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:2em,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let front(c,listed:true)={next();heading(c,numbering:none,outlined:listed)}
  show heading:it=>{
    let label=context if it.numbering!=none{counter(heading).display(it.numbering)}
    let c=ink([#label#if it.numbering!=none{h(.65em)}#it.body],s:(16pt,14pt,12pt).at(calc.min(3,it.level)-1),w:"bold")
    block(width:100%,sticky:true,above:12pt,below:12pt,if it.level==1{align(center,c)}else{c})
  }
  if not blind{
    if g("signed_pdf")!=""{
      page(..sheet,footer:folio("i"),footer-descent:13mm,
        background:image("/"+g("signed_pdf"),page:1,width:210mm,height:297mm,alt:"Signed statement supplied by the author"),{
          counter(page).update(2)
          [#metadata(none)<nus-signed>]
        })
    }else if q("statement"){
      front([Signed Statement],listed:false);slots.statement
    }
    if q("acknowledgements"){front([Acknowledgements],listed:false);slots.acknowledgements}
  }
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  if body.any(root){
    front([CONTENTS],listed:false)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)
      #context{
        let cut=query(<nus-body>).at(0,default:none)
        let fmt=if cut!=none and it.element.location().page()>=cut.location().page(){"1"}else{"i"}
        numbering(fmt,..counter(page).at(it.element.location()))
      }
    ]))
    outline(title:none,depth:3,indent:1.15em)
    context{
      if query(pics.or(tabs)).len()>0{
        front([List of Tables and Figures],listed:false)
        outline(title:none,target:pics.or(tabs))
      }
    }
  }
  if q("abbreviations"){front([Abbreviations],listed:false);slots.abbreviations}
  if q("abstract"){front([Abstract],listed:false);slots.abstract}
  else if q("abstract-en"){front([Abstract],listed:false);slots.at("abstract-en")}
  if q("preface"){front([Preface],listed:false);slots.preface}
  next();set page(..sheet,footer:folio("1"),footer-descent:13mm)
  counter(page).update(1);[#metadata(none)<nus-body>]
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1{[Chapter #a.first()]}else{numbering("1.1",..a)}
  })
  show quote.where(block:true):it=>{
    let parts=nodes(it.body)
    let paragraphs=parts.any(x=>x.func()==parbreak)
    let verse=not paragraphs and parts.any(x=>x.func()==linebreak)
    let quotation={
      set par(leading:2pt,spacing:2pt,first-line-indent:(amount:if paragraphs{1.5em}else{0pt},all:true),justify:false)
      it.body
      if it.attribution!=none{h(.5em);it.attribution}
    }
    block(width:100%,inset:(left:if verse{0pt}else{4.5em}),above:12pt,below:12pt,
      if verse{align(center,block(quotation))}else{quotation})
  }
  set figure.caption(separator:h(.55em))
  show pics:set figure(supplement:[Figure])
  show tabs:set figure(supplement:[Table])
  show tabs:set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  let count=0
  for x in body{if root(x){if count>0{next()};count+=1};x}
  if slots.bibliography!=none and slots.bibliography!=[]{front([List of Works Cited]);render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:12pt)}
  if q("other-works"){front([Other Works Consulted]);slots.at("other-works")}
  if q("appendix"){
    let i=0
    let original=nodes(slots.appendix)
    let k=original.position(root)
    let xs=if k==none{original}else{
      let prefix=original.slice(0,k);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(k+1)
    }
    if not xs.any(root){front([Appendix A]);i+=1}
    for x in xs{
      if root(x){i+=1;next();original-heading(x,[Appendix #numbering("A",i)#h(.5em)#text(size:0pt)[ ]#x.body])}else{x}
    }
  }
}
