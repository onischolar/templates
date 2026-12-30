#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let eu=g("meeting",d:"ims")=="eumw"
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).map(u=>if eu{
    let loc=a.at("location",default:"")
    if has(loc){(name:u.name+", "+loc)}else{u}
  }else{u})
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Times New Roman",)+latin-serif
  let markers=("#","$","*","^","†","‡","§","¶")
  let indices(a)=units(a).map(u=>orgs.position(x=>x.name==u.name)).map(j=>markers.at(j,default:str(j+1))).join("")
  let emails=authors.filter(a=>has(a.at("email",default:"")))
  let author-mark(a)=if emails.len()>0 and has(a.at("email",default:"")){str(emails.position(x=>x.name==a.name)+1)}else{""}
  let setup=if eu{
    (paper:"a4",margin:(top:19mm,bottom:43mm,left:12.9mm,right:12.9mm))
  }else{
    (paper:"us-letter",margin:(top:.75in,bottom:1in,left:.63in,right:.63in))
  }
  set page(..setup,columns:2,numbering:none)
  set columns(gutter:.25in)
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.2in,justify:true,leading:2pt,spacing:2pt)
  let nums(..n)={
    let a=n.pos()
    if a.len()==1{numbering("I.",a.first())}
    else if a.len()==2{numbering("A.",a.last())}
    else if a.len()==3{numbering("1)",a.last())}else{numbering("1.1",..a)}
  }
  set heading(numbering:nums)
  show heading.where(depth:4):set heading(numbering:none) if eu
  show heading:set text(font:face,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:face,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: it=>context{
    let c=if it.numbering==none{it.body}else{[#it.supplement #it.counter.display(it.numbering). #it.body]}
    layout(sz=>if measure(box(c)).width<=sz.width{align(center,c)}else{block(width:100%,c)})
  }
  show table:set text(size:9pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  place(top,scope:"parent",float:true,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,{
      text(size:if eu{24pt}else{18pt},meta.title)
      if named and authors.len()>0{
        v(9pt)
        text(size:if eu{11pt}else{12pt},authors.map(a=>box([#a.name#if orgs.len()>1 or has(author-mark(a)){super((if orgs.len()>1{indices(a)}else{""})+author-mark(a))}])).join([, ]))
        for (j,u) in orgs.enumerate(){
          parbreak()
          text(size:if eu{10pt}else{12pt},[#if orgs.len()>1{super(markers.at(j,default:str(j+1)))}#u.name])
        }
        if emails.len()>0{
          parbreak()
          text(size:if eu{10pt}else{12pt},emails.enumerate().map(((j,a))=>[#super(str(j+1))#a.email]).join([, ]))
        }
      }else if not named and not eu{
        // Official IMS/RFIC review copy reserves the author-block lines but contains no identifying text.
        v(40pt)
      }
    })
    v(12pt)
  }))
  if has(s("abstract")){
    block(width:100%,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
      [#emph[Abstract]—#s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
      [#emph[Keywords]—#meta.keywords_list.join(", ")]
    })
  }
  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgment];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:8pt,leading:2pt,entry-spacing:2pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

