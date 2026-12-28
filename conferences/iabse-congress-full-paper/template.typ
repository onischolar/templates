#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)

  set page(paper:"a4",margin:(top:35mm,bottom:25mm,left:20mm,right:20mm),columns:2,
    header:if has(g("event_name")) or has(g("event_theme")){
      block(width:100%,{
        set text(font:("Calibri",)+latin-sans,size:11pt)
        set par(justify:false,first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
        if has(g("event_name")){g("event_name")}
        if has(g("event_theme")){linebreak();g("event_theme")}
      })
    }else{none},
    footer:context{align(center,text(font:("Calibri",)+latin-sans,size:11pt,counter(page).display()))},
    footer-descent:21.7pt)
  set columns(gutter:10mm)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2.42pt,spacing:6pt)
  set heading(numbering:"1.1")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:it=>context{
    block(width:100%,above:12pt,below:6pt,sticky:true,{
      set text(size:if it.level==1{14pt}else if it.level==2{12pt}else{11pt},weight:if it.level<=2{"bold"}else{"regular"})
      set par(justify:false,first-line-indent:0pt)
      if it.numbering!=none and it.level<=3{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(6pt)#it.body]}else{it.body}
    })
  }
  show:oni-figures
  show figure.caption:set text(size:11pt,style:"italic",weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set table(stroke:(x:none,y:.5pt),align:left+top,inset:3pt)
  show table:set align(center)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
  set math.equation(numbering:"(1)",supplement:[Eqn.])
  let front-notes=state("iabse-front-notes",())
  let front()={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:6pt)
    if has(meta.title){block(width:100%,text(size:16pt,weight:"bold",meta.title));v(12pt)}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      for u in authors.map(unit).dedup(){
        let aa=authors.filter(a=>unit(a)==u)
        block(width:100%,{
          text(size:12pt,weight:"bold",aa.map(a=>a.name).join(", "))
          for f in u{linebreak();text(size:12pt,style:"italic",f)}
        })
        v(12pt)
      }
      let contact=authors.find(a=>a.at("email",default:"")!="")
      if contact!=none{block(width:100%,text(size:10pt,[Contact: #contact.email]));v(12pt)}
    }
    if has(s("abstract")){
      block(width:100%,sticky:true,text(size:14pt,weight:"bold",[Abstract]))
      set text(size:12pt)
      set par(justify:true,leading:2.64pt,spacing:6pt)
      show footnote:it=>context{
        front-notes.update(notes=>notes+(it.body,))
        super(str(counter(footnote).at(it.location()).first()))
      }
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:12pt,sticky:true,text(size:12pt,[*Keywords:* #meta.keywords_list.join("; ")]))
    }
  }
  place(top,scope:"parent",float:true,clearance:12pt,front())
  context{
    let notes=front-notes.get()
    if notes.len()>0{
      counter(footnote).update(0)
      for note in notes{
        show footnote:it=>[]
        block(height:0pt,footnote(note))
      }
    }
  }
  let sec(k,l)=if has(s(k)){heading(l);s(k)}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("appendix")){
    let main-heading=state("iabse-main-heading",())
    context main-heading.update(counter(heading).get())
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,text(size:14pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
    context counter(heading).update(main-heading.get())
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading()[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:2.42pt,entry-spacing:6pt,hanging-indent:.4in)}else{s("bib_manual")}
  }
}
