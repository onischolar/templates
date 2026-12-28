#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let initials(a,reverse:false)={
    let bits=a.name.split(" ").filter(x=>x!="")
    let family=bits.at(-1,default:"")
    let given=bits.slice(0,calc.max(0,bits.len() - 1)).map(x=>upper(x.clusters().first())+".").join(if reverse{""}else{" "})
    if a.name.contains(","){a.name}else if given==""{family}else if reverse{family+", "+given}else{given+" "+family}
  }
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let front-notes=state("conference-front-notes",())
  let float-note(it)=context{
    front-notes.update(notes=>notes+(it.body,))
    super(str(counter(footnote).at(it.location()).first()))
  }
  let after-float()=context{
    let notes=front-notes.get()
    if notes.len()>0{counter(footnote).update(0)}
    for note in notes{
      show footnote:it=>[]
      block(height:0pt,footnote(note))
    }
  }
  show footnote.entry:set par(justify:false,first-line-indent:0pt)

  let mode=g("document_part",d:"submission")
  let info=g("conference_info",d:"European Conference on Numerical Methods in Geotechnical Engineering")
  let doi=if has(g("doi_url")){g("doi_url")}else{"will be added by the organisers"}
  let who=g("corresponding_author_number",d:1)
  let contact=authors.at(who - 1,default:none)
  let units=authors.map(unit).flatten().dedup()
  set page(paper:"a4",margin:(top:21.7mm,bottom:25mm,left:15mm,right:15mm),columns:2,header-ascent:9pt,
    header:context{
      block(width:100%,{
        set text(font:("Arial",)+latin-sans,size:if here().page()==1{9pt}else{7pt},weight:if here().page()==1{"bold"}else{"regular"})
        set par(justify:false,first-line-indent:0pt,leading:1pt,spacing:1pt)
        if here().page()==1{info;move(dy:32pt,line(length:100%,stroke:1pt))}else{meta.title}
      })
    },
    footer:context{
      block(width:100%,{
        set text(font:("Arial",)+latin-sans,size:6pt)
        set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
        line(length:100%,stroke:.5pt)
        info
        linebreak()
        grid(columns:(1fr,auto),column-gutter:6pt,align:(left,right),[
          #if named and authors.len()>0{authors.map(a=>initials(a)).join(", ");[ · ]} DOI: #doi
        ],[© The authors. CC BY 4.0 · Page #counter(page).display() of #counter(page).final().first()])
      })
    },footer-descent:14pt)
  set columns(gutter:6mm)
  set text(font:("Arial",)+latin-sans,size:9pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:9pt,leading:1.9pt,spacing:1.9pt)
  set heading(numbering:"1.1",supplement:[Sect.])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:it=>context{
    block(width:100%,above:if it.level==1{14.2pt}else if it.level==2{10pt}else{8pt},below:if it.level==1{7.8pt}else if it.level==2{5.9pt}else{4.9pt},sticky:true,{
      set text(size:if it.level==1{10pt}else{9pt},weight:if it.level<=3{"bold"}else{"regular"},style:if it.level==3{"italic"}else{"normal"})
      set par(justify:false,first-line-indent:0pt)
      if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.35em)#it.body]}else{it.body}
    })
  }
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[: ])
  set figure(gap:5pt)
  show figure.caption:set text(size:8pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:4pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true,leading:.95pt,spacing:.95pt)
  show figure.caption:set align(left)
  set table(align:center+top,inset:3pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.5pt),above:0pt,below:0pt,t))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:.95pt,spacing:.95pt)
  let front(float:false)={
    set par(justify:false,first-line-indent:0pt,leading:1pt,spacing:1pt)
    if has(meta.title){v(34.2pt);block(width:100%,align(center,text(size:15pt,weight:"bold",meta.title)));v(4.4pt)}
    if named and authors.len()>0{
      let names=authors.enumerate().map(((i,a))=>{
        let marks=(if i==who - 1{"*"}else{""})+unit(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
        [#initials(a)#if marks!=""{super(marks)}]
      })
      block(width:100%,align(center,text(size:10pt,weight:"bold",names.join(", "))))
      if units.len()>0{
        block(width:100%,align(center,text(size:8pt,units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join("    "))))
      }
      if contact!=none and has(contact.at("email",default:"")){
        block(width:100%,align(center,text(size:8pt,[Corresponding author: #contact.email])))
      }
    }
    block(width:100%,above:8.8pt,below:4pt,text(size:8pt,[DOI: #doi]))
    if has(s("abstract")){
      block(width:100%,{
        set text(size:8pt)
        set par(justify:true,first-line-indent:0pt,leading:.95pt,spacing:.95pt)
        if float{show footnote:it=>float-note(it);[*Abstract.* #s("abstract")]}else{[*Abstract.* #s("abstract")]}
      })
    }
    if meta.keywords_list.len()>0{
      block(width:100%,above:2.9pt,sticky:true,text(size:8pt,[*Keywords:* #meta.keywords_list.join(", ")]))
    }
  }
  context{
    if oni-exceeds-page(front(),columns:1,share:.6){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:14pt,front(float:true));after-float()}
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  if named{sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("appendix")) and mode!="complete"{
    block(width:100%,above:10pt,text(style:"italic",[NUMGE does not accept appendices. Choose Export file → Complete manuscript to review this material.]))
  }
  if has(s("appendix")) and mode=="complete"{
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
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,text(size:10pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if named{sec("acknowledgements",[Acknowledgements])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1.95pt,entry-spacing:1.95pt,hanging-indent:9.2pt)}else{s("bib_manual")}
  }
}
