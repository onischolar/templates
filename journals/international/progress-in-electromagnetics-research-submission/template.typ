#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let unit(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let heading-font=("Roboto Condensed",)+latin-sans
  let title-font=("Oswald",)+latin-sans
  let heading-color=rgb("#A31953")
  let title-color=rgb("#3A4464")
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:(top:20mm,bottom:15mm,x:15mm),columns:2,numbering:"1",number-align:center)
  set columns(gutter:10mm)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2.5pt,justify:true,first-line-indent:10pt)
  set heading(numbering:"1.1.")
  show heading:set text(font:heading-font,weight:"bold",size:9pt,fill:title-color)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,fill:heading-color)
  show heading.where(level:1):it=>{show regex("[a-z]+"):x=>upper(x.text);it}
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:9pt,style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:9pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption:set align(center)
  show figure.caption:it=>{show regex("Figure|Table"):x=>text(font:heading-font,weight:"bold",fill:heading-color,upper(x.text));it}
  show table:set text(size:9pt)
  set table(inset:(x:3pt,y:3pt),stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:8pt)
  let section(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let contact()=if named{
    if has(meta.title){align(center,text(size:16pt,weight:"bold",meta.title))}
    heading(numbering:none)[Author details]
    for a in authors{
      block(width:100%,above:8pt,sticky:true,strong(a.name))
      if unit(a).len()>0{block(width:100%,unit(a).join("; "))}
      if has(a.at("address",default:"")){block(width:100%,a.address)}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
    }
    if has(s("contact-details")){s("contact-details")}
    if has(s("author-note")){s("author-note")}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:.5pt,hanging-indent:16pt)}
    else{s("bib_manual")}
  }
  let supplement()={
    heading(numbering:none,outlined:false,level:1,[Supplementary Information])
    s("supplementary")
  }
  let front()=block(width:100%,{
    set par(leading:2pt,spacing:3pt,justify:false,first-line-indent:0pt)
    if has(meta.title){
      block(width:100%,above:20pt,below:17pt,align(center,text(font:title-font,size:17.2pt,weight:"bold",fill:title-color,meta.title)))
    }
    if authors.len()>0{
      align(center,text(size:10pt,authors.map(a=>[
        #a.name#if unit(a).len()>0{super(unit(a).map(u=>str(units.position(x=>x==u)+1)).join(", "))}
        #if a.at("corresponding",default:false){super("*")}
      ]).join(", ",last:", and ")))
      for (i,u) in units.enumerate(){align(center,text(size:8pt,style:"italic",[#super(str(i+1))#u]))}
    }
    if has(s("abstract")){
      block(width:100%,inset:(x:20pt),above:15pt,below:6pt,{
        set par(leading:2pt,spacing:3pt,justify:true,first-line-indent:0pt)
        show footnote:f=>[ (Note: #f.body)]
        text(size:9pt,[#text(font:heading-font,weight:"bold",fill:heading-color,[ABSTRACT:]) #s("abstract")])
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,inset:(x:20pt),above:3pt,text(size:9pt,[#strong[Keywords:] #meta.keywords_list.join("; ")]))}
  })
  if mode=="author-details"{set page(columns:1,numbering:none);contact();return}
  if mode=="supplement"{set page(columns:1);supplement();refs();return}
  if has(meta.title) or authors.len()>0 or has(s("abstract")) or meta.keywords_list.len()>0{place(top,scope:"parent",float:true,clearance:12pt,front())}
  if named{
    let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if has(a.at("email",default:"")){[ (#a.email)]}])
    if emails.len()>0{block(width:100%,text(size:8pt,[Corresponding author(s): #emails.join("; ")]))}
  }
  s("body")
  section("tables",[Tables])
  section("figures",[Figures])
  section("funding",[Funding])
  section("acknowledgements",[Acknowledgement])
  if has(s("appendix")){
    let app=s("appendix")
    let pieces=if app.has("children"){app.children}else{(app,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")+"."})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:4pt,sticky:true,strong([Appendix #letter.#if h.body!=[Appendix]{[ #h.body]}]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  refs()
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and authors.len()>0{pagebreak(weak:true);contact()}
  }else{
    if has(s("supplementary")){block(width:100%,text(style:"italic",[Supplementary information is supplied separately.]))}
    if named and (has(s("contact-details")) or has(s("author-note")) or authors.len()>0){block(width:100%,text(style:"italic",[Full author contact details are supplied separately.]))}
  }
}
