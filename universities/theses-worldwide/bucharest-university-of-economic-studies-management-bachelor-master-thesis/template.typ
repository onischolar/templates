#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let name=if meta.authors.len()>0 and not meta.is_blind{meta.authors.first().name}else{""}
  let degree=if meta.at("degree",default:"master")=="bachelor"{"LUCRARE DE LICENȚĂ"}else{"DISERTAȚIE"}
  set document(title:meta.title,author:if has(name){(name,)}else{()})
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"ro",region:"RO",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
  let cover(inner:false)={
    set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold",fill:rgb("#800000"))
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:4pt)
    align(center,[
      #text(size:14pt,[ACADEMIA DE STUDII ECONOMICE – BUCUREȘTI]) #linebreak()
      FACULTATEA DE MANAGEMENT
    ])
    v(1fr)
    align(center,text(size:if inner{22pt}else{28pt},if inner{upper(meta.title)}else{degree}))
    v(12mm)
    set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
    if not meta.is_blind and has(p("supervisor")){
      align(left,block(width:72%,[Coordonator științific: \ #p("supervisor")]))
    }
    v(5mm)
    if has(name){align(right,block(width:64%,[Absolvent: \ #name]))}
    v(1fr)
    align(center,[București #if has(p("year")){linebreak();p("year")}])
    v(18mm)
  }
  cover()
  pagebreak()
  cover(inner:true)
  let contents=meta.keywords_list.len()>0 or has(s("abstract")) or has(s("introduction")) or has(s("body")) or has(s("conclusion")) or has(s("appendix")) or has(s("bibliography")) or has(s("webography")) or has(s("abbreviations")) or has(s("acknowledgements"))
  if contents{
    pagebreak()
    counter(page).update(1)
    set page(numbering:"1",footer:context{align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))},header:none)
    let chapter(..ns)={
      let a=ns.pos()
      if a.len()==1{[CAPITOLUL #a.first():]}else{numbering("1.1.",..a)}
    }
    set heading(numbering:chapter)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show heading:set block(sticky:true,above:12pt,below:6pt)
    show heading.where(level:1,numbering:chapter):h=>{
      pagebreak(to:"odd",weak:true)
      h
    }
    show outline.entry:it=>link(it.element.location(),block(width:100%,inset:(left:(it.level - 1)*12pt),{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      [#it.prefix() #it.body() #h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()]
    }))
    show outline:set text(size:12pt)
    align(center,text(weight:"bold","CUPRINS"))
    outline(title:none,depth:3,indent:auto)
    pagebreak(to:"odd")
    set page(header:context{
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      let odd=calc.odd(counter(page).get().first())
      let h=if has(p("running_title")){p("running_title")}else{meta.title}
      align(if odd{right}else{left},if odd{h}else{name})
    })
    show ref:it=>{
      let e=it.element
      if e!=none and e.func()==heading and e.numbering=="A.1"{
        link(it.target,[Anexa #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
      }else if e!=none and e.func()==heading and e.numbering==chapter{
        let n=counter(heading).at(e.location()).slice(0,e.level)
        link(it.target,if e.level==1{[Capitolul #n.first()]}else{[Secțiunea #numbering("1.1",..n)]})
      }else{it}
    }
    show figure.where(kind:image):set figure(supplement:[Figura])
    show figure.where(kind:table):set figure(supplement:[Tabelul])
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
    set table(align:left+top)
    show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
    set math.equation(numbering:"(1)")
    let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
    field("Rezumat",s("abstract"))
    if meta.keywords_list.len()>0{parbreak();[*Cuvinte-cheie:* #meta.keywords_list.join(", ")]}
    if not meta.is_blind{field("Mulțumiri",s("acknowledgements"))}
    field("Abrevieri",s("abbreviations"))
    field("Introducere",s("introduction"))
    s("body")
    if has(s("conclusion")){heading(level:1,numbering:chapter,"Concluzii");s("conclusion")}
    if has(s("appendix")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"ANEXE")
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:n=>[(#app(n))])
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
    let entries=slots.at("bib_entries",default:()).sorted(key:e=>e.at("order",default:e.index))
    let manual=slots.at("bib_manual",default:none)
    let web=entries.filter(e=>e.type=="webpage")
    let legal=entries.filter(e=>e.type in ("legislation","legal_case","treaty"))
    let refs=entries.filter(e=>e.type not in ("webpage","legislation","legal_case","treaty"))+legal
    if has(manual) or refs.len()>0{
      pagebreak(weak:true)
      heading(level:1,numbering:none,"BIBLIOGRAFIE")
      if has(manual){manual}
      if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs)}
    }
    if web.len()>0 or has(s("webography")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"WEBGRAFIE")
      s("webography")
      if web.len()>0{oni-bib-default(mode:"hanging",entries:web)}
    }
  }
}
