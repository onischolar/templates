#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,d:"")=meta.at(k,default:d)
  let at(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let persons=if named{meta.authors.sorted(key:a=>lower(a.at("surname",default:a.at("family_name",default:a.name.split(" ").last()))))}else{()}
  let names=persons.map(a=>a.name)
  let author=names.join(", ")
  let master=get("document_kind")=="master"
  let kind=if master{[Master’s thesis]}else{[Bachelor’s thesis]}
  let work=("abstract","abstract-en","body","bibliography","bib_manual","appendix","acknowledgements","abbreviations").any(k=>has(at(k)))
  set document(title:meta.title,author:names)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.9pt,spacing:26.8pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(leading:7.9pt,spacing:7.9pt,first-line-indent:0pt)
  show heading:set block(width:100%,above:30pt,below:20.5pt,sticky:true)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  set figure(numbering:"1",gap:6.5pt)
  show figure:set align(left)
  show figure.caption:it=>context if it.kind in (image,table){
    block(width:100%,sticky:true,{
      set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
      align(left,[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering).]} #it.body])
    })
  }else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:2pt,spacing:12pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:10mm))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  set table(stroke:.5pt)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:20mm,right:20mm),numbering:none)
  place(top+left,dx:65.2pt,dy:15.7pt,image("haaga-helia-logo.jpg",width:211pt,alt:"Haaga-Helia University of Applied Sciences"))
  block(inset:(left:65.2pt),{
    set par(leading:7.9pt,spacing:7.9pt)
    v(361pt)
    text(size:13pt,weight:"bold",meta.title)
    if has(get("subtitle")){parbreak();text(size:13pt,get("subtitle"))}
    if has(author){v(19pt);author}
    v(30pt)
    [Haaga-Helia University of Applied Sciences]
    if has(get("degree")){parbreak();get("degree")}
    parbreak()
    kind
    if has(get("year")){parbreak();get("year")}
  })
  if work{
    let front(t,b,listed:false)={
      next()
      show heading:set block(width:100%,above:0pt,below:20.5pt,sticky:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    let abstract=if has(at("abstract")) and has(at("abstract-en")){[ #at("abstract") #parbreak() #at("abstract-en") ]}else if has(at("abstract")){at("abstract")}else{at("abstract-en")}
    if has(abstract){
      front([Abstract],{
        set par(leading:2pt,spacing:12pt,first-line-indent:0pt)
        let field(label,value)=[#strong(label) #linebreak() #value]
        table(columns:(1fr,),inset:(x:3pt,y:2pt),stroke:.5pt,
          field([Author(s)],author),
          field([Degree],get("degree")),
          field([Report/Thesis Title],[#meta.title#if has(get("subtitle")){[: #get("subtitle")]}]),
          field([Number of pages and appendices],context {
            let bs=query(<hh-body-start>)
            let aps=query(<hh-appendix-start>)
            let n=if bs.len()>0{counter(page).final().first()}else{0}
            let a=if aps.len()>0 and bs.len()>0{aps.first().location().page()-bs.first().location().page()}else{n}
            [#a + #(n - a)]
          }),
          context{
            let natural=measure(block(width:470pt,abstract)).height
            abstract
            if natural < 457pt{v(457pt - natural)}
          },
          field([Keywords],meta.keywords_list.join(", "))
        )
      })
    }
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("body")) or has(at("bibliography")) or has(at("bib_manual")) or has(at("appendix")){
      front([Contents],{
        set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
        show outline.entry:e=>link(e.element.location(),block(width:100%,inset:(left:if e.element.supplement==[Appendix]{14pt}else{(e.level - 1)*14pt}),{
          let pref=if e.element.supplement==[Appendix] and e.level==1{[Appendix #counter(heading).at(e.element.location()).first().]}else{e.prefix()}
          [#pref#if has(pref){h(4pt)}#e.body() #box(width:1fr,e.fill) #e.page()]
        }))
        outline(title:none,depth:3,indent:14pt)
      })
      next()
      set page(numbering:"1",footer:none,header-ascent:14pt,header:context{
        let s=query(<hh-body-start>)
        if s.len()>0{align(right,str(here().page()-s.first().location().page()+1))}
      })
      counter(page).update(1)
      [#metadata(none)<hh-body-start>]
      if has(at("abbreviations")){heading(level:1,numbering:none,[Abbreviations]);at("abbreviations");next()}
      if has(at("body")){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:3):set heading(supplement:[Section])
        show heading.where(level:1):it=>{next();v(10pt);block(width:100%,above:0pt,below:20.5pt,sticky:true,[#counter(heading).at(it.location()).first() #h(7pt) #it.body])}
        at("body")
      }
      if has(at("bibliography")) or has(at("bib_manual")){
        front([References],{
          if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:0pt,leading:2pt,entry-spacing:13pt)}else{at("bib_manual")}
        },listed:true)
      }
      if has(at("appendix")){
        next()
        [#metadata(none)<hh-appendix-start>]
        heading(level:1,numbering:none,[Appendices])
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Appendix])
        show heading.where(level:1):it=>context{
          if counter(heading).at(it.location()).first()>1{next()}
          block(width:100%,above:12pt,below:17pt,sticky:true,text(size:11pt,[Appendix #counter(heading).at(it.location()).first(). #it.body]))
        }
        show heading.where(level:2):set heading(supplement:[Section])
        if not nodes(at("appendix")).any(root){heading(level:1,[Supplementary material])}
        at("appendix")
      }
    }
  }
}
