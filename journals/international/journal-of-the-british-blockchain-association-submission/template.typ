#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let compact=g("layout",d:"review")=="compact"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let sz=if compact{11pt}else{12pt}
  let leading=if compact{1.65pt}else{15.6pt}
  let bib-size=if compact{10.5pt}else{12pt}
  let ab-size=if compact{8pt}else{12pt}
  let ab-leading=if compact{6pt}else{15.6pt}
  let heading-gap=if compact{6pt}else{15.6pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:("Garamond",)+latin-serif,size:sz,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let logo()=image("logo.png",width:27.4mm,alt:"The JBBA")
  let header()=pdf.artifact(block(width:100%,[
    #align(right,logo())
    #line(length:100%,stroke:.45pt)
  ]))
  let footer()=context pdf.artifact(block(width:100%,text(size:10pt,grid(columns:(1fr,auto),align(left,[The JBBA]),align(right,counter(page).display("1"))))))
  set columns(gutter:5.59mm)
  set page(width:210.06mm,height:296.93mm,margin:(top:29.46mm,bottom:18.80mm,left:11.94mm,right:11.94mm),header:header(),footer:footer(),columns:if mode=="author-details"{1}else{2})
  set par(first-line-indent:0pt,leading:leading,spacing:if compact{6pt}else{15.6pt},justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1",..n)})
  show heading:set text(size:if compact{10.5pt}else{12pt},weight:"bold")
  show heading:set block(width:100%,above:heading-gap,below:heading-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:sz*.9,weight:"bold")
  show heading.where(level:5):set text(size:sz*.9,weight:"regular",style:"italic")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set block(width:100%,sticky:true,below:3pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:e=>context{
    if not query(<jbba-front-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let front-noted(c)={
    show footnote:f=>context{
      counter("jbba-front-note").step()
      context{
        let n=counter("jbba-front-note").get().first()
        [#super(str(n))#metadata((n:n,loc:f.location(),body:f.body))<jbba-front-note>]
      }
    }
    c
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let author-info()=if named{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    for a in people{
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let contact=("email","address","orcid","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,sticky:true,[
        #strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}
        #if aff.len()>0{[ — #aff.join("; ")]}
        #if contact.len()>0{[ — #contact.join("; ")]}
      ])
    }
  }
  let category()=block(width:100%,below:4pt,[
    #grid(columns:(1fr,auto),align(top+left,text(font:latin-sans,size:15.5pt,weight:"bold",g("article_type",d:"PEER REVIEWED RESEARCH"))),align(top+right,text(size:10pt,[
      OPEN ACCESS#linebreak()
      ISSN Online: 2516-3957#linebreak()
      ISSN Print: 2516-3949
    ])))
  ])
  let title()=if has(meta.title){block(width:100%,above:6pt,below:10pt,sticky:true,text(size:17pt,weight:"bold",meta.title))}
  let front()={
    category()
    title()
    if named{author-info()}
    if present("abstract"){
      block(width:100%,above:6pt,below:4pt,fill:rgb("#e5e8ed"),inset:4pt,{
        set text(size:ab-size)
        set par(first-line-indent:0pt,leading:ab-leading,spacing:if compact{6pt}else{15.6pt},justify:true)
        block(width:100%,below:4pt,sticky:true,text(size:10.5pt,weight:"bold",[Abstract]))
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:4pt,text(size:10.5pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))
    }
    if has(g("jel_codes")){block(width:100%,above:4pt,below:7pt,text(size:10.5pt,[#strong[JEL Classifications:] #emph(g("jel_codes"))]))}
  }
  let private()=if named{
    section("Competing Interests","conflicts")
    section("Ethical Approval","ethics")
    section("Author’s Contribution","author-contributions")
    section("Funding","funding")
    section("Acknowledgements","acknowledgements")
    section("Data availability","data-availability")
    section("AI declaration","ai-declaration")
    section("Author information","author-note")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:bib-size,leading:bib-size*.15,entry-spacing:6pt)}
    else{
      set text(size:bib-size)
      set par(leading:bib-size*.15,spacing:6pt)
      s("bib_manual")
    }
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{numbering("A.1",i+1,..n.pos().slice(1))})
        if cuts.len()==0{heading(numbering:none)[Appendix #letter]}
        pieces.slice(start,end).join()
      }
    }
  }
  if mode=="author-details"{
    category()
    title()
    author-info()
    private()
  }else{
    counter("jbba-front-note").update(0)
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front-noted(front())))
    context{
      for n in query(<jbba-front-note>).map(m=>m.value){
        block(width:100%,above:4pt,text(size:10pt,[#super(str(n.n)) #n.body]))
      }
    }
    s("body")
    s("figures")
    s("tables")
    appendix()
    section("Notes","notes")
    if named and mode=="complete"{private()}
    else if named and ("conflicts","ethics","author-contributions","funding","acknowledgements","data-availability","ai-declaration","author-note").any(present){
      block(width:100%,above:6pt,text(style:"italic",[Author information, acknowledgements and declarations are supplied in the separate author-information file.]))
    }
    if not named{
      section("Ethical Approval","ethics-blind")
      section("AI declaration","ai-declaration-blind")
    }
    refs()
    section("Supporting information","supplement")
  }
}
