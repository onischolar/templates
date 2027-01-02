#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:none) not in (none,[])
  let mode=meta.at("document_part",default:"main")
  if mode=="" {mode="main"}
  let supplement()={
    heading(numbering:none)[Supplemental Material]
    slots.at("supplement-description",default:[])
    slots.at("supplement",default:[])
  }
  let authors=if meta.is_blind{()}else{meta.authors}
  let au-units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(au-units).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let mark(i)=if i==none{""}else{numbering("a",i+1)}
  let names=authors.map(a=>{
    let mark=au-units(a).map(u=>mark(units.position(x=>x==u))).join(",")
    [#a.name#super(mark)]
  })
  set document(title:if meta.title=="" {"Untitled manuscript"}else{meta.title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:none,footer-descent:18pt,numbering:none,
    footer:context align(center,text(font:latin-serif,size:12pt,str(counter(page).get().first()))))
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:12pt,leading:6pt,spacing:6pt,justify:true)
  set par.line(numbering:n=>text(font:latin-sans,size:7pt,str(n)),number-margin:left,
    number-clearance:9pt,number-align:right,numbering-scope:"document") if get("line_numbers")!=false
  show raw:set par.line(numbering:none)
  let front(b,size,gap,bold:false,italic:false)=block(width:100%,above:gap,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,text(b,size:size,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"}))
  })
  if mode=="supplement"{supplement();return}
  front(meta.title,14pt,0pt,bold:true)
  if authors.len()>0{
    let byline=if names.len()==1{names.first()}else{names.slice(0,-1).join([, ])+[ and ]+names.last()}
    front(byline,12pt,15pt)
    if units.len()>0{front(units.enumerate().map(((i,u))=>[#super(mark(i))#u]).join(linebreak()),12pt,10pt,italic:true)}
    let aff=get("author_affiliation_note")
    if aff!=""{front(aff,10pt,8pt)}
    if primary!=none and primary.at("email",default:"")!=""{
      place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,text(size:10pt,
        [Corresponding author: #primary.name, #link("mailto:"+primary.email,primary.email)])))
    }
  }
  if "abstract" in slots{
    pagebreak()
    front([ABSTRACT],12pt,0pt,bold:true)
    block(width:100%,{set par(first-line-indent:0pt);slots.abstract})
  }
  let sig=get("significance_statement")
  if sig!=""{front([SIGNIFICANCE STATEMENT],12pt,15pt,bold:true);sig;parbreak()}
  let style(n,k)=if n==1{numbering("1.",k)}else if n==2{numbering("a.",k)}
    else if n==3{numbering("1)",k)}else{numbering("(i)",k)}
  set heading(numbering:(..args)=>{let n=args.pos();style(n.len(),n.last())})
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)):head=>context{
    let hs=query(heading)
    let i=hs.position(x=>x.location()==head.location())
    let lo=hs.slice(0,i).rev().position(x=>x.level < head.level)
    let hi=hs.slice(i+1).position(x=>x.level < head.level)
    let first=if lo==none{0}else{i - lo}
    let last=if hi==none{hs.len()}else{i+1+hi}
    let peers=hs.slice(first,last).filter(x=>x.level==head.level and x.numbering!=none)
    let k=peers.position(x=>x.location()==head.location())
    let no=if peers.len()>1 and k!=none{[ #style(head.level,k+1)#h(.55em) ]}else{[]}
    block(width:100%,sticky:true,[#no#head.body])
  }
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set par.line(numbering:none)
  set table(align:left+top,inset:3pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  let decl=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  if decl!="" or (not meta.is_blind and ("acknowledgements" in slots or get("funding")!="")){
    heading(numbering:none)[Acknowledgments]
    if not meta.is_blind and "acknowledgements" in slots{slots.acknowledgements}
    if not meta.is_blind and get("funding")!=""{parbreak();get("funding")}
    if decl!=""{parbreak();decl}
  }
  let av=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  let soft=if meta.is_blind{get("anonymous_software_availability")}else{get("software_availability")}
  if av!="" or soft!=""{heading(numbering:none)[Availability Statement];av;if av!="" and soft!=""{parbreak()};soft}
  if "appendix" in slots{
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    let a(n)=numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))+str(n)
    set figure(numbering:a)
    set math.equation(numbering:n=>[(#a(n))])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      let i=context counter(heading).display("A")
      front([APPENDIX #i],12pt,12pt,bold:true)
      front(it.body,12pt,3pt,bold:true)
    }
    slots.appendix
  }
  if has("bibliography") or has("bib_manual"){
    front([REFERENCES],12pt,12pt,bold:true)
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
    else{slots.bib_manual}
  }
  slots.at("tables",default:[])
  slots.at("figures",default:[])
  if has("supplement-description") or has("supplement"){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Supplemental material is submitted separately.])}
  }
}
