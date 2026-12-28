#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let fams=g("author_surnames").split(";").map(str.trim)
  let family(i,a)=if i < fams.len() and has(fams.at(i)){fams.at(i)}else{upper(a.name.split(" ").last())}
  let fullname(i,a)={
    let f=family(i,a)
    let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
    let chars=a.name.clusters()
    let count=f.clusters().len()
    if has(f) and count <= chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(f){
      chars.slice(0,chars.len() - count).join("")+f
    }else{a.name}
  }
  let private(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let field(c,v)=if has(v){block(sticky:true,above:9pt,below:3pt,strong(c));v;parbreak()}
  let inline-field(c,v)=if has(v){[#strong(c) #v];parbreak()}
  let names(caps:false)=if named{
    let ns=authors.enumerate().map(((i,a))=>[#if caps{fullname(i,a)}else{a.name}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
    if ns.len()>0{ns.join(", ",last:" and ");parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #emph(u)];parbreak()}
    for (i,a) in authors.enumerate(){
      let info=(a.at("email",default:""),a.at("orcid",default:"")).filter(has)
      if info.len()>0{[#a.name: #info.join(" • ")];parbreak()}
    }

  }
  let mode=g("export_part",d:"main")
  let type=g("article_type",d:"Research Article")
  let short=12.65pt
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:30mm,bottom:20mm))
  set text(font:latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.65pt,spacing:12.65pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:16pt,below:7pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,context [#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#upper(h.body)])
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{6pt}else{0pt},align(if c.kind==table{left}else{center},[#strong[#c.supplement #c.counter.display(c.numbering).] #emph(c.body)]))
  show figure:set block(above:9pt,below:12pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(justify:false,leading:1.65pt,spacing:1.65pt)
  show math.equation:set text(size:9pt)
  let title-page()={
    set page(paper:"a4",margin:25mm)
    set text(size:12pt,top-edge:12pt)
    block(width:100%,sticky:true,{set par(first-line-indent:0pt,leading:2.7pt,justify:false);align(center,text(size:18pt,top-edge:18pt,weight:"bold",meta.title))})
    if named{
      field([Names of the authors and affiliations],{
        names(caps:true)
      })
      field([Corresponding author],{
        for a in authors.filter(a=>a.at("corresponding",default:false)){
          a.name
          parbreak()
          inline-field([E-mail:],a.at("email",default:""))
        }
        inline-field([Tel:],g("phone"))
        inline-field([Fax:],g("fax"))
      })
      inline-field([Article type:],type)
      inline-field([Section:],g("section"))
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Conflicts of interest],s("competing-interests"))
      field([Author contributions],s("author-contributions"))
      field([Data availability],s("data-availability"))
      field([Ethics approval],s("ethics"))
    }else{[Turn off anonymous mode to view the author title page.]}
  }
  if mode in ("title","complete"){title-page()}
  if mode=="complete"{pagebreak(weak:true)}
  if mode!="title"{
    counter(page).update(1)
    set page(paper:"a4",margin:(left:25mm,right:20mm,top:30mm,bottom:20mm),header:context if counter(page).get().first()>1{
      align(center,text(size:9pt,[#if named and authors.len()>0{[#if authors.len()>3{[ #fullname(0,authors.first()) et al.]}else{authors.enumerate().map(((i,a))=>fullname(i,a)).join(", ")} / ]}GU J Sci]))
    })
    set text(size:11pt,top-edge:11pt)
    block(width:100%,below:4pt,grid(columns:(1fr,1fr),align:(left,right),text(size:9pt,type),text(size:9pt,[GU J Sci])))
    line(length:100%,stroke:.5pt)
    grid(columns:(14.5mm,1fr,31mm),column-gutter:4mm,align:center+horizon,
      image("assets/mark-1.png",width:14.5mm,alt:"Gazi University"),
      {set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt);text(size:8pt,[Gazi University]);parbreak();text(size:14pt,weight:"bold",[Journal of Science]);parbreak();text(size:9pt,[https://dergipark.org.tr/gujs])},
      image("assets/mark-2.png",width:31mm,alt:"Gazi University Journal of Science"))
    line(length:100%,stroke:.5pt)
    block(width:100%,above:10pt,below:10pt,sticky:true,{set par(leading:2.1pt,justify:false);text(size:14pt,top-edge:14pt,weight:"bold",meta.title)})
    if named{
      set text(size:10pt,top-edge:10pt)
      names(caps:true)
    }
    if has(s("highlights")){
      block(width:100%,sticky:true,above:8pt,below:3pt,text(size:9pt,weight:"bold",[Highlights]))
      block(width:100%,inset:5pt,stroke:(top:.5pt,bottom:.5pt),text(size:9pt,s("highlights")))
    }
    let keys=meta.at("keywords_list",default:())
    if has(s("abstract")) or keys.len()>0{
      block(width:100%,above:10pt,below:12pt,stroke:(top:.5pt,bottom:.5pt),inset:(y:5pt),{
        set text(size:9pt,top-edge:9pt)
        set par(leading:1.35pt,spacing:4pt,justify:true)
        grid(columns:(32mm,1fr),column-gutter:6mm,align:left+top,
          {if keys.len()>0{strong[Keywords];parbreak();keys.map(k=>emph(k)).join(linebreak())}},
          {if has(s("abstract")){strong[Abstract];parbreak();s("abstract")}})
      })
    }
    if named and mode=="main" and ("acknowledgements","funding","competing-interests","author-contributions","data-availability","ethics").any(k=>has(s(k))){
      [Acknowledgements and author disclosures are included in the Title page export.]
      parbreak()
    }
    if has(s("body")){
      let children=s("body").at("children",default:(s("body"),))
      let pos=children.position(el=>el.func()==heading and (lower(repr(el.body)).contains("method") or lower(repr(el.body)).contains("experimental")))
      if pos==none{s("body");field([Ethics approval],s("ethics-blind"))}
      else{
        for (i,el) in children.enumerate(){
          el
          if i==pos{field([Ethics approval],s("ethics-blind"))}
        }
      }
    }else{field([Ethics approval],s("ethics-blind"))}
    s("figures")
    s("tables")
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[REFERENCES]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:8mm)}else{s("bib_manual")}
    }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }

  }
}
