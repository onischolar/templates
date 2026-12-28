#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let ms=meta.lang_code=="ms"
  let l(m,e)=if ms{m}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=if named{g(k)}else{""}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let accent=rgb("#2f5496")
  let font=("Calibri",)+latin-sans
  let run-name=if named and has(g("running_author")){g("running_author")+" / "}else if authors.len()>0{authors.first().name+if authors.len()>1{" et al. / "}else{" / "}}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:19.3mm,right:19.3mm,top:12.7mm,bottom:16.76mm),columns:2,numbering:none,
    header:context if counter(page).get().first()>1{align(center,text(size:8pt,top-edge:8pt,[#counter(page).display() #h(5mm) #run-name Malaysian Journal of Civil Engineering #priv("publication_info")]))},
    footer:context if counter(page).get().first()==1{align(center,text(size:8pt,top-edge:8pt,[#priv("publication_info") #if has(priv("publication_info")){[ | ]} #text("https://journals.utm.my/mjce") | ISSN 1823-7843 #if has(priv("article_doi")){[ | DOI: #priv("article_doi")]}]))})
  set columns(gutter:5mm)
  set par(leading:1.35pt,spacing:1.35pt,first-line-indent:3.3mm,justify:true)
  let dates=(("Received","received"),("Received in revised form","revised"),("Accepted","accepted"),("Published online","published")).filter(x=>has(priv(x.at(1))))
  let eq=if named and has(g("corresponding_email")){g("corresponding_email")}else if named{authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).join("; ")}else{""}
  let title-side()={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    text(size:16pt,top-edge:16pt,weight:"bold",upper(meta.title))
    if authors.len()>0{
      v(5pt)
      text(size:11pt,top-edge:11pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
      parbreak()
      v(5pt)
      for (i,u) in orgs.enumerate(){text(size:11pt,top-edge:11pt,[#super(numbering("a",i+1)) #u]);parbreak()}
    }
  }
  let history()={
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    align(right,{
      set text(size:10pt,top-edge:10pt)
      if dates.len()>0{strong([Article history]);parbreak();for (label,key) in dates{label;parbreak();emph(priv(key));parbreak()}}
      if has(eq){v(4pt);[*Corresponding author*];parbreak();eq}
      if has(priv("telephone")){parbreak();[Tel: #priv("telephone")]}
      if has(priv("fax")){parbreak();[Fax: #priv("fax")]}
    })
  }
  let explicit=s(if ms{"abstract-ms"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if ms{"abstract-en"}else{"abstract-ms"})
  let words=g("keywords_list",d:()).join(", ")
  let abs(t,c,kw,ks,lang)=if has(c) or has(ks){
    set text(size:8pt,top-edge:8pt,lang:lang)
    set par(first-line-indent:0pt,leading:1.2pt,spacing:5pt,justify:true)
    text(size:11pt,top-edge:11pt,weight:"bold",t)
    parbreak()
    c
    if has(ks){parbreak();[#emph(kw): #ks]}
    parbreak()
  }
  let abstracts()={
    abs([Abstract],if ms{other}else{main},[Keywords],if ms{g("keywords_other")}else{words},"en")
    abs([Abstrak],if ms{main}else{other},[Kata kunci],if ms{words}else{g("keywords_other")},"ms")
  }
  let graphical()={
    set par(first-line-indent:0pt,leading:1.35pt,spacing:3pt,justify:false)
    align(center,strong([Graphical abstract]))
    set figure(numbering:none)
    s("graphical-abstract")
  }
  place(top,scope:"parent",float:true,block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    grid(columns:(1fr,48mm),align:(left+horizon,right+horizon),gutter:4mm,
      text(font:("Anton",)+latin-sans,size:18pt,top-edge:18pt,fill:accent,weight:"bold",[Malaysian Journal Of Civil Engineering]),
      rect(width:48mm,height:16mm,fill:accent,stroke:none,align(center+horizon,text(size:12pt,fill:white,weight:"bold",[Full Paper]))))
    line(length:100%,stroke:(paint:accent,thickness:1.5pt))
    v(5pt)
    if dates.len()>0 or has(eq) or has(priv("telephone")) or has(priv("fax")){grid(columns:(1fr,50mm),gutter:7mm,align:left+top,title-side(),history())}else{title-side()}
    v(5pt)
    line(length:100%,stroke:(paint:accent,thickness:.75pt))
    v(6pt)
    if has(s("graphical-abstract")){grid(columns:(61mm,1fr),gutter:6mm,align:left+top,graphical(),abstracts())}else{abstracts()}
    if has(priv("copyright_year")){align(right,text(size:8pt,top-edge:8pt,[© #priv("copyright_year") Penerbit UTM Press. All rights reserved]))}
    line(length:100%,stroke:(paint:accent,thickness:.75pt))
    v(9pt)
  }))
  counter(figure.where(kind:image)).update(0)
  counter(figure.where(kind:table)).update(0)
  let hnum(..n)=if n.pos().len()==1{str(n.pos().first())+".0"}else{n.pos().map(str).join(".")}
  set heading(numbering:hnum,supplement:l([Bahagian],[Section]))
  show heading:set text(weight:"bold",size:11pt,top-edge:11pt)
  show heading:set block(width:100%,sticky:true,above:10.35pt,below:10.35pt)
  show heading:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show heading.where(level:1):it=>context block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(4pt)}#upper(it.body)])
  show heading.where(level:2):set text(size:9pt,top-edge:9pt)
  show heading.where(level:3):set text(size:9pt,top-edge:9pt,style:"italic")
  show heading.where(level:4):set text(size:9pt,top-edge:9pt,style:"italic")
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:8pt,top-edge:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#strong([#it.supplement #it.counter.display(it.numbering)]) #it.body]))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:8pt,top-edge:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:15.5pt,below:15.5pt)
  let subhead(t)=block(width:100%,sticky:true,above:10.35pt,below:10.35pt,align(center,strong(text(size:11pt,top-edge:11pt,t))))
  s("body");s("figures");s("tables")
  if named and has(s("acknowledgements")){subhead(l([Penghargaan],[Acknowledgement]));s("acknowledgements")}
  let statement(t,k,field,ident:false)=if not ident or named{
    let c=if named{s(k)}else{none}
    let v=if named{if has(c){c}else{g(field)}}else{g("blind_"+field)}
    if has(v){subhead(t);v;parbreak()}
  }
  statement(l([Konflik Kepentingan],[Conflicts of Interest]),"conflicts-of-interest","conflict_statement")
  statement(l([Pengisytiharan Etika],[Ethics Declaration]),"ethics","ethics_statement")
  statement(l([Sumbangan Pengarang],[Authors Contribution Statement]),"author-contributions","author_contributions",ident:true)
  if has(s("bibliography")) or has(s("bib_manual")){
    subhead(l([Rujukan],[References]))
    {
      set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:9.75pt,spacing:9.75pt,justify:false)
      if has(s("bibliography")){render-bib(s("bibliography"),size:7.5pt,leading:9.75pt,entry-spacing:9.75pt,hanging-indent:14pt)}else{s("bib_manual")}
    }
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:10pt,below:10pt,context [#l([Lampiran],[Appendix]) #counter(heading).display(it.numbering) #it.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
}
