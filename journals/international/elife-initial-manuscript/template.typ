#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let navy=rgb("#273b81")
  let blue=rgb("#0a9dd9")
  let grey=rgb("#6d6e70")
  let corresponding=authors.filter(a=>a.at("email",default:"")!="")
  if get("corresponding_authors")!=""{
    corresponding=corresponding.filter(a=>a.name in get("corresponding_authors").split("; "))
  }
  let same=get("equal_contributors").split("; ")
  let byline=authors.map(a=>{
    let ns=author-units(a).map(u=>str(units.position(x=>x==u)+1))
    let marks=ns.join(",")+(if a in corresponding{"*"}else{""})+(if a.name in same{"†"}else{""})
    [#a.name#if marks!=""{super(marks)}]
  }).join([, ])
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:latin-sans,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt,justify:true)
  set page(paper:"us-letter",margin:(left:6cm,right:1.3cm,top:2cm,bottom:2.5cm),footer-descent:9pt,numbering:none,
    footer:context{
      let p=counter(page).get().first()
      let total=counter(page).final().first()
      place(left+top,dx:-4.5cm,dy:17pt,block(width:calc.abs(612pt-1.5cm-1.3cm),{
        line(length:100%,stroke:.4pt+grey)
        v(3pt)
        align(right,text(fill:grey,size:8pt,str(p)+" of "+str(total)))
      }))
    })
  set par.line(numbering:n=>text(fill:grey,size:5pt,str(n+1)),number-margin:left,number-clearance:10pt,number-align:right,numbering-scope:"document")
  v(0pt)
  block(width:100%,{
    set par(leading:5pt,spacing:5pt,justify:false)
    text(size:22pt,weight:"bold",fill:navy,meta.title)
  })
  if authors.len()>0{
    block(width:100%,above:16pt,{
      set par(leading:4.35pt,spacing:4.35pt,justify:false)
      text(size:10pt,weight:"bold",byline)
    })
    if corresponding.len()>0 or authors.any(a=>a.name in same) or get("present_address")!="" or get("deceased_authors")!=""{
      place(left,dx:-4.5cm,block(width:4cm,breakable:false,{
        set text(size:7pt)
        set par(leading:2.55pt,spacing:2.55pt,justify:false)
        set par.line(numbering:none)
        if corresponding.len()>0{
          [*\*For correspondence:*];linebreak()
          for (i,a) in corresponding.enumerate(){
            if i>0{linebreak()}
            let initials=a.name.split(" ").filter(n=>n!="").map(n=>n.clusters().first()).join()
            text(fill:blue,link("mailto:"+a.email,a.email))
            if initials!=""{[ (#initials)]}
          }
        }
        if authors.any(a=>a.name in same){parbreak();v(6pt);[† These authors contributed equally to this work.]}
        if get("present_address")!=""{parbreak();v(6pt);[*Present address:* #get("present_address")]}
        if get("deceased_authors")!=""{parbreak();v(6pt);get("deceased_authors")}
      }))
    }
    if units.len()>0{
      block(width:100%,above:16pt,{
        set text(size:10pt)
        set par(leading:4.35pt,spacing:4.35pt,justify:false)
        units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join([; ])
      })
    }
  }
  if "abstract" in slots{
    block(width:100%,above:8pt,below:16pt,{
      line(length:100%,stroke:2pt+grey)
      v(16pt)
      block(width:100%,{
        set par(justify:false)
        text(size:10pt,weight:"bold",fill:blue)[Abstract ]
        slots.abstract
      })
      v(8pt)
      line(length:100%,stroke:2pt+grey)
    })
  }
  set par(first-line-indent:14.5pt)
  set heading(numbering:none)
  show heading:set block(above:11.3pt,below:0pt,sticky:true)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:11pt,fill:grey)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:2):set block(above:9.5pt)
  show heading.where(level:3):set block(above:7.6pt)
  show heading.where(level:4):set block(above:5.7pt)
  show heading.where(level:4):set text(weight:"regular",fill:grey)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set align(left)
  show figure.caption:set text(size:8pt,fill:navy)
  show figure.caption:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt,justify:false)
  set table(stroke:.35pt,inset:3pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if not meta.is_blind{
    if "acknowledgements" in slots{heading[Acknowledgements];slots.acknowledgements}
    if get("funding")!=""{heading[Funding information];get("funding");parbreak()}
  }
  if get(if meta.is_blind{"anonymous_data_availability"}else{"data_availability"})!=""{
    heading[Data availability]
    get(if meta.is_blind{"anonymous_data_availability"}else{"data_availability"})
    parbreak()
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:8pt,leading:3.7pt,entry-spacing:3.7pt,hanging-indent:0pt)
  }
  if "appendix" in slots{
    set text(fill:navy)
    heading[Appendix 1]
    block(width:100%,breakable:true,fill:rgb("#e6f5fb"),stroke:(left:3pt+blue),inset:8pt,{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Appendix 1—figure])
      show figure.where(kind:table):set figure(supplement:[Appendix 1—table])
      slots.appendix
    })
  }
}
